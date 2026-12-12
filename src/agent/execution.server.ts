import { z } from "zod";
import { bounded } from "./provider.server";

type Permission = "receipt.own" | "health.admin";
type Status = "succeeded" | "failed" | "timeout" | "cancelled";
export interface Scope {
  userId: string;
  isAdmin(signal: AbortSignal): Promise<boolean>;
  claim(conversation: string, run: string, tool: string, signal: AbortSignal): Promise<string>;
  finish(run: string, status: Status, signal: AbortSignal): Promise<void>;
  receipt(id: string, signal: AbortSignal): Promise<unknown>;
  healthCount(signal: AbortSignal): Promise<number>;
}
type Definition<I, O> = {
  name: string;
  description: string;
  input: z.ZodType<I>;
  output: z.ZodType<O>;
  permissions: readonly Permission[];
  authentication: "required";
  cost: "free" | "paid";
  approval: "none" | "explicit";
  timeoutMs: number;
  idempotency: "owner-run";
  execute(scope: Scope, args: I, signal: AbortSignal): Promise<unknown>;
};
function define<I, O>(spec: Definition<I, O>) {
  return Object.freeze({
    ...spec,
    prepare(raw: unknown) {
      const input = spec.input.parse(raw);
      return async (scope: Scope, signal: AbortSignal) =>
        spec.output.parse(await spec.execute(scope, input, signal));
    },
  });
}
const read = {
  authentication: "required",
  cost: "free",
  approval: "none",
  timeoutMs: 5000,
  idempotency: "owner-run",
} as const;
const receipt = define({
  ...read,
  name: "receipt_summary",
  description: "Read the signed fields of an owned receipt without media.",
  permissions: ["receipt.own"],
  input: z.object({ id: z.string().uuid() }).strict(),
  output: z
    .object({
      id: z.string().uuid(),
      media_sha256: z.string().regex(/^[a-f0-9]{64}$/),
      score: z.number().min(0).max(1),
      verdict: z.enum(["LIKELY_REAL", "UNCERTAIN", "LIKELY_FAKE"]),
    })
    .strict(),
  async execute(scope, { id }, signal) {
    const row = z
      .object({ user_id: z.literal(scope.userId), id: z.literal(id) })
      .passthrough()
      .parse(await scope.receipt(id, signal));
    const { user_id: _owner, ...summary } = row;
    return summary;
  },
});
const health = define({
  ...read,
  name: "admin_health_count",
  description: "Count stored model health checks.",
  permissions: ["health.admin"],
  input: z.object({}).strict(),
  output: z.object({ count: z.number().int().nonnegative() }).strict(),
  async execute(scope, _args, signal) {
    return { count: await scope.healthCount(signal) };
  },
});
const registry = [receipt, health] as const;
const proposal = z
  .object({
    runId: z.string().uuid(),
    conversationId: z.string().uuid(),
    name: z.string().max(64),
    arguments: z.unknown(),
  })
  .strict();
export const agentEnabled = () => process.env.VERIFAI_AGENT_ENABLED === "true";
function failure(code: string) {
  return { status: "failed" as const, code };
}
function interrupt(e: unknown): Exclude<Status, "succeeded"> {
  return e instanceof Error && e.message === "CANCELLED"
    ? "cancelled"
    : e instanceof Error && e.message === "TIMEOUT"
      ? "timeout"
      : "failed";
}

export async function executeTool(scope: Scope | null, raw: unknown, signal?: AbortSignal) {
  if (!agentEnabled()) return failure("AGENT_DISABLED");
  if (!scope || !z.string().uuid().safeParse(scope.userId).success)
    return failure("UNAUTHENTICATED");
  const parsed = proposal.safeParse(raw);
  if (!parsed.success) return failure("INVALID_REQUEST");
  const { runId, conversationId, name, arguments: args } = parsed.data;
  const tool = registry.find((t) => t.name === name);
  // This release cannot authorize paid work, even if a proposal claims consent.
  if (!tool || tool.cost !== "free" || tool.approval !== "none") return failure("FORBIDDEN");
  let invoke;
  try {
    invoke = tool.prepare(args);
  } catch {
    return failure("INVALID_ARGUMENTS");
  }
  try {
    const claim = await bounded(3000, signal, async (s) => {
      for (const p of tool.permissions) {
        if (p === "receipt.own") continue;
        if (p !== "health.admin" || !(await scope.isAdmin(s))) return "FORBIDDEN";
      }
      s.throwIfAborted();
      return scope.claim(conversationId, runId, tool.name, s);
    });
    if (claim !== "CLAIMED")
      return failure(["BUDGET", "DUPLICATE", "FORBIDDEN"].includes(claim) ? claim : "UNAVAILABLE");
  } catch (e) {
    return { status: interrupt(e), code: "CLAIM_FAILED" };
  }

  let outcome;
  try {
    const output = await bounded(tool.timeoutMs, signal, async (s) => await invoke(scope, s));
    outcome = { status: "succeeded" as const, output };
  } catch (e) {
    outcome = { status: interrupt(e), code: "TOOL_FAILED" };
  }
  // Use a separate deadline for the audit write after cancellation.
  try {
    await bounded(3000, undefined, (s) => scope.finish(runId, outcome.status, s));
    return outcome;
  } catch {
    return failure("AUDIT_PENDING");
  }
}

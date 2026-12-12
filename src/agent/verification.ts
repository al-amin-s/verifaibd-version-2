import { z } from "zod";
export const operations = {
  get_capabilities: "List supported formats and operations",
  get_credit_balance: "Read available analysis credits",
  estimate_analysis_cost: "Validate a clip and quote credits without spending",
  analyze_media: "Prepare a video deepfake check. The user must upload and separately approve",
  get_verification_report: "Open an owned report, default to current report",
  verify_receipt_signature: "Check the signed receipt for the current or specified report",
  explain_report: "Explain the current or specified report in the requested language",
  export_report: "Prepare an owned report for PDF download",
  list_analysis_history: "List previous analyses, newest first",
};
export type Operation = keyof typeof operations;
const names = Object.keys(operations) as Operation[];
const locale = z.enum(["en", "bn", "banglish"]);
const uuid = z.string().uuid();
const empty = z.object({}).strict();
const reportArgs = z.object({ id: uuid.optional(), language: locale.optional() }).strict();
const historyArgs = z.object({ limit: z.number().int().min(1).max(10).optional() }).strict();
export const invocation = z
  .object({
    name: z.enum(names as [Operation, ...Operation[]]),
    arguments: z
      .object({ id: uuid.optional(), language: locale.optional(), limit: historyArgs.shape.limit })
      .strict(),
  })
  .strict()
  .refine((v) => registry[v.name].input.safeParse(v.arguments).success);
export const job = z.object({
  id: uuid,
  quote_id: uuid,
  state: z.enum([
    "awaiting_approval",
    "processing",
    "refunded",
    "refund_pending",
    "failed",
    "completed",
    "cancelled",
  ]),
  mime: z.string(),
  seconds: z.number(),
  bytes: z.number(),
  hash: z.string().length(64),
  expires: z.string(),
  cost: z.number(),
  receipt: uuid.nullable(),
  error_code: z.string().nullable(),
});
const summary = z.object({
  id: uuid,
  created_at: z.string(),
  verdict: z.string(),
  score: z.number().min(0).max(1),
});
export const evidence = summary.extend({
  media_sha256: z.string(),
  model_version: z.string(),
  valid: z.boolean(),
  processing_ms: z.number().optional(),
  signals: z
    .object({
      visual: z.number().optional(),
      temporal: z.number().optional(),
      audio: z.number().optional(),
    })
    .optional(),
  explanation: z.string().optional(),
});
const wallet = z.object({ balance: z.number().nullable() });
export const response = z.object({
  job: job.nullable().optional(),
  balance: z.number().nullable().optional(),
  report: evidence.optional(),
  history: z.array(summary).optional(),
  capabilities: z.array(z.string()).optional(),
});
export type Result = z.infer<typeof response>;
export function mediaOp(name: string) {
  return name === "analyze_media" || name === "estimate_analysis_cost";
}
export const registry = Object.fromEntries(
  names.map((name) => {
    const history = name === "list_analysis_history",
      report = [
        "explain_report",
        "export_report",
        "verify_receipt_signature",
        "get_verification_report",
      ].includes(name);
    return [
      name,
      {
        name,
        description: operations[name],
        input: history ? historyArgs : report ? reportArgs : empty,
        output: mediaOp(name)
          ? wallet.extend({ job: job.nullable() })
          : report
            ? z.object({ report: evidence })
            : history
              ? z.object({ history: z.array(summary) })
              : name === "get_capabilities"
                ? z.object({ capabilities: z.array(z.string()) })
                : wallet,
        auth: "verified session",
        permission: report || history ? "owned receipts" : "owned conversation",
        cost: mediaOp(name) ? "server quote" : "free",
        approval: mediaOp(name) ? "explicit before inference" : "none",
        timeoutMs: mediaOp(name) ? 240000 : 30000,
        retry: "manual",
        idempotency: mediaOp(name) ? "persisted proposal" : "read only",
        audit: ["user_id", "conversation_id", "run_id", "tool_run_id", "tool"],
      },
    ];
  }),
) as unknown as Record<
  Operation,
  {
    name: Operation;
    description: string;
    input: z.AnyZodObject;
    output: z.AnyZodObject;
    timeoutMs: number;
    auth: string;
    permission: string;
    cost: string;
    approval: string;
    retry: string;
    idempotency: string;
    audit: string[];
  }
>;
export const definitions = names.map((name) => ({
  name,
  description: operations[name],
  parameters: {
    type: "object",
    additionalProperties: false,
    properties: Object.fromEntries(
      Object.keys(registry[name].input.shape).map((k) => [
        k,
        k === "limit"
          ? { type: "integer", minimum: 1, maximum: 10 }
          : k === "language"
            ? { type: "string", enum: locale.options }
            : { type: "string", format: "uuid" },
      ]),
    ),
  },
}));
export function unpack(tool: string) {
  const [name, id, count, language] = tool.split(":");
  return {
    name: z.enum(names as [Operation, ...Operation[]]).parse(name),
    id: id || undefined,
    limit: Number(count) || 5,
    language: locale.parse(language),
  };
}

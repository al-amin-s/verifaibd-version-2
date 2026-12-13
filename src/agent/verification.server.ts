import { boundedBytes } from "@/lib/upload.server";
import { z } from "zod";
import { agentEnabled } from "./execution.server";
import { job, unpack, mediaOp, registry, response, evidence, type Result } from "./verification";
import { validateClip } from "./media.server";
import { getPricing, isSuspended } from "@/lib/pricing.server";
import { isUnlimited } from "@/lib/credits.server";
import { publicKeySet, runVerification } from "@/lib/receipts.server";
import { canonicalPayload, verifySignature, type ReceiptFields } from "@/lib/receiptCrypto";
import { WEB_MAX_BYTES } from "@/lib/apiLimits";
import { bounded, structured, explanationGateway } from "./provider.server";
import type { SupabaseClient } from "@supabase/supabase-js";
import type { Database } from "@/integrations/supabase/types";

const uuid = z.string().uuid();
const params = z
  .object({
    conversation: uuid,
    id: uuid,
    action: z.enum(["read", "quote", "approve", "cancel", "status", "explain", "verify"]),
    quote: uuid.optional(),
    consent: z.literal("true").optional(),
    page: z.coerce.number().int().min(0).max(10000).default(0),
    report: uuid.optional(),
    language: z.enum(["bn", "en", "banglish"]).optional(),
  })
  .strict();
const fields = job.extend({
  claimed: z.boolean(),
  approval_id: uuid.nullable(),
  approved_at: z.string().nullable(),
  reservation: z.string().nullable(),
});
type Row = Database["public"]["Tables"]["verification_receipts"]["Row"];
export async function checkReceipt(
  r: ReceiptFields & { signature: string; signed_payload: string },
  hash?: string,
) {
  try {
    const key = (await publicKeySet()).keys.find((k) => k.kid === r.key_id);
    const payload = canonicalPayload({ ...r, created_at: new Date(r.created_at).toISOString() });
    return (
      !!key &&
      (!hash || hash === r.media_sha256) &&
      payload === r.signed_payload &&
      (await verifySignature(payload, r.signature, key.x))
    );
  } catch {
    return false;
  }
}
async function report(r: Row, lang: string, explain: boolean, hash?: string) {
  const meta = z
    .object({ processing_ms: evidence.shape.processing_ms, signals: evidence.shape.signals })
    .safeParse(r.report);
  const result = evidence.parse({ ...r, ...meta.data, valid: await checkReceipt(r, hash) });
  const key = process.env.LOVABLE_API_KEY;
  if (explain && result.valid && key) {
    try {
      const { output } = await structured(
        explanationGateway(key),
        {
          prompt: `In ${lang === "bn" ? "Bengali script" : lang === "banglish" ? "Romanized Bangla" : "English"}, explain only this automated estimate in two short sentences. No numbers or additional observations. UNCERTAIN means inconclusive. Never assert authenticity. Output JSON { "verdict": unchanged verdict, "text": string }. Evidence: ${JSON.stringify({ verdict: r.verdict, fake: r.score, signals: result.signals })}`,
        },
        z
          .object({
            verdict: z.literal(r.verdict),
            text: z
              .string()
              .min(1)
              .max(500)
              .regex(/^[^0-9০-৯%]*$/),
          })
          .strict(),
      );
      if (!output.text.includes(key)) result.explanation = output.text;
    } catch {
      /* Signed evidence remains usable without a model explanation. */
    }
  }
  return result;
}
export async function verificationApi(request: Request) {
  const reply = (data: unknown, status = 200) =>
    Response.json(data, { status, headers: { "Cache-Control": "private, no-store" } });
  if (!agentEnabled()) return reply({ code: "AGENT_DISABLED" }, 503);
  const token = request.headers.get("authorization")?.match(/^Bearer (.+)$/)?.[1];
  if (!token) return reply({ code: "UNAUTHENTICATED" }, 401);
  try {
    const p = params.parse(Object.fromEntries(new URL(request.url).searchParams));
    const { supabaseAdmin: db } = await import("@/integrations/supabase/client.server");
    const {
      data: { user },
      error,
    } = await db.auth.getUser(token);
    if (error || !user) return reply({ code: "UNAUTHENTICATED" }, 401);
    const owner = user.id;
    if (await isSuspended(owner)) return reply({ code: "FORBIDDEN" }, 403);
    const rpc = db.rpc.bind(db) as unknown as (
      fn: string,
      args: Record<string, unknown>,
    ) => PromiseLike<{ data: unknown; error: { message: string } | null }>;
    const ids = { _user: owner, _conversation: p.conversation, _id: p.id };
    async function call(fn: string, args: Record<string, unknown>) {
      const { data, error } = await rpc(fn, { ...ids, ...args });
      if (error) throw Error(error.message);
      return data;
    }
    type AgentSchema = Database & {
      public: {
        Tables: {
          agent_messages: {
            Row: { tool: string; user_id: string; conversation_id: string; tool_run_id: string };
            Insert: never;
            Update: never;
            Relationships: [];
          };
        };
      };
    };
    const proposal = await (db as SupabaseClient<AgentSchema>)
      .from("agent_messages")
      .select("tool")
      .eq("user_id", owner)
      .eq("conversation_id", p.conversation)
      .eq("tool_run_id", p.id)
      .maybeSingle();
    if (proposal.error || !proposal.data) throw Error("NOT_FOUND");
    const { name, language, id, limit } = unpack(proposal.data.tool);
    const lang = p.language ?? language;
    const definition = registry[name];
    const wallet = async () => {
      if (await isUnlimited(owner)) return null;
      const { data, error } = await db.rpc("credit_balance", { _user: owner });
      if (error) throw Error("BALANCE");
      return z.number().parse(data);
    };
    const owned = async (target: string, explain: boolean, hash?: string) => {
      const { data, error } = await db
        .from("verification_receipts")
        .select("*")
        .eq("user_id", owner)
        .eq("id", target)
        .maybeSingle();
      if (error || !data) throw Error("NOT_FOUND");
      return report(data, lang, explain, hash);
    };
    const read = async (): Promise<Result> => {
      if (name === "get_capabilities")
        return {
          capabilities: [
            "MP4 · MOV · WebM / 25 MiB / 30 s",
            "JPEG · PNG · WebP → WebM",
            "Ed25519 · PDF",
          ],
        };
      if (name === "get_credit_balance") return { balance: await wallet() };
      if (name === "list_analysis_history" && !p.report) {
        const { data, error } = await db
          .from("verification_receipts")
          .select("id,created_at,score,verdict")
          .eq("user_id", owner)
          .order("created_at", { ascending: false })
          .order("id")
          .range(p.page * limit, (p.page + 1) * limit - 1);
        if (error) throw Error("UNAVAILABLE");
        return { history: data };
      }
      const target = uuid.parse(
        await call("agent_report_ref", { _requested: p.report ?? id ?? null }),
      );
      return { report: await owned(target, p.action === "explain" || name === "explain_report") };
    };
    if (!mediaOp(name)) {
      if (!["read", "verify", "explain"].includes(p.action)) throw Error("INVALID");
      const result = await bounded(definition.timeoutMs, request.signal, read);
      return reply((p.report ? response : definition.output).parse(result));
    }
    const update = async (action: string, input: unknown = {}) =>
      fields.nullable().parse(await call("agent_verify", { _action: action, _input: input }));
    let current = await update("recover");
    if (p.action === "approve" && !current) throw Error("REQUOTE");
    if (p.action === "cancel") current = await update("cancel");
    if (
      (p.action === "quote" && !current) ||
      (p.action === "approve" && current?.state === "awaiting_approval")
    ) {
      if (!p.consent || !request.body || (p.action === "approve" && !p.quote))
        throw Error("CONSENT");
      const size = Number(request.headers.get("content-length"));
      if (!Number.isInteger(size) || size <= 0 || size > WEB_MAX_BYTES) throw Error("MEDIA");
      const bytes = await boundedBytes(request, size);
      if (bytes.length !== size) throw Error("MEDIA");
      const meta = await validateClip(
        bytes,
        request.headers.get("content-type") ?? "",
        await getPricing(),
      );
      const balance = await wallet();
      if (balance === null) meta.cost = 0;
      if (p.action === "approve" && balance !== null && balance < meta.cost)
        throw Error("INSUFFICIENT_CREDITS");
      current = await update(p.action, { ...meta, language, quote: p.quote, consent: true });
      if (current?.claimed) {
        const execution = current;
        try {
          const ext =
            meta.mime === "video/mp4" ? "mp4" : meta.mime === "video/webm" ? "webm" : "mov";
          await bounded(definition.timeoutMs, undefined, () =>
            runVerification({
              file: new File([bytes], "clip." + ext, { type: meta.mime }),
              userId: owner,
              expectedHash: execution.hash,
              consentId: execution.approval_id,
              consentAt: execution.approved_at,
              reservationKey: execution.reservation ?? undefined,
              source: "web",
              withExplanation: false,
            }),
          );
        } catch (err) {
          const reason = err instanceof Error ? err.message : "";
          current = await update("fail", {
            error: reason === "SIGNATURE" || reason === "TIMEOUT" ? reason : "PROVIDER",
          });
        }
        current = await update("status");
      }
    }
    const result: Result = {
      ...definition.output.parse({ job: current, balance: await wallet() }),
    };
    if (current?.receipt)
      result.report = await owned(
        current.receipt,
        ["approve", "explain"].includes(p.action),
        current.hash,
      );
    return reply(response.parse(result));
  } catch (err) {
    const reason = err instanceof Error ? err.message : "";
    const code =
      ["INSUFFICIENT_CREDITS", "REQUOTE", "MEDIA", "DUPLICATE_JOB", "NOT_FOUND", "CONSENT"].find(
        (k) => reason === k,
      ) ?? "UNAVAILABLE";
    return reply({ code }, code === "NOT_FOUND" ? 404 : code === "UNAVAILABLE" ? 503 : 409);
  }
}

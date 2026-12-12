import { executeTool, agentEnabled } from "./execution.server";
import { bounded } from "./provider.server";

const failure = (code: string, status: number) =>
  Response.json({ status: "failed", code }, { status, headers: { "Cache-Control": "no-store" } });

async function readProposal(request: Request) {
  const reader = request.body?.getReader();
  if (!reader) throw Error();
  const decoder = new TextDecoder("utf-8", { fatal: true });
  let size = 0,
    text = "";
  for (;;) {
    const { done, value } = await reader.read();
    if (done) return JSON.parse(text + decoder.decode()) as unknown;
    size += value.byteLength;
    if (size > 4096) {
      void reader.cancel();
      throw Error();
    }
    text += decoder.decode(value, { stream: true });
  }
}

export async function handleAgentTool(request: Request) {
  if (!agentEnabled()) return failure("AGENT_DISABLED", 503);
  const token = /^Bearer\s+(\S+)$/i.exec(request.headers.get("authorization") ?? "")?.[1];
  if (!token) return failure("UNAUTHENTICATED", 401);
  if (
    request.headers.get("content-type")?.split(";")[0].trim().toLowerCase() !== "application/json"
  )
    return failure("JSON_REQUIRED", 415);
  try {
    const { supabaseAdmin: db } = await import("@/integrations/supabase/client.server");
    const auth = await bounded(5000, request.signal, () => db.auth.getUser(token));
    if (auth.error || !auth.data.user) return failure("UNAUTHENTICATED", 401);
    const userId = auth.data.user.id;
    let data: unknown;
    try {
      data = await bounded(5000, request.signal, () => readProposal(request));
    } catch {
      return failure("INVALID_REQUEST", 400);
    }
    const result = await executeTool(
      {
        userId,
        async isAdmin(signal) {
          const r = await db.rpc("is_admin", { _user_id: userId }).abortSignal(signal);
          return !r.error && r.data === true;
        },
        async claim(conversation, run, tool, signal) {
          const r = await db
            .rpc("claim_agent_run", {
              _user: userId,
              _conversation: conversation,
              _run: run,
              _tool: tool,
            })
            .abortSignal(signal);
          if (r.error) throw new Error("AUDIT_FAILED");
          return r.data;
        },
        async finish(run, status, signal) {
          const r = await db
            .rpc("finish_agent_run", { _user: userId, _run: run, _status: status })
            .abortSignal(signal);
          if (r.error) throw new Error("AUDIT_FAILED");
        },
        async receipt(id, signal) {
          const r = await db
            .from("verification_receipts")
            .select("id,user_id,media_sha256,verdict,score")
            .eq("user_id", userId)
            .eq("id", id)
            .abortSignal(signal)
            .maybeSingle();
          if (r.error) throw new Error("UNAVAILABLE");
          return r.data;
        },
        async healthCount(signal) {
          const r = await db
            .from("health_checks")
            .select("id", { head: true, count: "exact" })
            .abortSignal(signal);
          if (r.error || r.count === null) throw new Error("UNAVAILABLE");
          return r.count;
        },
      },
      data,
      request.signal,
    );
    if (result.status === "succeeded")
      return Response.json(result, { headers: { "Cache-Control": "no-store" } });
    const statuses: Record<string, number> = {
      UNAUTHENTICATED: 401,
      INVALID_ARGUMENTS: 400,
      INVALID_REQUEST: 400,
      FORBIDDEN: 403,
      BUDGET: 429,
      DUPLICATE: 409,
    };
    return failure(result.code, statuses[result.code] ?? 503);
  } catch {
    return failure("UNAVAILABLE", 503);
  }
}

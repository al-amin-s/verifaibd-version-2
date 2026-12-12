import { handleAgentTool } from "./handler.server";
import { afterEach, beforeEach, describe, it, expect, vi } from "vitest";
import { z } from "zod";
import { executeTool, type Scope } from "./execution.server";
import { structured, type Provider } from "./provider.server";
import { withCredits } from "../lib/credits";
import { normalizeSpaceOutput, reportMetadata } from "../lib/report";
import { canonicalPayload, verifySignature } from "../lib/receiptCrypto";
import { publicKeySet, runVerification } from "../lib/receipts.server";

const userId = crypto.randomUUID();
const id = crypto.randomUUID();
const request = {
  conversationId: crypto.randomUUID(),
  runId: crypto.randomUUID(),
  name: "receipt_summary",
  arguments: { id },
};
const summary = { id, verdict: "UNCERTAIN", score: 0.52, media_sha256: "a".repeat(64) };
const scope = (): Scope => ({
  userId,
  isAdmin: async () => false,
  claim: vi.fn(async () => "CLAIMED"),
  finish: vi.fn(async () => {}),
  receipt: vi.fn(async () => ({ ...summary, user_id: userId })),
  healthCount: async () => 3,
});
afterEach(() => {
  vi.unstubAllEnvs();
  vi.unstubAllGlobals();
  vi.useRealTimers();
});
describe("server policy", () => {
  beforeEach(() => {
    vi.stubEnv("VERIFAI_AGENT_ENABLED", "true");
  });
  it("fails closed without explicit flag", async () => {
    vi.stubEnv("VERIFAI_AGENT_ENABLED", undefined);
    const s = scope();
    expect(await executeTool(s, request)).toMatchObject({ code: "AGENT_DISABLED" });
    expect(s.claim).not.toHaveBeenCalled();
  });
  it("rejects missing authentication and unregistered paid tools", async () => {
    expect(await executeTool(null, request)).toMatchObject({ code: "UNAUTHENTICATED" });
    expect(await executeTool(scope(), { ...request, name: "analyze_video" })).toMatchObject({
      code: "FORBIDDEN",
    });
  });
  it("rejects injected grants and malformed arguments before claim", async () => {
    const s = scope();
    expect(await executeTool(s, { ...request, isAdmin: true })).toMatchObject({
      code: "INVALID_REQUEST",
    });
    expect(await executeTool(s, { ...request, arguments: { id, userId } })).toMatchObject({
      code: "INVALID_ARGUMENTS",
    });
    expect(s.claim).not.toHaveBeenCalled();
  });
  it("requires admin capability", async () => {
    const req = { ...request, name: "admin_health_count", arguments: {} };
    expect(await executeTool(scope(), req)).toMatchObject({ code: "FORBIDDEN" });
    expect(await executeTool({ ...scope(), isAdmin: async () => true }, req)).toMatchObject({
      output: { count: 3 },
    });
  });
  it("returns only validated owner metadata and records terminal status", async () => {
    const s = scope();
    expect(await executeTool(s, request)).toEqual({ status: "succeeded", output: summary });
    expect(s.finish).toHaveBeenCalledWith(request.runId, "succeeded", expect.anything());
  });
  it("denies another owner's row or invalid tool output", async () => {
    for (const row of [
      { ...summary, user_id: crypto.randomUUID() },
      { ...summary, user_id: userId, score: 4 },
    ]) {
      expect(await executeTool({ ...scope(), receipt: async () => row }, request)).toEqual({
        status: "failed",
        code: "TOOL_FAILED",
      });
    }
  });
  it.each(["BUDGET", "DUPLICATE", "FORBIDDEN"])("blocks %s before invocation", async (code) => {
    const s = scope();
    expect(await executeTool({ ...s, claim: async () => code }, request)).toMatchObject({ code });
    expect(s.receipt).not.toHaveBeenCalled();
  });
  it("records timeout and honors cancellation", async () => {
    vi.useFakeTimers();
    const s = scope();
    const work = executeTool({ ...s, receipt: () => new Promise(() => {}) }, request);
    await vi.advanceTimersByTimeAsync(5001);
    expect(await work).toMatchObject({ status: "timeout" });
    expect(s.finish).toHaveBeenCalledWith(request.runId, "timeout", expect.anything());
    expect(await executeTool(scope(), request, AbortSignal.abort())).toMatchObject({
      status: "cancelled",
    });
  });
  it("withholds results on audit failure", async () => {
    expect(
      await executeTool(
        {
          ...scope(),
          finish: async () => {
            throw Error();
          },
        },
        request,
      ),
    ).toMatchObject({ code: "AUDIT_PENDING" });
  });
});
describe("model adapter", () => {
  it("validates structured results and returns inert proposals", async () => {
    const call = { id: "a", name: "receipt_summary", arguments: { id } };
    const adapter: Provider = { complete: async () => ({ output: 1, calls: [call] }) };
    expect(await structured(adapter, { prompt: "test" }, z.number())).toEqual({
      output: 1,
      calls: [call],
    });
    await expect(structured(adapter, { prompt: "test" }, z.string())).rejects.toThrow(
      "PROVIDER_FAILURE",
    );
  });
  it("bounds unresponsive adapters", async () => {
    await expect(
      structured(
        { complete: () => new Promise(() => {}) },
        { prompt: "test" },
        z.string(),
        undefined,
        5,
      ),
    ).rejects.toThrow("TIMEOUT");
  });
});
describe("settlement", () => {
  const opts = { userId, key: "job", amount: 2 };
  it.each(["DUPLICATE_JOB", "INSUFFICIENT_CREDITS"])("never runs on %s", async (message) => {
    const work = vi.fn(async () => ({ value: 1, ref: id }));
    await expect(withCredits(async () => ({ error: { message } }), opts, work)).rejects.toThrow(
      message,
    );
    expect(work).not.toHaveBeenCalled();
  });
  it.each(["confirm_verification", "refund_verification"])("surfaces %s errors", async (fn) => {
    const rpc = vi.fn(async (name: string) => ({
      data: 8,
      error: name === fn ? { message: "failure" } : null,
    }));
    await expect(
      withCredits(rpc, opts, async () => {
        if (fn === "refund_verification") throw Error("failed");
        return { value: 1, ref: id };
      }),
    ).rejects.toThrow("SETTLEMENT_PENDING");
    expect(rpc.mock.calls.map(([name]) => name)).toEqual(["reserve_verification", fn]);
  });
});
const db = vi.hoisted(() => ({
  insert: vi.fn(async (_row: unknown) => ({ error: null })),
  update: vi.fn(() => ({ eq: async () => ({ error: null }) })),
}));
vi.mock("@/integrations/supabase/client.server", () => ({
  supabaseAdmin: {
    from: () => db,
    auth: {
      getUser: vi.fn(async (token: string) =>
        token === "valid"
          ? { data: { user: { id: userId } }, error: null }
          : { data: { user: null }, error: true },
      ),
    },
  },
}));
const raw = {
  fake_probability: 0.52,
  frame_scores: [{ t: 0, p_fake: 0.52, thumb: "data:image/png;base64,MEDIA" }],
  note: "MEDIA",
  model_version: "MEDIA",
  resolution: "MEDIA",
};
vi.mock("../lib/pipeline.server", async (importOriginal) => ({
  ...(await importOriginal<typeof import("../lib/pipeline.server")>()),
  classifyViaSpace: async () => ({ fake: 0.52, real: 0.48, raw }),
}));
it("keeps media out of persisted reports and gateway requests while preserving signed payloads", async () => {
  vi.stubEnv("RECEIPT_SIGNING_SEED", "test-only");
  vi.stubEnv("LOVABLE_API_KEY", "test-only");
  const gateway = vi.fn(async (_url: unknown, _opts: unknown) =>
    Response.json({
      choices: [{ message: { content: JSON.stringify({ en: "estimate", bn: "অনুমান" }) } }],
    }),
  );
  vi.stubGlobal("fetch", gateway);
  const report = normalizeSpaceOutput(raw, "test")!;
  expect(report.frame_scores).toEqual([{ t: 0, p_fake: 0.52 }]);
  expect(JSON.stringify(reportMetadata(report, "test"))).not.toContain("MEDIA");
  const result = await runVerification({
    file: new File(["MEDIA"], "MEDIA.mp4"),
    source: "web",
    userId,
    withExplanation: true,
    reservationKey: "job",
  });
  expect(db.insert).toHaveBeenCalledWith(
    expect.objectContaining({ reservation_key: "job", user_id: userId }),
  );
  expect(gateway).toHaveBeenCalledOnce();
  expect(db.update).toHaveBeenCalledOnce();
  expect(
    JSON.stringify([db.insert.mock.calls, db.update.mock.calls, gateway.mock.calls]),
  ).not.toContain("MEDIA");
  const { signature, signed_payload } = result.proof;
  expect(signed_payload).toEqual(canonicalPayload(JSON.parse(signed_payload)));
  expect(await verifySignature(signed_payload, signature, (await publicKeySet()).keys[0].x)).toBe(
    true,
  );
  expect(result.verdict).toBe("UNCERTAIN");
});

describe("agent POST", () => {
  const send = (token = "", body = "{}") =>
    handleAgentTool(
      new Request("https://example.invalid/api/agent-tool", {
        method: "POST",
        headers: { "content-type": "application/json", authorization: token },
        body,
      }),
    );
  it("reports disabled before accessing auth", async () => {
    vi.stubEnv("VERIFAI_AGENT_ENABLED", "false");
    expect(await (await send()).json()).toEqual({ status: "failed", code: "AGENT_DISABLED" });
  });
  it("rejects absent or invalid bearer credentials", async () => {
    vi.stubEnv("VERIFAI_AGENT_ENABLED", "true");
    expect((await send()).status).toBe(401);
    expect((await send("Bearer invalid")).status).toBe(401);
  });
  it("refuses oversized requests, forged identity, and unregistered actions", async () => {
    vi.stubEnv("VERIFAI_AGENT_ENABLED", "true");
    expect((await send("Bearer valid", " ".repeat(4097))).status).toBe(400);
    expect((await send("Bearer valid", JSON.stringify({ ...request, userId }))).status).toBe(400);
    expect(
      (await send("Bearer valid", JSON.stringify({ ...request, name: "grant_credits" }))).status,
    ).toBe(403);
  });
});

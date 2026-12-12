import { expect, it, vi, afterEach } from "vitest";
import { readFileSync } from "node:fs";
import { verificationApi } from "./verification.server";
import { DEFAULT_PRICING } from "@/lib/pricingEngine";
import { sha256Hex } from "@/lib/receiptCrypto";
import { runVerification } from "@/lib/receipts.server";

const owner = crypto.randomUUID(),
  conversation = crypto.randomUUID(),
  id = crypto.randomUUID(),
  quote = crypto.randomUUID();
const clip = new Uint8Array(readFileSync("tests/media/test.mp4"));
const query = vi.fn();
const rpc = vi.fn();
vi.mock("@/integrations/supabase/client.server", () => ({
  supabaseAdmin: {
    auth: { getUser: async () => ({ data: { user: { id: owner } }, error: null }) },
    from: (name: string) => ({
      select() {
        return this;
      },
      eq(field: string, value: string) {
        query(name, field, value);
        return this;
      },
      maybeSingle: async () => ({ data: { tool: "analyze_media::5:bn" } }),
    }),
    rpc: (...args: unknown[]) => rpc(...args),
  },
}));
vi.mock("@/lib/pricing.server", () => ({
  isSuspended: async () => false,
  getPricing: async () => DEFAULT_PRICING,
}));
vi.mock("@/lib/credits.server", () => ({ isUnlimited: async () => false }));
vi.mock("@/lib/receipts.server", () => ({ runVerification: vi.fn() }));
afterEach(() => {
  vi.unstubAllEnvs();
  vi.resetAllMocks();
});
function request(action: string, body?: Uint8Array<ArrayBuffer>, signal?: AbortSignal) {
  return new Request(
    `https://example.invalid/api/agent/verification?conversation=${conversation}&id=${id}&action=${action}&quote=${quote}${body ? "&consent=true" : ""}`,
    {
      method: "POST",
      signal,
      headers: {
        authorization: "Bearer fixture",
        "content-type": "video/mp4",
        "content-length": String(body?.length ?? 0),
      },
      body,
    },
  );
}
it("authenticates a proposal, requires consent, and never retries a disconnected analysis or exposes the clip", async () => {
  vi.stubEnv("VERIFAI_AGENT_ENABLED", "true");
  const record = {
    id,
    quote_id: quote,
    hash: await sha256Hex(clip),
    mime: "video/mp4",
    seconds: 1,
    bytes: clip.length,
    cost: 1,
    expires: new Date(Date.now() + 10000).toISOString(),
    receipt: null,
    error_code: null,
    state: "awaiting_approval",
    claimed: false,
    approval_id: null,
    approved_at: null,
    reservation: null,
  };
  let state = "awaiting_approval";
  rpc.mockImplementation(async (fn, args) => {
    if (fn === "credit_balance") return { data: 2 };
    expect(args._user).toBe(owner);
    expect(args._conversation).toBe(conversation);
    expect(args._id).toBe(id);
    if (args._action === "approve") {
      expect(args._input.cost).toBe(1);
      expect(args._input.hash).toBe(record.hash);
      state = "processing";
      return {
        data: {
          ...record,
          state,
          claimed: true,
          approval_id: crypto.randomUUID(),
          approved_at: new Date().toISOString(),
          reservation: "agent:" + id,
        },
      };
    }
    if (args._action === "fail") state = "refund_pending";
    return { data: { ...record, state } };
  });
  expect((await verificationApi(request("approve"))).status).toBe(409);
  expect(runVerification).not.toHaveBeenCalled();
  const browser = new AbortController();
  vi.mocked(runVerification).mockImplementation(async (opts) => {
    expect(opts.expectedHash).toBe(record.hash);
    expect(opts.reservationKey).toBe("agent:" + id);
    browser.abort();
    throw Error("unavailable");
  });
  const res = await verificationApi(request("approve", clip, browser.signal));
  expect(await res.json()).toMatchObject({ job: { state: "refund_pending" } });
  const retry = await verificationApi(request("approve", clip));
  expect(await retry.json()).toMatchObject({ job: { state: "refund_pending" } });
  expect(query).toHaveBeenCalledWith("agent_messages", "user_id", owner);
  expect(runVerification).toHaveBeenCalledOnce();
  expect(JSON.stringify(rpc.mock.calls)).not.toContain("ftyp");
});
it("fails closed on RPC errors", async () => {
  vi.stubEnv("VERIFAI_AGENT_ENABLED", "true");
  rpc.mockResolvedValue({ data: null, error: { message: "database credential details" } });
  const res = await verificationApi(request("quote", clip));
  expect(res.status).toBe(503);
  expect(await res.text()).not.toContain("credential");
  expect(runVerification).not.toHaveBeenCalled();
});

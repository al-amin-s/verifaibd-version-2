import { readFileSync } from "node:fs";
import { it, expect, vi, afterEach } from "vitest";
import { DEFAULT_PRICING } from "@/lib/pricingEngine";
import { reportPdf } from "@/lib/reportPdf";
import { publicKeySet, runVerification } from "@/lib/receipts.server";
import { validateClip } from "./media.server";
import { proposal } from "./chat";
import { checkReceipt, verificationApi } from "./verification.server";
import { registry, unpack } from "./verification";
import type { ReceiptRow } from "@/components/report/ReportView";

const load = (filename: string) => new Uint8Array(readFileSync("tests/media/" + filename));
const mp4 = load("test.mp4");
const insert = vi.fn(async (row: ReceiptRow) => ({ error: row ? null : "missing" }));
vi.mock("@/integrations/supabase/client.server", () => ({
  supabaseAdmin: { from: () => ({ insert }) },
}));
afterEach(() => {
  vi.unstubAllGlobals();
  vi.unstubAllEnvs();
  vi.clearAllMocks();
});
it.each([
  ["mp4", "mp4"],
  ["mov", "quicktime"],
  ["webm", "webm"],
])("demuxes %s and quotes actual duration", async (ext, type) => {
  const result = await validateClip(load("test." + ext), "video/" + type, DEFAULT_PRICING);
  expect(result.seconds).toBeCloseTo(1, 1);
  expect(result.cost).toBe(1);
  expect(result.hash).toMatch(/^[a-f0-9]{64}$/);
});
it("rejects mismatched MIME, malformed, overlong and oversized input", async () => {
  for (const bytes of [
    load("test.webm"),
    new Uint8Array(1),
    load("long.mp4"),
    new Uint8Array(26214401),
  ])
    await expect(validateClip(bytes, "video/mp4", DEFAULT_PRICING)).rejects.toThrow("MEDIA");
});
it("keeps authority out of proposals", () => {
  expect(Object.keys(registry)).toHaveLength(9);
  for (const name of Object.keys(registry)) {
    expect(proposal.safeParse({ name, arguments: {} }).success).toBe(true);
    for (const arguments_ of [{ approved: true }, { owner: crypto.randomUUID() }, { price: 1 }])
      expect(proposal.safeParse({ name, arguments: arguments_ }).success).toBe(false);
  }
  expect(unpack("explain_report::5:banglish").language).toBe("banglish");
  expect(
    proposal.safeParse({ name: "analyze_media", arguments: { id: crypto.randomUUID() } }).success,
  ).toBe(false);
});
it("blocks disabled and unsigned verification requests", async () => {
  const req = new Request("https://example.org");
  vi.stubEnv("VERIFAI_AGENT_ENABLED", "false");
  expect((await verificationApi(req)).status).toBe(503);
  vi.stubEnv("VERIFAI_AGENT_ENABLED", "true");
  expect((await verificationApi(req)).status).toBe(401);
});
async function simulate(failure?: string) {
  vi.stubEnv("RECEIPT_SIGNING_SEED", "fixture");
  const provider = vi.fn(async (url: string) => {
    if (url.endsWith("/config"))
      return Response.json({
        dependencies: [{ api_name: "analyze", inputs: [6, 7] }],
        components: [{ id: 6, type: "file" }],
      });
    if (url.endsWith("/upload")) return Response.json(["temporary"]);
    if (url.endsWith("/analyze")) {
      if (failure === "timeout") throw Error("timeout");
      if (failure === "unavailable") return new Response(null, { status: 503 });
      return Response.json({ event_id: "example" });
    }
    return new Response(
      'event: complete\ndata: ["result",{"fake_probability":0.55,"frame_scores":[{"t":0,"p_fake":0.55,"thumb":"private"}]}]\n\n',
    );
  });
  vi.stubGlobal("fetch", provider);
  const { hash } = await validateClip(mp4, "video/mp4", DEFAULT_PRICING);
  const run = () =>
    runVerification({
      file: new File([mp4], "private.mp4", { type: "video/mp4" }),
      source: "web",
      withExplanation: false,
      expectedHash: failure === "changed" ? "x" : hash,
    });
  return { run, provider, hash };
}
it.each(["timeout", "unavailable", "changed"])(
  "never resubmits inference on %s",
  async (reason) => {
    const { run, provider } = await simulate(reason);
    await expect(run()).rejects.toThrow();
    expect(provider.mock.calls.filter(([url]) => url.endsWith("/analyze"))).toHaveLength(
      reason === "changed" ? 0 : 1,
    );
    expect(insert).not.toHaveBeenCalled();
  },
);
it("uses actual pipeline, signs UNCERTAIN, verifies old keys and exports a PDF", async () => {
  const { run, hash } = await simulate();
  await run();
  const row = insert.mock.calls[0][0];
  expect(row.verdict).toBe("UNCERTAIN");
  expect(JSON.stringify(row)).not.toContain("private");
  expect(await checkReceipt(row, hash)).toBe(true);
  expect(await checkReceipt(row, "different")).toBe(false);
  expect(await checkReceipt({ ...row, signature: "invalid" })).toBe(false);
  expect(await checkReceipt({ ...row, score: 0.6 })).toBe(false);
  const historical = await publicKeySet();
  vi.stubEnv("RECEIPT_SIGNING_SEED", "next");
  expect(await checkReceipt(row)).toBe(false);
  vi.stubEnv("RECEIPT_PREVIOUS_PUBLIC_KEYS", JSON.stringify(historical.keys));
  expect(await checkReceipt(row)).toBe(true);
  const pdf = await reportPdf(
    row,
    row.report!,
    row.verdict,
    [],
    "https://example.org/report/" + row.id,
  );
  expect((await pdf.text()).slice(0, 5)).toBe("%PDF-");
});

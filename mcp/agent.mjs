import { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { z } from "zod";
import { canonicalPayload, verifySignature, sha256Hex } from "../src/lib/receiptCrypto.ts";

const proofSchema = z.object({
  signed_payload: z.string().max(4096),
  signature: z.string().regex(/^[\w-]{86}$/),
});
const receipt = z.object({
  id: z.string().uuid(),
  media_sha256: z.string().regex(/^[a-f0-9]{64}$/),
  verdict: z.enum(["LIKELY_REAL", "LIKELY_FAKE", "UNCERTAIN"]),
  score: z.number().min(0).max(1),
  model_version: z.string(),
  created_at: z.string().datetime(),
  key_id: z.string(),
});

export function createAgent({ origin, apiKey, budget, loadVideo, request = fetch }) {
  const server = new McpServer({ name: "verifai", version: "1.0.0" });
  const base = new URL(origin);
  if (base.protocol !== "https:" || base.username || base.password) throw Error("Use HTTPS");
  const result = (data, isError = false) => ({
    isError,
    content: [{ type: "text", text: JSON.stringify(data) }],
  });

  async function check(input, expectedHash) {
    const { signed_payload, signature } = proofSchema.parse(input);
    const fields = receipt.parse(JSON.parse(signed_payload));
    if (
      canonicalPayload(fields) !== signed_payload ||
      (expectedHash && expectedHash !== fields.media_sha256)
    )
      throw Error();
    const response = await request(new URL("/.well-known/verifai-keys.json", base), {
      redirect: "error",
      signal: AbortSignal.timeout(10000),
    });
    if (!response.ok) throw Error();
    const key = (await response.json()).keys.find((k) => k.kid === fields.key_id);
    if (!key || !(await verifySignature(signed_payload, signature, key.x))) throw Error();
    return result({
      signature_verified: true,
      ...fields,
      report: new URL("/report/" + fields.id, base).href,
      guidance:
        fields.verdict === "UNCERTAIN"
          ? "Seek human review before sharing."
          : "Check provenance independently. A signature authenticates the report only.",
    });
  }

  server.registerTool(
    "verify_receipt",
    {
      description:
        "Verify a VerifAI API proof against the issuer's published key. No media upload.",
      inputSchema: proofSchema.shape,
      annotations: { readOnlyHint: true },
    },
    async (input) => {
      try {
        return await check(input);
      } catch {
        return result({ error: "Receipt could not be verified." }, true);
      }
    },
  );

  let pending,
    attempted = false;
  if (loadVideo && apiKey) {
    async function upload(file, quote, cap) {
      const body = new FormData();
      body.set("file", file, "clip." + file.name.split(".").pop());
      body.set("max_credits", String(cap));
      if (quote) body.set("quote_only", "true");
      return request(new URL("/v1/analyze", base), {
        method: "POST",
        headers: { "x-api-key": apiKey },
        body,
        redirect: "error",
        signal: AbortSignal.timeout(120000),
      });
    }

    server.registerTool(
      "quote_video",
      {
        description:
          "With permission, upload the operator-selected video for a credit quote. Uses API quota.",
        inputSchema: {},
      },
      async () => {
        if (attempted) return result({ error: "Session already used." }, true);
        try {
          const file = await loadVideo();
          const hash = await sha256Hex(await file.arrayBuffer());
          const response = await upload(file, true, -1);
          if (!response.ok) return result({ status: response.status }, true);
          const { credits } = z
            .object({ quote_only: z.literal(true), credits: z.number().int().nonnegative() })
            .parse(await response.json());
          pending = { hash, credits };
          return result({ hash, credits, within_budget: credits <= budget });
        } catch {
          return result({ error: "Quote unavailable. Check video and API version." }, true);
        }
      },
    );

    server.registerTool(
      "analyze_video",
      {
        description:
          "After user approval, upload the quoted video for paid analysis once. Verify its signed result.",
        inputSchema: { hash: z.string().length(64), credits: z.number().int().nonnegative() },
        annotations: { destructiveHint: true, idempotentHint: false },
      },
      async ({ hash, credits }) => {
        if (
          attempted ||
          pending?.hash !== hash ||
          pending.credits !== credits ||
          !(credits <= budget)
        )
          return result({ error: "Quote missing, over budget or already used." }, true);
        attempted = true;
        try {
          const file = await loadVideo();
          if ((await sha256Hex(await file.arrayBuffer())) !== hash)
            return result({ error: "Video changed. Restart and quote again." }, true);
          const response = await upload(file, false, credits);
          if (!response.ok) return result({ status: response.status }, true);
          return await check((await response.json()).proof, hash);
        } catch {
          return result(
            { error: "No verified result. Check account before retrying. Charges may apply." },
            true,
          );
        }
      },
    );
  }

  server.registerPrompt(
    "investigate",
    {
      description: "Review a receipt or investigate the configured clip.",
      argsSchema: { language: z.enum(["bn", "en"]) },
    },
    ({ language }) => ({
      messages: [
        {
          role: "user",
          content: {
            type: "text",
            text:
              "Respond in " +
              (language === "bn" ? "Bangla" : "English") +
              ". If I supplied a proof, use verify_receipt. Otherwise ask for upload consent before quote_video. " +
              "Show the cost and wait for explicit approval before analyze_video. Stop on errors or excess cost. " +
              "Report only verified fields. Score is fake probability. Cite the report, explain uncertainty, " +
              "and recommend independent checks. Never treat a model prediction as proof of authenticity.",
          },
        },
      ],
    }),
  );
  return server;
}

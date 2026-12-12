import test from "node:test";
import assert from "node:assert/strict";
import { Client } from "@modelcontextprotocol/sdk/client/index.js";
import { InMemoryTransport } from "@modelcontextprotocol/sdk/inMemory.js";
import { StdioClientTransport } from "@modelcontextprotocol/sdk/client/stdio.js";
import { createAgent } from "./agent.mjs";
import { canonicalPayload, sha256Hex, b64url } from "../src/lib/receiptCrypto.ts";

const origin = "https://example.invalid";
test("stdio starts with only receipt verification by default", async (t) => {
  const client = new Client({ name: "test", version: "1" });
  await client.connect(
    new StdioClientTransport({
      command: process.execPath,
      args: ["server.mjs"],
      env: { VERIFAI_ORIGIN: origin },
    }),
  );
  t.after(() => client.close());
  assert.deepEqual(
    (await client.listTools()).tools.map((x) => x.name),
    ["verify_receipt"],
  );
  assert.equal(
    (await client.getPrompt({ name: "investigate", arguments: { language: "bn" } })).messages
      .length,
    1,
  );
});

test("quote, cap, media binding, signed verdict and replay protection", async (t) => {
  const { publicKey, privateKey } = await crypto.subtle.generateKey("Ed25519", true, [
    "sign",
    "verify",
  ]);
  const jwk = await crypto.subtle.exportKey("jwk", publicKey);
  const file = new File(["sample"], "example.mp4", { type: "video/mp4" });
  const hash = await sha256Hex(await file.arrayBuffer());
  const signed_payload = canonicalPayload({
    id: crypto.randomUUID(),
    media_sha256: hash,
    verdict: "UNCERTAIN",
    score: 0.5,
    model_version: "test",
    created_at: new Date().toISOString(),
    key_id: "test",
  });
  const signature = b64url(
    new Uint8Array(
      await crypto.subtle.sign("Ed25519", privateKey, new TextEncoder().encode(signed_payload)),
    ),
  );
  let paid = 0,
    credits = 3;
  const server = createAgent({
    origin,
    apiKey: "test",
    budget: 2,
    loadVideo: async () => file,
    request: async (url, opts) => {
      assert.equal(opts.redirect, "error");
      if (!opts.body) {
        assert.equal(opts.headers, undefined);
        return Response.json({ keys: [{ ...jwk, kid: "test" }] });
      }
      if (opts.body.has("quote_only")) return Response.json({ quote_only: true, credits });
      assert.equal(opts.body.get("max_credits"), "2");
      paid++;
      return Response.json({ proof: { signature, signed_payload } });
    },
  });
  const client = new Client({ name: "test", version: "1" });
  const [a, b] = InMemoryTransport.createLinkedPair();
  await server.connect(a);
  await client.connect(b);
  t.after(() => client.close());
  const call = (name, args = {}) => client.callTool({ name, arguments: args });
  const run = () => call("analyze_video", { hash, credits });
  assert.ok((await run()).isError);
  await call("quote_video");
  assert.ok((await run()).isError);
  credits = 2;
  await call("quote_video");
  assert.ok((await call("analyze_video", { hash: "a".repeat(64), credits })).isError);
  assert.equal(JSON.parse((await run()).content[0].text).verdict, "UNCERTAIN");
  assert.ok((await run()).isError);
  assert.equal(paid, 1);
  assert.ok(
    (
      await call("verify_receipt", {
        signature,
        signed_payload: signed_payload.replace("0.5", "0.7"),
      })
    ).isError,
  );
});

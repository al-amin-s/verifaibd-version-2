// Run in an isolated process with no environment credentials after the local Vercel build.
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
const root = new URL("../.vercel/output/functions/__server.func/", import.meta.url);
const meta = JSON.parse(readFileSync(new URL(".vc-config.json", root), "utf8"));
assert.equal(meta.runtime, "nodejs24.x");
assert.equal(meta.supportsResponseStreaming, true);
process.env.VERIFAI_AGENT_ENABLED = "false";
process.env.VERIFAI_MCP_ENABLED = "false";
let attempts = 0;
globalThis.fetch = async () => {
  attempts++;
  throw Error("Offline fixture");
};
const handler = (await import(new URL("index.mjs", root))).default;
for (const [path, expected] of [
  ["/api/agent/chat", 503],
  ["/api/agent/mcp", 503],
  ["/api/analyze-image", 401],
]) {
  const request = new Request("https://fixture.invalid" + path, {
    method: "POST",
    body: "{}",
    headers: { "content-type": "application/json" },
  });
  const response = await handler.fetch(request, {});
  assert.equal(response.status, expected, path);
  assert.match(response.headers.get("content-type"), /application\/json/);
  await response.body?.cancel();
}
assert.equal(attempts, 0);
console.log("PASS offline Vercel handler, disabled routes, auth and zero outbound fetches");

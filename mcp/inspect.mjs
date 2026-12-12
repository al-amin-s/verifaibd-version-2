// Operator CLI only. Never import into the gateway or browser.
import { fileURLToPath } from "node:url";
import { Client } from "@modelcontextprotocol/sdk/client/index.js";
import { StdioClientTransport } from "@modelcontextprotocol/sdk/client/stdio.js";
const env = {};
for (const name of ["VERIFAI_ORIGIN", "VERIFAI_VIDEO", "VERIFAI_API_KEY", "VERIFAI_MAX_CREDITS"])
  if (process.env[name]) env[name] = process.env[name];
const client = new Client({ name: "verifai-local-inspection", version: "1" });
const options = { timeout: 8000 };
try {
  await client.connect(
    new StdioClientTransport({
      command: process.execPath,
      args: [fileURLToPath(new URL("./server.mjs", import.meta.url))],
      env,
      stderr: "ignore",
    }),
    options,
  );
  const { tools } = await client.listTools({}, options);
  console.log(JSON.stringify({ identity: client.getServerVersion(), tools }, null, 2));
} catch {
  console.error("Local MCP discovery failed");
  process.exitCode = 1;
} finally {
  await client.close();
}

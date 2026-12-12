import test from "node:test";
import assert from "node:assert/strict";
import { createServer } from "node:http";
import { once } from "node:events";
import { z } from "zod";
import { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import { StreamableHTTPServerTransport } from "@modelcontextprotocol/sdk/server/streamableHttp.js";
import { StreamableHTTPClientTransport } from "@modelcontextprotocol/sdk/client/streamableHttp.js";
import {
  session,
  safeFetch,
  endpoint,
  pin,
  outputFor,
  argumentsFor,
  validator,
  safe,
  alias,
} from "./transport.mjs";
import { gateway } from "./http.mjs";
import { permitted } from "./service.mjs";

async function listen(server, t) {
  server.listen(0, "127.0.0.1");
  await once(server, "listening");
  t.after(() => {
    server.closeAllConnections();
    server.close();
  });
  return new URL("http://127.0.0.1:" + server.address().port + "/agent");
}
test("real SDK HTTP handshake, list, structured result, disconnect and new session", async (t) => {
  const server = createServer(async (req, res) => {
    if (req.method !== "POST") {
      res.writeHead(405);
      res.end();
      return;
    }
    const sdk = new McpServer({ name: "fixture", version: "1.0" });
    sdk.registerTool(
      "echo",
      {
        description: "Echo",
        inputSchema: { message: z.string() },
        outputSchema: { result: z.string() },
      },
      async ({ message }) => ({
        content: [{ type: "text", text: message }],
        structuredContent: { result: message },
      }),
    );
    const transport = new StreamableHTTPServerTransport({
      sessionIdGenerator: undefined,
      enableJsonResponse: true,
    });
    await sdk.connect(transport);
    res.on("close", () => void sdk.close());
    await transport.handleRequest(req, res);
  });
  const url = await listen(server, t);
  const run = (name) =>
    session(
      new StreamableHTTPClientTransport(url, {
        fetch: (u, init) =>
          safeFetch(u, init, { endpoint: url.href }, AbortSignal.timeout(5000), undefined),
      }),
      "fixture",
      AbortSignal.timeout(5000),
      async ({ tools, protocol, call }) => {
        assert.match(protocol, /^20/);
        assert.equal(tools.length, 1);
        assert.equal(tools[0].name, "echo");
        return outputFor(tools[0], await call(tools[0], { message: name }));
      },
    );
  for (const name of ["বাংলা", "test"]) assert.deepEqual(await run(name), { result: name });
  await assert.rejects(
    session(new StreamableHTTPClientTransport(url), "wrong", AbortSignal.timeout(5000), () => {}),
    /IDENTITY/,
  );
  server.closeAllConnections();
  server.close();
  await assert.rejects(run("offline"));
});
test("gateway rejects unauthorized access and non-routes", async (t) => {
  const secret = "x".repeat(32);
  const url = await listen(gateway({ action: async () => ({ pass: true }) }, secret), t);
  assert.equal((await fetch(url)).status, 401);
  const options = {
    method: "POST",
    headers: { authorization: "Bearer " + secret },
    body: JSON.stringify({ user: crypto.randomUUID(), input: {} }),
  };
  assert.equal((await fetch(new URL("/other", url), options)).status, 404);
  assert.deepEqual(await (await fetch(url, options)).json(), { pass: true });
});
test("no localhost, credentials, arbitrary ports, private, metadata, IPv6 aliases or mixed DNS", async () => {
  for (const url of [
    "http://example.com/",
    "https://localhost/",
    "https://127.1/",
    "https://user@server.example/",
    "https://metadata.google.internal/",
    "https://server.example:444/",
    "https://server.example/?token=123",
  ])
    assert.throws(() => endpoint(url));
  const host = endpoint("https://example.org/mcp").hostname;
  for (const address of [
    "10.0.0.2",
    "169.254.169.254",
    "127.0.0.1",
    "192.168.0.3",
    "::ffff:192.168.1.1",
    "::1",
    "fc00::1",
    "fe80::2",
    "100.64.0.2",
  ])
    await assert.rejects(
      pin(host, async () => [{ address: "8.8.8.8" }, { address }]),
      /ADDRESS/,
    );
  let dns = "8.8.8.8";
  const resolve = async () => [{ address: dns, family: 4 }];
  const fixed = await pin(host, resolve);
  dns = "127.0.0.1";
  fixed(host, {}, (error, address) => {
    assert.ifError(error);
    assert.equal(address, "8.8.8.8");
  });
  await assert.rejects(pin(host, resolve));
});
test("remote credentials stay pinned, redirects blocked and oversized response interrupted", async () => {
  const config = { endpoint: "https://example.org/mcp", token: "remote" };
  const send = (fn) =>
    safeFetch(config.endpoint, { headers: {} }, config, AbortSignal.timeout(500), undefined, fn);
  await assert.rejects(
    send(async (_, init) => {
      assert.equal(init.redirect, "manual");
      assert.equal(init.headers.get("authorization"), "Bearer remote");
      return new Response(null, { status: 302, headers: { location: "http://localhost/" } });
    }),
    /REMOTE_DENIED/,
  );
  await assert.rejects(
    (await send(async () => new Response("x".repeat(262145)))).text(),
    /OVERSIZE/,
  );
});
test("bounded schemas, structured output, credential and argument restrictions", () => {
  const tool = {
    inputSchema: {
      type: "object",
      properties: { user_id: { type: "string" }, message: { type: "string" } },
    },
    outputSchema: { type: "object", required: ["ok"], properties: { ok: { type: "boolean" } } },
  };
  assert.throws(() => argumentsFor(tool, { owner: "guessed" }));
  assert.throws(() => argumentsFor(tool, { user_id: "other" }));
  assert.throws(() => argumentsFor(tool, { message: 5 }));
  assert.throws(() => argumentsFor(tool, { message: "Bearer abc" }));
  assert.throws(() => safe({ value: "x".repeat(10000) }));
  assert.throws(() => validator({ type: "object", $ref: "https://example.org" }));
  assert.throws(() => outputFor(tool, { structuredContent: { ok: "false" } }));
  assert.throws(() => outputFor({}, { content: [{ type: "image", data: "binary" }] }));
  assert.throws(() => outputFor({}, { structuredContent: { text: "credential" } }, "credential"));
  assert.notEqual(alias("a", "x"), alias("b", "x"));
});
test("role, approval, owner context and effects checked independently", () => {
  const config = { endpoint: "https://example.org/mcp", identity: "sample" };
  const t = {
    ...config,
    enabled: true,
    present: true,
    auth: "none",
    status: "connected",
    approval: "approved",
  };
  for (const permission of ["public", "authenticated"])
    assert.ok(permitted({ ...t, permission }, false, config));
  for (const change of [
    { permission: "owned" },
    { permission: "admin" },
    { permission: "public", effects: true },
    { approval: "pending" },
    { approval: "revoked" },
    { status: "unhealthy" },
    { enabled: false },
  ])
    assert.equal(permitted({ ...t, ...change }, false, config), false);
  assert.ok(
    permitted({ ...t, permission: "owned" }, false, { ...config, contextKey: "x".repeat(32) }),
  );
});
test("timeouts interrupt a stalled connect and tool without replay", async (t) => {
  const requests = [];
  const url = await listen(
    createServer(async (req, res) => {
      if (req.method !== "POST") {
        res.writeHead(405);
        res.end();
        return;
      }
      let body = "";
      for await (const chunk of req) body += chunk;
      const input = JSON.parse(body);
      requests.push(input.method);
      if (input.method === "tools/call") return;
      if (!input.id && input.id !== 0) {
        res.writeHead(202);
        res.end();
        return;
      }
      const result =
        input.method === "initialize"
          ? {
              protocolVersion: input.params.protocolVersion,
              capabilities: { tools: {} },
              serverInfo: { name: "fixture", version: "1" },
            }
          : { tools: [{ name: "stall", inputSchema: { type: "object", properties: {} } }] };
      res.setHeader("Content-Type", "application/json");
      res.end(JSON.stringify({ jsonrpc: "2.0", id: input.id, result }));
    }),
    t,
  );
  const transport = new StreamableHTTPClientTransport(url);
  await assert.rejects(
    session(transport, "fixture", AbortSignal.timeout(500), async ({ tools, call }) =>
      call(tools[0], {}),
    ),
  );
  assert.equal(requests.filter((m) => m === "tools/call").length, 1);
  const stalled = await listen(
    createServer(() => {}),
    t,
  );
  await assert.rejects(
    session(
      new StreamableHTTPClientTransport(stalled),
      "fixture",
      AbortSignal.timeout(100),
      () => {},
    ),
  );
});

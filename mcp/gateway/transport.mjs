import { lookup } from "node:dns/promises";
import { createHash, createHmac } from "node:crypto";
import ipaddr from "ipaddr.js";
import { Agent, fetch as send } from "undici";
import Ajv from "ajv";
import { Client } from "@modelcontextprotocol/sdk/client/index.js";
import { StreamableHTTPClientTransport } from "@modelcontextprotocol/sdk/client/streamableHttp.js";

export function ensure(value, code = "INVALID") {
  if (!value) throw Error(code);
}
export const hash = (value) => createHash("sha256").update(JSON.stringify(value)).digest("hex");
export const size = (value) => Buffer.byteLength(JSON.stringify(value));
export const alias = (server, name) => "mcp_" + hash([server, name]).slice(0, 32);
export function endpoint(raw) {
  const u = new URL(raw);
  ensure(
    u.protocol === "https:" &&
      !u.port &&
      !u.username &&
      !u.password &&
      !u.search &&
      !u.hash &&
      u.href === raw &&
      /^(?:[a-z0-9-]+\.)+[a-z]{2,63}$/.test(u.hostname) &&
      !/(^|\.)(localhost|internal|local|lan|home|test|invalid|arpa|metadata|onion)$/.test(
        u.hostname,
      ),
    "ENDPOINT",
  );
  return u;
}
export async function pin(host, resolve = lookup) {
  const records = await resolve(host, { all: true, verbatim: true });
  ensure(
    records.length &&
      records.every(({ address }) => {
        const ip = ipaddr.parse(address);
        return (
          ip.range() === "unicast" && (ip.kind() === "ipv4" || ip.match(ipaddr.parse("2000::"), 3))
        );
      }),
    "ADDRESS",
  );
  const first = records[0];
  return (name, options, cb) =>
    name !== host
      ? cb(Error("ADDRESS"))
      : options.all
        ? cb(null, [first])
        : cb(null, first.address, first.family);
}
export async function safeFetch(url, init, config, signal, dispatcher, sendRequest = send) {
  ensure(String(url) === config.endpoint, "ENDPOINT");
  const headers = new Headers(init.headers);
  if (config.token) headers.set("authorization", "Bearer " + config.token);
  if (config.context) headers.set("x-verifai-context", config.context);
  const result = await sendRequest(url, {
    ...init,
    headers,
    dispatcher,
    redirect: "manual",
    signal: AbortSignal.any([signal, ...(init.signal ? [init.signal] : [])]),
  });
  if (
    (result.status >= 300 && result.status < 400) ||
    result.status === 401 ||
    result.status === 403
  ) {
    await result.body?.cancel();
    throw Error("REMOTE_DENIED");
  }
  // Bound decompressed bytes before the SDK parses JSON or SSE.
  let bytes = 0;
  const stream = result.body?.pipeThrough(
    new TransformStream({
      transform(chunk, controller) {
        bytes += chunk.byteLength;
        ensure(bytes <= 262144, "OVERSIZE");
        controller.enqueue(chunk);
      },
    }),
  );
  return new Response(stream, { status: result.status, headers: result.headers });
}
const unsafe =
  /(?:password|authorization|private[_ -]?key|api[_ -]?key|access[_ -]?token|refresh[_ -]?token|secret|bearer\s+|data:.*base64|[a-z0-9+/=_-]{180,}|__proto__|constructor|prototype)/i;
export function safe(value, limit = 8192, depth = 0) {
  ensure(depth <= 10 && size(value) <= limit, "OVERSIZE");
  if (typeof value === "string")
    ensure(!unsafe.test(value) && !/[\u202a-\u202e\u2066-\u2069]/.test(value), "SENSITIVE");
  if (value && typeof value === "object")
    for (const [key, v] of Object.entries(value)) {
      ensure(!unsafe.test(key), "SENSITIVE");
      safe(v, limit, depth + 1);
    }
  return value;
}
// Deliberately small JSON Schema subset. No dynamic references, remote loaders or regexes.
const supported = new Set([
  "type",
  "properties",
  "required",
  "additionalProperties",
  "items",
  "minimum",
  "maximum",
  "minLength",
  "maxLength",
  "minItems",
  "maxItems",
  "enum",
  "description",
  "title",
  "default",
  "$schema",
]);
function schema(node, depth = 0) {
  ensure(
    depth < 6 &&
      ["object", "string", "integer", "number", "boolean", "array", "null"].includes(node.type) &&
      Object.keys(node).every((k) => supported.has(k)),
    "SCHEMA",
  );
  ensure(
    node.additionalProperties === undefined || typeof node.additionalProperties === "boolean",
    "SCHEMA",
  );
  for (const [key, p] of Object.entries(node.properties ?? {})) {
    ensure(/^[a-zA-Z][\w.-]{0,63}$/.test(key), "SCHEMA");
    schema(p, depth + 1);
  }
  if (node.type === "array") schema(node.items, depth + 1);
}
export function validator(source) {
  safe(source, 12288);
  schema(source);
  ensure(source.type === "object", "SCHEMA");
  const s = structuredClone(source);
  delete s.$schema;
  const validate = new Ajv({ strict: true, ownProperties: true, addUsedSchema: false }).compile(s);
  return (data) => ({ valid: validate(data), errorMessage: "Invalid data" });
}
export function argumentsFor(tool, args) {
  safe(args, 4096);
  ensure(validator(tool.inputSchema)(args).valid, "ARGUMENTS");
  function check(data, s) {
    if (Array.isArray(data)) {
      for (const v of data) check(v, s.items);
      return;
    }
    if (data && typeof data === "object")
      for (const [key, v] of Object.entries(data)) {
        ensure(
          Object.hasOwn(s.properties ?? {}, key) &&
            !/^(user_?id|owner_?id|tenant_?id|account_?id|actor|role|approval|approved|token)$/i.test(
              key,
            ),
          "ARGUMENTS",
        );
        check(v, s.properties[key]);
      }
  }
  check(args, tool.inputSchema);
  return args;
}
export function outputFor(tool, result, token) {
  ensure(!result.isError, "TOOL_ERROR");
  const data =
    result.structuredContent ??
    result.content.map((c) => {
      ensure(c.type === "text", "OUTPUT");
      return c.text;
    });
  ensure(!token || !JSON.stringify(data).includes(token), "SENSITIVE");
  safe(data);
  if (tool.outputSchema) ensure(validator(tool.outputSchema)(data).valid, "OUTPUT");
  return data;
}
export async function session(transport, expected, signal, operation) {
  const client = new Client(
    { name: "verifai-gateway", version: "1.0.0" },
    { jsonSchemaValidator: { getValidator: validator } },
  );
  const options = { signal, timeout: 15000 };
  try {
    await client.connect(transport, options);
    ensure(
      client.getServerVersion()?.name === expected && client.getServerCapabilities()?.tools,
      "IDENTITY",
    );
    const tools = [];
    let cursor;
    for (let page = 0; page < 4; page++) {
      signal.throwIfAborted();
      const list = await client.listTools({ cursor }, options);
      for (const item of list.tools) {
        const { name, description = "", inputSchema, outputSchema } = item;
        ensure(
          /^[\w.-]{1,100}$/.test(name) && !tools.some((t) => t.name === name) && tools.length < 64,
          "CATALOG",
        );
        const tool = { name, description, inputSchema, ...(outputSchema ? { outputSchema } : {}) };
        safe(tool, 16384);
        validator(inputSchema);
        tools.push(tool);
      }
      cursor = list.nextCursor;
      if (!cursor) break;
    }
    ensure(!cursor && size(tools) <= 196608, "CATALOG");
    return await operation({
      tools,
      protocol: transport.protocolVersion,
      version: client.getServerVersion().version,
      call: async (tool, args) => {
        signal.throwIfAborted();
        const result = await client.callTool(
          { name: tool.name, arguments: argumentsFor(tool, args) },
          undefined,
          options,
        );
        return result;
      },
    });
  } finally {
    if (transport.sessionId && !signal.aborted) {
      let timer;
      try {
        await Promise.race([
          transport.terminateSession().catch(() => {}),
          new Promise((resolve) => {
            timer = setTimeout(resolve, 750);
          }),
        ]);
      } finally {
        clearTimeout(timer);
      }
    }
    await client.close().catch(() => {});
  }
}
export async function remote(config, timeout, operation, scope) {
  const url = endpoint(config.endpoint);
  const signal = AbortSignal.timeout(timeout);
  let pool;
  try {
    const run = async () => {
      const lookup = await pin(url.hostname);
      signal.throwIfAborted();
      pool = new Agent({ connect: { lookup, timeout: 5000 }, connections: 3, pipelining: 1 });
      let context;
      if (scope) {
        ensure(config.contextKey?.length >= 32, "SCOPE");
        const body = Buffer.from(
          JSON.stringify({ ...scope, exp: Date.now() + timeout, aud: config.endpoint }),
        ).toString("base64url");
        context =
          body + "." + createHmac("sha256", config.contextKey).update(body).digest("base64url");
      }
      const transport = new StreamableHTTPClientTransport(url, {
        fetch: (u, init) => safeFetch(u, init, { ...config, context }, signal, pool),
        reconnectionOptions: { maxRetries: 0 },
      });
      return session(transport, config.identity, signal, operation);
    };
    return await Promise.race([
      run(),
      new Promise((_, reject) =>
        signal.addEventListener("abort", () => reject(Error("TIMEOUT")), { once: true }),
      ),
    ]);
  } catch (e) {
    throw Error(
      signal.aborted
        ? "TIMEOUT"
        : [
              "IDENTITY",
              "SCHEMA",
              "SENSITIVE",
              "TOOL_ERROR",
              "OVERSIZE",
              "OUTPUT",
              "CHANGED",
              "DENIED",
              "ARGUMENTS",
            ].includes(e.message)
          ? e.message
          : "OFFLINE",
    );
  } finally {
    await pool?.destroy();
  }
}

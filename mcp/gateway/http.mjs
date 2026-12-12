import { createServer } from "node:http";
import { timingSafeEqual, createHash } from "node:crypto";
import { z } from "zod";
import { ensure, size } from "./transport.mjs";
const digest = (v) => createHash("sha256").update(v).digest();
export function gateway(service, secret) {
  ensure(secret?.length >= 32);
  let active = 0;
  return createServer({ requestTimeout: 10000, headersTimeout: 5000 }, async (req, res) => {
    const reply = (status, data) => {
      res.writeHead(status, { "content-type": "application/json", "cache-control": "no-store" });
      res.end(JSON.stringify(data));
    };
    if (!timingSafeEqual(digest(req.headers.authorization ?? ""), digest("Bearer " + secret)))
      return reply(401, { code: "DENIED" });
    if (req.method !== "POST" || !["/admin", "/agent"].includes(req.url)) return reply(404, {});
    if (active >= 12) return reply(429, { code: "BUSY" });
    active++;
    try {
      let body = "";
      req.setEncoding("utf8");
      for await (const piece of req) {
        body += piece;
        ensure(Buffer.byteLength(body) <= 12288, "OVERSIZE");
      }
      const { user, input } = z
        .object({ user: z.string().uuid(), input: z.record(z.unknown()) })
        .strict()
        .parse(JSON.parse(body));
      const data = await (req.url === "/admin" ? service.manage : service.action)(user, input);
      ensure(size(data) <= 4194304, "OVERSIZE");
      reply(200, data);
    } catch (e) {
      const code = [
        "DENIED",
        "TIMEOUT",
        "CHANGED",
        "OFFLINE",
        "BACKOFF",
        "SENSITIVE",
        "SCHEMA",
        "IDENTITY",
        "OVERSIZE",
        "ARGUMENTS",
      ].includes(e.message)
        ? e.message
        : "INVALID";
      reply(code === "DENIED" ? 403 : 400, { code });
    } finally {
      active--;
    }
  });
}

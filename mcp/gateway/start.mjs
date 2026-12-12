import { Pool } from "pg";
import { z } from "zod";
import { gateway } from "./http.mjs";
import { endpoint, ensure } from "./transport.mjs";
import { service } from "./service.mjs";
const env = process.env;
try {
  const targets = z
    .record(
      z.string().regex(/^[a-z][a-z0-9_-]{0,39}$/),
      z
        .object({
          endpoint: z.string(),
          identity: z.string().regex(/^[\w.-]{1,100}$/),
          token: z.string().min(16).optional(),
          contextKey: z.string().min(32).optional(),
        })
        .strict(),
    )
    .parse(JSON.parse(env.MCP_TARGETS_JSON));
  for (const c of Object.values(targets)) endpoint(c.endpoint);
  const connectionString = env.MCP_DATABASE_URL;
  ensure(connectionString && !new URL(connectionString).search);
  const pool = new Pool({
    connectionString,
    ssl: { rejectUnauthorized: true, ca: env.MCP_DB_CA },
    max: 8,
    connectionTimeoutMillis: 4000,
    statement_timeout: 5000,
    idle_in_transaction_session_timeout: 8000,
  });
  pool.on("error", () => console.error("Gateway database unavailable"));
  const app = service(pool, targets, Buffer.from(env.MCP_SEAL_KEY, "base64"));
  const server = gateway(app, env.MCP_GATEWAY_SECRET);
  let checking = false;
  const timer = setInterval(async () => {
    if (checking) return;
    checking = true;
    try {
      await app.tick();
    } catch {
      console.error("MCP maintenance unavailable");
    } finally {
      checking = false;
    }
  }, 30000);
  server.listen(Number(env.PORT ?? 8788), env.MCP_BIND ?? "127.0.0.1");
  process.once("SIGTERM", () => {
    clearInterval(timer);
    server.close(() => pool.end());
  });
} catch {
  console.error("Invalid gateway configuration");
  process.exitCode = 1;
}

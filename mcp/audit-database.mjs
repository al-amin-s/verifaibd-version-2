// Metadata only. Never pass the supplied URI through to pg or its error messages.
import pg from "pg";
import { readFileSync } from "node:fs";
const directory = new URL("../docs/database-initialization/", import.meta.url);
const read = (name) => readFileSync(new URL(name, directory), "utf8");
const host = "aws-1-ap-northeast-2.pooler.supabase.com";
const ref = "sikrksokimfhnocfamqe";
const user = "verifai_audit";
let client;
let step = "SUPABASE_AUDIT_DATABASE_URL missing or invalid";
try {
  const url = new URL(process.env.SUPABASE_AUDIT_DATABASE_URL);
  if (
    !["postgres:", "postgresql:"].includes(url.protocol) ||
    url.hostname !== host ||
    url.port !== "5432" ||
    decodeURIComponent(url.username) !== user + "." + ref ||
    url.pathname !== "/postgres" ||
    !url.password ||
    url.hash ||
    [...url.searchParams].some(
      ([k, v]) => k !== "sslmode" || !["require", "verify-full"].includes(v),
    )
  )
    throw Error();
  step = "TLS session pooler connection";
  client = new pg.Client({
    host,
    port: 5432,
    database: "postgres",
    user: user + "." + ref,
    password: decodeURIComponent(url.password),
    ssl: {
      rejectUnauthorized: true,
      servername: host,
      ca: process.env.SUPABASE_AUDIT_DB_CA || undefined,
    },
    connectionTimeoutMillis: 10000,
    options: "-c default_transaction_read_only=on",
  });
  await client.connect();
  if (!client.connection.stream.authorized) throw Error();
  step = "audit role and privileges";
  await client.query("BEGIN ISOLATION LEVEL REPEATABLE READ READ ONLY");
  await client.query("SET LOCAL statement_timeout='15s'");
  const {
    rows: [info],
  } =
    await client.query(`SELECT current_user AS actor,session_user AS login,current_database() AS db,
 current_setting('transaction_read_only') AS ro,current_setting('server_version') AS version,
 has_schema_privilege(current_user,'public','USAGE') AS usage_ok,
 has_schema_privilege(current_user,'public','CREATE') AS can_create,
 EXISTS (SELECT FROM pg_roles WHERE pg_has_role(current_user,oid,'MEMBER')
 AND (rolsuper OR rolcreatedb OR rolcreaterole OR rolreplication OR rolbypassrls OR rolname IN ('pg_write_all_data','service_role','verifai_gateway'))) AS elevated,
 EXISTS(SELECT FROM pg_class WHERE relnamespace='public'::regnamespace AND relkind IN ('r','p','v')
 AND (has_table_privilege(current_user,oid,'INSERT,UPDATE,DELETE,TRUNCATE') OR has_any_column_privilege(current_user,oid,'INSERT,UPDATE'))) AS writable`);
  if (
    info.actor !== user ||
    info.login !== user ||
    info.db !== "postgres" ||
    info.ro !== "on" ||
    !info.usage_ok ||
    info.can_create ||
    info.elevated ||
    info.writable
  )
    throw Error();
  console.log({ ref, verifiedTLS: true, ...info });
  step = "metadata";
  const query = read("00-preflight.sql")
    .split("SELECT jsonb_build_object(")[1]
    .split(" AS preflight;")[0];
  const {
    rows: [{ catalog }],
  } = await client.query("SELECT jsonb_build_object(" + query + " AS catalog");
  console.log(JSON.stringify(catalog));
  step = "migration ledgers";
  for (const [name, columns] of [
    ["supabase_migrations.schema_migrations", "version"],
    ["drizzle.__drizzle_migrations", "hash,created_at"],
    ["verifai_init.applied", "position,checksum"],
    ["verifai_init.baseline_v411", "position,checksum"],
  ]) {
    const {
      rows: [table],
    } = await client.query(
      "SELECT relkind,has_table_privilege(oid,'SELECT') AS readable FROM pg_class WHERE oid=to_regclass($1)",
      [name],
    );
    if (table?.relkind !== "r" || !table.readable) {
      console.log(name, table ? "blocked" : "not detected");
      continue;
    }
    const { rows } = await client.query("SELECT " + columns + " FROM " + name + " ORDER BY 1");
    console.log(
      name,
      rows.map((row) =>
        Object.values(row).map((v) =>
          /^(?:[0-9]{1,16}|[a-f0-9]{64})$/.test(String(v)) ? v : "unrecognized",
        ),
      ),
    );
  }
} catch (e) {
  console.error(
    "BLOCKED",
    step,
    ["ECONNREFUSED", "ENOTFOUND", "ETIMEDOUT", "28P01", "42501"].includes(e.code) ? e.code : "",
  );
  process.exitCode = 1;
} finally {
  if (client?.connection.stream.authorized) await client.query("ROLLBACK").catch(() => {});
  await client?.end().catch(() => {});
}

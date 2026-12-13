// Run from project root with @electric-sql/pglite available. SELECT only, no DDL.
import { PGlite } from "@electric-sql/pglite";
import { readFileSync } from "node:fs";
import assert from "node:assert/strict";
const source = readFileSync("docs/database-initialization/02-foundation.sql", "utf8");
const gates = [
  ...source.matchAll(
    /IF NOT \(\s*(\(current_user = 'service_role'[\s\S]*?)\s*\) THEN\s*RAISE EXCEPTION/g,
  ),
];
assert.equal(gates.length, 2);
const db = new PGlite();
try {
  await db.query("BEGIN READ ONLY");
  for (const [, expr] of gates) {
    const sql =
      "SELECT (" +
      expr
        .replaceAll("current_user", "$1::text")
        .replaceAll("session_user", "$2::text")
        .replaceAll("current_setting('request.jwt.claims', true)", "$3::text")
        .replaceAll("current_setting('verifai.bootstrap_user',true)", "$4::text")
        .replaceAll("NEW.id::text", "'subject'") +
      ") AS allowed";
    for (const actor of ["anon", "authenticated", "service_role", "postgres"]) {
      for (const role of [null, "", "{}", '{"role":"authenticated"}', '{"role":"service_role"}']) {
        const { rows } = await db.query(sql, [actor, actor, role, null]);
        assert.equal(
          rows[0].allowed,
          actor === "service_role" && role === '{"role":"service_role"}',
        );
      }
    }
    for (const actor of ["anon", "authenticated", "postgres"]) {
      const { rows } = await db.query(sql, [actor, actor, null, "subject"]);
      assert.equal(rows[0].allowed, actor === "postgres");
    }
  }
  for (const [, expr] of source.matchAll(
    /(CASE WHEN NEW\.raw_user_meta_data.*?ELSE 'citizen' END)/g,
  )) {
    const q = "SELECT " + expr.replaceAll("NEW.raw_user_meta_data", "$1::jsonb") + " AS result";
    for (const role of ["admin", "organization", "citizen", null]) {
      const { rows } = await db.query(q, [JSON.stringify({ role })]);
      assert.equal(rows[0].result, role === "organization" ? role : "citizen");
    }
  }
  console.log("Role predicates passed in read-only expression fixtures");
} finally {
  await db.query("ROLLBACK");
  await db.close();
}

// Offline contract checks only. Database privilege probes are packaged in 07-security.sql.
import { readFileSync } from "node:fs";
import { createHash } from "node:crypto";
import { it, expect } from "vitest";

const read = (path: string) => readFileSync(path, "utf8");
const dir = "docs/database-initialization/";
const manifest = JSON.parse(read(dir + "migration-manifest.json"));
const foundation = read(dir + "02-foundation.sql");
const app = read(dir + "03-drizzle.sql");
const bootstrap = read(dir + "admin-bootstrap.sql");
it("checks every migration and package checksum", () => {
  expect(manifest.entries).toHaveLength(43);
  const files = new Set();
  for (const { file, order, stage, sha256 } of manifest.entries) {
    files.add(file);
    expect(createHash("sha256").update(read(file)).digest("hex")).toBe(sha256);
    expect(
      read(dir + stage + ".sql").split("VALUES (" + order + ",'" + file + "','" + sha256 + "')"),
    ).toHaveLength(2);
  }
  expect(files.size).toBe(43);
  for (const [file, hash] of Object.entries(manifest.scripts))
    expect(
      createHash("sha256")
        .update(read(dir + file))
        .digest("hex"),
    ).toEqual(hash);
});
it("never confirms or promotes by email or trusts raw signup roles", () => {
  expect(foundation + app).not.toMatch(
    /update\s+auth\.users|set\s+is_admin\s*=\s*true|create (?:or replace )?function public\.grant_owner_admin/i,
  );
  expect(foundation.match(/IN \('journalist','researcher','organization'\)/g)).toHaveLength(2);
  expect(foundation).not.toMatch(/coalesce\(new\.raw_user_meta_data->>'role'/i);
});
it.each(["anon", "authenticated"])(
  "requires a grants check for %s and guards both profile fields",
  (role) => {
    const checks = read(dir + "07-security.sql");
    expect(checks).toContain("'" + role + "'");
    for (const field of ["role", "is_admin"])
      expect(checks).toContain(
        "has_column_privilege(client,'public.profiles','" + field + "','UPDATE')",
      );
    expect(app).toContain("REVOKE ALL ON public.profiles FROM PUBLIC, anon, authenticated");
    expect(foundation.match(/IS NOT DISTINCT FROM 'service_role'/g)).toHaveLength(2);
    expect(foundation).toContain("current_user = 'service_role'");
    expect(foundation).not.toContain("<> 'service_role'");
  },
);
it("makes bootstrap explicit, auditable and fail closed on missing or unconfirmed profiles", () => {
  expect(bootstrap).toContain("subject_id uuid := NULL");
  expect(bootstrap).toContain("email_confirmed_at IS NOT NULL");
  expect(bootstrap.match(/IF NOT FOUND THEN RAISE EXCEPTION/g)).toHaveLength(2);
  expect(bootstrap).toContain("INSERT INTO public.admin_assignment_audit");
  expect(bootstrap + app).not.toMatch(/exception\s+when\s+others\s+then\s+return\s+new/i);
});

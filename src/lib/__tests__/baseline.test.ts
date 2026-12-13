import { readFileSync } from "node:fs";
import { createHash } from "node:crypto";
import { expect, it } from "vitest";

const root = "docs/database-initialization/";
const read = (file: string) => readFileSync(file, "utf8");
const manifest = JSON.parse(read(root + "migration-manifest.json"));
const hash = (file: string) => createHash("sha256").update(readFileSync(file)).digest("hex");

it("pins all historical files separately from the ten v1 revisions", () => {
  let changes = 0;
  const versions = new Set<string>();
  for (const row of manifest.entries) {
    expect(hash(row.historical)).toBe(row.original);
    if (row.candidate !== row.original) changes++;
    if (row.sha256 !== row.original) expect(row.file.startsWith(root + "baseline/")).toBe(true);
    versions.add(row.version);
  }
  expect(changes).toBe(10);
  expect(versions.size).toBe(43);
});
it("keeps baseline evidence separate from native migration ledgers", () => {
  const sql = Object.keys(manifest.scripts)
    .map((file) => read(root + file))
    .join("\n");
  expect(sql).not.toMatch(
    /(?:insert into|update|create table|delete from)\s+(?:drizzle|supabase_migrations)\./i,
  );
  expect(sql.match(/INSERT INTO verifai_init\.baseline_v411/g)).toHaveLength(43);
  expect(sql).not.toMatch(/(?:NEW|OLD)\.category/i);
});
it("checks each security overlay and ensures it precedes commit", () => {
  for (const file of Object.keys(manifest.controls)) {
    const control = root + "controls/" + file;
    expect(hash(control)).toBe(manifest.controls[file]);
    expect(read(root + file).split("COMMIT;")[0]).toContain(read(control));
  }
});

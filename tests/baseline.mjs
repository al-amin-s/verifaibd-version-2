// Disposable Unix socket only. Never accept a target, connection URL or production credentials.
import { execFileSync } from "node:child_process";
import { mkdtempSync, readFileSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import assert from "node:assert/strict";
import pg from "../mcp/node_modules/pg/lib/index.js";
const dir = mkdtempSync(join(tmpdir(), "v411-")),
  data = join(dir, "unit");
const bin = process.env.TEST_PG_BIN;
const run = (name, ...args) =>
  execFileSync(join(bin, name), args, {
    env: { PATH: "/usr/bin:/bin", LC_ALL: "C" },
    stdio: "pipe",
  });
const read = (name) => readFileSync("docs/database-initialization/" + name + ".sql", "utf8");
const clients = [];
async function connect() {
  const db = new pg.Client({
    host: dir,
    port: 5432,
    user: "postgres",
    database: "postgres",
    ssl: false,
  });
  await db.connect();
  clients.push(db);
  return db;
}
let running = false,
  stage = "fixture";
try {
  run("initdb", "-D", data, "-U", "postgres", "-A", "trust", "-E", "UTF8", "--no-locale");
  run(
    "pg_ctl",
    "-D",
    data,
    "-l",
    join(dir, "log"),
    "-o",
    "-c listen_addresses='' -k " + dir + " -p 5432",
    "-w",
    "start",
  );
  running = true;
  const db = await connect(),
    q = (sql, args) => db.query(sql, args);
  const first = async (sql) => (await q(sql)).rows[0];
  console.log(await first("show server_version"));
  await q(`create role anon; create role authenticated; create role service_role bypassrls; create role verifai_audit;
 create schema auth; create schema extensions; create schema storage;
 create table auth.users(id uuid primary key,email text,raw_user_meta_data jsonb,email_confirmed_at timestamptz,deleted_at timestamptz,is_anonymous boolean);
 create function auth.uid() returns uuid language sql stable as $$select nullif(current_setting('test.uid',true),'')::uuid$$;
 create table storage.objects(id uuid primary key default gen_random_uuid(),bucket_id text,name text,owner_id text);
 create table storage.buckets(id text primary key,name text,public boolean,file_size_limit bigint,allowed_mime_types text[]);
 alter table storage.objects enable row level security;
 create function storage.foldername(text) returns text[] language sql immutable as $$select string_to_array($1,'/')$$;
 grant usage on schema storage,auth to anon,authenticated,service_role;
 grant select,insert,update,delete on storage.objects to anon,authenticated;
 alter default privileges in schema public grant all on tables to anon,authenticated,service_role;
 alter default privileges in schema public grant execute on functions to anon,authenticated,service_role;`);
  for (stage of [
    "00-preflight",
    "01-extensions",
    "02-foundation",
    "03-drizzle",
    "04-verification",
    "05-agent",
    "06-mcp",
    "07-security",
    "08-storage",
    "09-validation",
  ]) {
    await q(read(stage));
    console.log("PASS", stage);
  }
  // tests
  const A = "11111111-1111-4111-8111-111111111111",
    B = "22222222-2222-4222-8222-222222222222";
  const deny = async (sql, code = "42501") => assert.rejects(q(sql), (e) => e.code === code);
  const check = async (sql) =>
    assert.equal((await first("select " + sql + " as ok")).ok, true, sql);
  stage = "history";
  await deny(read("08-storage"), "P0001");
  await q("rollback");
  await q("begin;update storage.buckets set public=true where id='uploads'");
  await deny(read("09-validation").replace("BEGIN READ ONLY;", ""), "P0001");
  await q("rollback");
  console.log("PASS storage replay and visibility drift rejection");
  await deny(read("02-foundation"), "P0001");
  await q("rollback");
  await q("update verifai_init.baseline_v411 set source='bad' where position=1");
  await deny(read("09-validation"), "P0001");
  await q("rollback");
  await q("update verifai_init.baseline_v411 set source=$1 where position=1", [
    JSON.parse(readFileSync("docs/database-initialization/migration-manifest.json")).entries[0]
      .file,
  ]);
  await check(
    "to_regclass('drizzle.__drizzle_migrations') is null and to_regclass('supabase_migrations.schema_migrations') is null",
  );
  console.log("PASS replay and equal-count history drift rejected");
  stage = "admin";
  await q(
    `insert into auth.users(id,email,raw_user_meta_data) values ('${A}','synthetic','{"role":"admin"}'),('${B}','other','{}')`,
  );
  await check("not exists(select from public.profiles where role='admin' or is_admin)");
  const boot = read("admin-bootstrap"),
    requested = boot
      .replace("uuid := NULL", "uuid := '" + A + "'")
      .replace("text := NULL", "text := 'TEST-0001'");
  for (const script of [boot, requested]) {
    await deny(script, "P0001");
    await q("rollback");
  }
  await q(
    `update auth.users set email_confirmed_at=now() where id='${A}';set role authenticated;set test.uid='${A}'`,
  );
  await deny(requested, "P0001");
  await q("rollback");
  await deny("update public.profiles set is_admin=true");
  await deny("update public.profiles set role='admin'");
  await q("set role service_role");
  await deny("update public.profiles set is_admin=true");
  await q("reset role");
  await deny("update public.profiles set is_admin=true", "P0001");
  await q(`insert into public.admin_assignment_audit(subject,reason) values ('${B}','TEST-LOCK')`);
  await deny(requested, "P0001");
  await q("rollback");
  await check("not exists(select from public.profiles where role='admin' or is_admin)");
  console.log(
    "PASS untrusted signup, promotion, unconfirmed, missing ticket/operator and repeat denied",
  );
  stage = "posts";
  await q("set role anon");
  await deny(
    "insert into public.community_posts(username_anon,body,support_count) values ('test','ok',9)",
  );
  await q("insert into public.community_posts(username_anon,body) values ('anonymous','hello')");
  await check("not exists(select from public.community_posts)");
  await q("set role authenticated");
  await deny(
    `insert into public.community_posts(username_anon,body,user_id) values ('spoof','ok','${B}')`,
  );
  const post = (
    await first(
      "insert into public.community_posts(username_anon,body,user_id) values ('test','ok',auth.uid()) returning id",
    )
  ).id;
  await q(`select public.increment_community_support('${post}')`);
  await check("(select support_count=1 from public.community_posts)");
  await deny("update public.community_posts set body='tamper'");
  await deny("delete from public.community_posts");
  await q("reset role");
  await deny("update public.community_posts set body='tamper',support_count=2", "P0001");
  await deny("update public.community_posts set support_count=4", "P0001");
  assert.equal((await q("delete from public.community_posts")).rowCount, 2);
  console.log("PASS post INSERT, increment UPDATE, trigger rejection, RLS, DELETE");
  stage = "storage";
  await check(
    "(select count(*)=3 from storage.buckets where public=(id<>'uploads') and file_size_limit=case id when 'uploads' then 10485760 when 'presentations' then 20971520 else 5242880 end and not exists(select from unnest(allowed_mime_types) t where t like 'video/%'))",
  );
  await q("set role authenticated");
  const put = (bucket, user, folder) =>
    `insert into storage.objects(bucket_id,owner_id,name) values ('${bucket}','${user}','${folder}/test')`;
  await q(put("uploads", A, A));
  await check("(select count(*)=1 from storage.objects)");
  await deny(put("uploads", B, A));
  await deny(put("uploads", A, B));
  await deny(`update storage.objects set name='${B}/other'`);
  for (const bucket of ["presentations", "team-avatars"]) await deny(put(bucket, A, A));
  await q(`set test.uid='${B}'`);
  await check("not exists(select from storage.objects)");
  assert.equal((await q("delete from storage.objects")).rowCount, 0);
  await q("set role anon");
  await check("not exists(select from storage.objects)");
  console.log("PASS storage metadata, owner/folder isolation, public bucket writes denied");
  stage = "MCP";
  for (const role of ["anon", "authenticated", "service_role"]) {
    await q("set role " + role);
    for (const table of ["servers", "tools", "executions", "audit"])
      await deny("select * from public.mcp_" + table);
    await deny("update public.mcp_servers set approval='approved'");
    await deny("select public.mcp_cleanup()");
    await deny("update public.credit_ledger set delta=1");
    if (role !== "service_role")
      await deny(`select public.grant_credits('${A}',1,'grant','','invalid')`);
  }
  await q("set role verifai_gateway");
  await deny("select public.grant_credits(null,1,'grant','','test')");
  await deny("insert into public.mcp_servers(approval) values ('approved')");

  await q(
    "insert into public.mcp_servers(target,name,description,endpoint,identity,auth) values ('fixture','fake','','https://example.invalid','test','none')",
  );
  await q("select public.mcp_cleanup()");
  await q(
    "insert into public.mcp_tools(server_id,name,alias,definition,schema_hash) select id,'tool','test','{}','test' from public.mcp_servers",
  );
  await check("(select not enabled from public.mcp_tools)");
  await deny("update public.mcp_tools set alias='tamper'");
  await deny("insert into public.mcp_executions(state) values ('running')");
  await deny("update public.mcp_audit set state='failed'");

  await deny("update public.mcp_servers set endpoint='https://other.invalid'");
  await deny("update public.mcp_executions set user_id=null");
  await deny("delete from public.mcp_audit");
  await deny("select * from public.credit_ledger");
  console.log(
    "PASS MCP gateway allowed actions and browser, service, identity, audit restrictions",
  );
  stage = "credits";
  await q("set role service_role");
  const grant = `select public.grant_credits('${A}',10,'grant','','seed')`;
  await q(grant);
  await q(grant);
  await deny(grant.replace(A, B), "P0001");
  const reserve = (key, cost = 7) => `select public.reserve_verification('${A}',${cost},'${key}')`;
  const refund = (k) => `select public.refund_verification('${k}')`;
  const balance = (n) => check(`public.credit_balance('${A}')=${n}`);
  await balance(10);
  await deny(reserve("bad", -1), "P0001");
  await q("begin");
  await q(reserve("fault"));
  await deny("select 1/0", "22012");
  await q("rollback");
  await balance(10);
  const peer = await connect();
  await peer.query("set role service_role");
  const race = async (left, right) => {
    await q("begin");
    await q(left);
    const pending = peer.query(right).then(
      () => null,
      (e) => e.message,
    );
    let blocked = false;
    for (let i = 0; i < 100; i++) {
      if (
        (
          await first(
            "select pg_backend_pid()=any(pg_blocking_pids(" + peer.processID + ")) as waiting",
          )
        ).waiting
      ) {
        blocked = true;
        break;
      }
      await new Promise((resolve) => setTimeout(resolve, 2));
    }
    await q("commit");
    const result = await pending;
    return { result, blocked };
  };
  assert.deepEqual(await race(reserve("one"), reserve("one")), {
    result: "DUPLICATE_JOB",
    blocked: true,
  });
  assert.deepEqual(await race(refund("one"), refund("one")), { result: null, blocked: true });
  await balance(10);
  assert.deepEqual(await race(reserve("two"), reserve("three")), {
    result: "INSUFFICIENT_CREDITS",
    blocked: true,
  });
  await balance(3);
  const receipt = `insert into public.verification_receipts(media_sha256,verdict,score,model_version,signature,key_id,signed_payload,user_id,reservation_key) values ('synthetic','test',0,'mock','mock','mock','mock','${A}','two')`;
  await deny(receipt.replace(A, B), "P0001");
  await q("begin");
  await q(receipt);
  await q("rollback");
  await check("(select state='reserved' from public.verification_jobs where job_key='two')");
  assert.deepEqual(await race(receipt, refund("two")), { result: "NOT_REFUNDABLE", blocked: true });
  await deny(refund("two"), "P0001");
  await deny("select public.refund_credits('two')");
  await balance(3);
  await check("(select sum(delta)=3 from public.credit_ledger)");
  await check("(select count(*)=1 from public.credit_ledger where reason='refund')");
  await check(
    "not exists(select from public.credit_allocations where remaining_amount<0 or remaining_amount>original_amount)",
  );
  console.log(
    "PASS synthetic grant replay, key mismatch, rollback, competing reservations, refund races, receipt atomicity and ledger conservation",
  );
  await q("reset role");
  stage = "inherited rights";
  await q("grant verifai_gateway to authenticated");
  await deny(read("07-security"), "P0001");
  await q("rollback");
  await q("revoke verifai_gateway from authenticated");
  console.log("PASS inherited gateway membership fails closed");
  stage = "teams";
  await q("set role service_role");
  const team = (
    await first(
      `insert into public.org_teams(name,owner_id) values ('fixture','${A}') returning id`,
    )
  ).id;
  await q(
    `insert into public.org_members(team_id,user_id,email,role) values ('${team}','${A}','test','owner'),('${team}','${B}','other','member')`,
  );
  const fund = `select public.org_fund('${team}','${A}',2,'fund')`;
  await q(fund);
  await q(fund);
  await balance(1);
  const transfer = `select public.org_grant('${team}','${A}','${B}',2,'test','transfer')`;
  await deny(transfer.replace(A, B), "P0001");
  await q(transfer);
  await q(transfer);
  await check(`public.org_balance('${team}')=0 and public.credit_balance('${B}')=2`);
  await deny(transfer.replace("transfer", "another"), "P0001");
  const purchase = `select public.grant_credits_src('${A}',5,'purchase','test','mock-payment','purchased',null)`;
  const teamPurchase = `select public.org_purchase('${team}','${A}',5,'mock-payment')`;
  assert.deepEqual(await race(purchase, teamPurchase), { result: "KEY_MISMATCH", blocked: true });
  await q(purchase);
  await balance(6);
  await q("reset role");
  console.log(
    "PASS team ACLs, empty pool, allocation transfer replay and cross-ledger duplicate race",
  );
  const matrix = (
    await q(
      `select p.oid::regprocedure::text as signature,pg_get_userbyid(proowner) as owner,proconfig[1] as path, array(select r from unnest(array['anon','authenticated','service_role','verifai_gateway','verifai_audit']) r where has_function_privilege(r,p.oid,'EXECUTE')) roles from pg_proc p where pronamespace='public'::regnamespace and prosecdef order by 1`,
    )
  ).rows;
  assert.equal(matrix.length, 32);
  for (const row of matrix) console.log("ACL", JSON.stringify(row));
  stage = "forward security";
  await (await import("./security413.mjs")).default({ q, first, check, deny, A, B, team });
} catch (e) {
  console.error(
    "FAIL",
    stage,
    e.code,
    e.message?.slice(0, 140),
    e.position,
    e.where?.slice(0, 120),
  );
  process.exitCode = 1;
} finally {
  await Promise.all(clients.map((c) => c.end()));
  if (running) run("pg_ctl", "-D", data, "-m", "fast", "-w", "stop");
  rmSync(dir, { recursive: true, force: true });
}

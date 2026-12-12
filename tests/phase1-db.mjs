// Run in a disposable PGlite installation. No environment credentials or network.
import { PGlite } from "@electric-sql/pglite";
import { readFileSync, readdirSync } from "node:fs";
import assert from "node:assert/strict";

const db = new PGlite();
const a = "10000000-0000-4000-8000-000000000001";
const b = "10000000-0000-4000-8000-000000000002";
const sql = (q) => db.exec(q);
const value = async (q) => (await db.query("select " + q + " as result")).rows[0].result;
const migration = (folder, prefix) => {
  const path = folder + "/migrations/";
  const file = readdirSync(path).find((f) => f.startsWith(prefix) && f.endsWith(".sql"));
  return sql(readFileSync(path + file, "utf8"));
};
try {
  await sql(`create role anon; create role authenticated; create role service_role bypassrls;
    create schema auth; create table auth.users(id uuid primary key);
    insert into auth.users values ('${a}'),('${b}');
    grant usage on schema auth to authenticated;
    create function auth.uid() returns uuid language sql as $$select current_setting('test.uid')::uuid$$;
    create function public.is_admin(uuid) returns boolean language sql as $$select false$$;`);
  for (const prefix of ["0000", "0001", "0005", "0008"]) await migration("drizzle", prefix);
  const balance = () => value(`credit_balance('${a}')`);
  await sql(`select grant_credits('${a}',10,'grant','fixture','fixture')`);
  assert.equal(await balance(), 10);
  await migration("supabase", "20261212000100");
  await migration("supabase", "20261212000200");
  assert.equal(await balance(), 10);
  const reserve = (k) => sql(`select reserve_verification('${a}',2,'${k}')`);
  const insert = (k, user = a) =>
    sql(`insert into verification_receipts(id,user_id,reservation_key,media_sha256,verdict,score,model_version,signature,key_id,signed_payload)
    values(gen_random_uuid(),'${user}','${k}','hash','UNCERTAIN',0.5,'m','s','k','p')`);
  await reserve("one");
  await assert.rejects(reserve("one"), /DUPLICATE_JOB/);
  assert.equal(await balance(), 8);
  await assert.rejects(insert("one", b), /INVALID_RESERVATION/);
  await insert("one");
  await sql(
    "select confirm_verification('one', receipt_id::text) from verification_jobs where job_key='one'",
  );
  assert.equal(
    await value("(select reason from credit_ledger where idempotency_key='one')"),
    "usage",
  );
  await assert.rejects(sql("select refund_verification('one')"), /NOT_REFUNDABLE/);
  const retry = "auto:" + "a".repeat(64) + ":";
  await reserve(retry + "1");
  await assert.rejects(reserve(retry + "2"), /DUPLICATE_JOB/);
  await sql("select refund_verification('" + retry + "1')");
  await reserve("two");
  await sql("select refund_verification('two'); select refund_verification('two')");
  assert.equal(await balance(), 8);
  await reserve("lost");
  assert.equal(await value("reconcile_verifications()"), 0);
  await sql(
    "update verification_jobs set started_at=now()-interval '2 hours' where job_key='lost'",
  );
  assert.equal(await value("reconcile_verifications()"), 1);
  await assert.rejects(insert("lost"), /INVALID_RESERVATION/);
  assert.equal(await balance(), 8);
  const claim = (run, tool = "receipt_summary") =>
    value(`claim_agent_run('${a}','${a}',${run},'${tool}')`);
  assert.equal(await claim("gen_random_uuid()", "admin_health_count"), "FORBIDDEN");
  assert.equal(await claim("'" + a + "'"), "CLAIMED");
  assert.equal(await claim("'" + a + "'"), "DUPLICATE");
  await sql(`select finish_agent_run('${a}','${a}','succeeded')`);
  for (let i = 0; i < 9; i++) assert.equal(await claim("gen_random_uuid()"), "CLAIMED");
  assert.equal(await claim("gen_random_uuid()"), "BUDGET");
  await sql(
    "update agent_runs set started_at=now()-interval '10 minutes';select expire_agent_runs()",
  );
  assert.equal(await value("(select count(*)::int from agent_runs where status='timeout')"), 9);
  await sql(`set role authenticated;set test.uid='${b}'`);
  for (const table of ["agent_runs", "agent_conversations", "agent_tool_calls"]) {
    assert.equal(await value("(select count(*)::int from " + table + ")"), 0);
  }
  await assert.rejects(claim("gen_random_uuid()"), /permission denied/);
  await assert.rejects(reserve("direct"), /permission denied/);
  await assert.rejects(sql("delete from agent_runs"), /permission denied/);
  await sql(`set test.uid='${a}'`);
  assert.equal(await value("(select count(*)::int from agent_runs)"), 10);
  await sql("reset role");
  await migration("supabase", "20261212000300");
  const conversation = crypto.randomUUID(),
    run = crypto.randomUUID();
  const chat = async (user, action, runId = null, content = null) => {
    const { rows } = await db.query("select agent_chat($1,$2,$3,$4,'bn',$5) as payload", [
      user,
      action,
      conversation,
      runId,
      content,
    ]);
    return rows[0].payload;
  };
  await chat(a, "create");
  assert.equal((await chat(b, "get")).code, "NOT_FOUND");
  assert.equal((await chat(b, "delete")).code, "NOT_FOUND");
  assert.equal((await chat(b, "begin", run, "hello")).code, "NOT_FOUND");
  await chat(a, "begin", run, "এটা কি?");
  assert.equal((await chat(a, "begin", run, "again")).code, "DUPLICATE");
  assert.equal((await chat(a, "begin", crypto.randomUUID(), "again")).code, "BUSY");
  await chat(a, "cancelled", run);
  assert.equal((await chat(a, "succeeded", run, "late")).code, "NOT_RUNNING");
  const r2 = crypto.randomUUID();
  await chat(a, "begin", r2, "why?");
  const completed = await value(
    "agent_chat('" +
      a +
      "','succeeded','" +
      conversation +
      "','" +
      r2 +
      "','bn','because','receipt_summary','" +
      b +
      "')",
  );
  const toolRun = completed.toolRunId;
  assert.ok(toolRun);
  await sql(
    "select claim_agent_run('" +
      a +
      "','" +
      conversation +
      "','" +
      toolRun +
      "','receipt_summary'); select finish_agent_run('" +
      a +
      "','" +
      toolRun +
      "','succeeded')",
  );
  assert.equal((await chat(a, "get")).messages.at(-1).toolStatus, "succeeded");
  const detail = await chat(a, "get");
  assert.deepEqual(
    detail.messages.map((m) => m.content),
    ["এটা কি?", "why?", "because"],
  );
  assert.equal(detail.messages[0].status, "cancelled");
  assert.equal(detail.language, "bn");
  assert.equal((await chat(a, "list")).conversations[0].title, "এটা কি?");
  await assert.rejects(
    chat(a, "begin", crypto.randomUUID(), "data:image/png;base64,blah"),
    /check constraint/,
  );
  await sql("set role authenticated;set test.uid='" + b + "'");
  assert.equal(await value("(select count(*)::int from agent_messages)"), 0);
  await assert.rejects(chat(a, "get"), /permission denied/);
  await sql("set test.uid='" + a + "'");
  assert.equal(await value("(select count(*)::int from agent_messages)"), 3);
  await sql("reset role");
  await migration("supabase", "20261212000400");
  const propose = async (tool = "analyze_media") => {
    const id = crypto.randomUUID();
    await chat(a, "begin", id, "test");
    return (
      await value(
        `agent_chat('${a}','succeeded','${conversation}','${id}','bn','review','${tool}::5:bn')`,
      )
    ).toolRunId;
  };
  const action = async (id, verb, input = {}, owner = a) =>
    (
      await db.query("select agent_verify($1,$2,$3,$4,$5) as result", [
        owner,
        conversation,
        id,
        verb,
        JSON.stringify(input),
      ])
    ).rows[0].result;
  const request = async (char, cost = 2) => {
    const id = await propose();
    const info = { hash: char.repeat(64), mime: "video/mp4", seconds: 3, bytes: 802, cost };
    const q = await action(id, "quote", info);
    return { id, approval: { ...info, quote: q.quote_id, language: "bn", consent: true } };
  };
  const { id, approval } = await request("a");
  for (const change of [
    { cost: 1 },
    { hash: "c".repeat(64) },
    { consent: false },
    { quote: crypto.randomUUID() },
  ])
    await assert.rejects(action(id, "approve", { ...approval, ...change }), /REQUOTE/);
  await assert.rejects(action(id, "approve", approval, b), /NOT_FOUND/);
  assert.equal(await balance(), 8);
  const start = await action(id, "approve", approval);
  assert.equal(start.claimed, true);
  assert.equal((await action(id, "approve", approval)).claimed, false);
  assert.equal((await action(id, "cancel")).state, "processing");
  await assert.rejects(chat(a, "delete"), /ACTIVE_JOB/);
  assert.equal(await balance(), 6);
  const rid = crypto.randomUUID();
  const commit = (hash) =>
    sql(`insert into verification_receipts(id,user_id,reservation_key,consent_id,media_sha256,verdict,score,model_version,signature,key_id,signed_payload)
     values('${rid}','${a}','${start.reservation}','${start.approval_id}','${hash}','UNCERTAIN',0.55,'m','s','k','p')`);
  await assert.rejects(commit("incorrect"), /INVALID_APPROVAL/);
  await commit(approval.hash);
  assert.equal((await action(id, "fail")).state, "completed");
  assert.equal((await action(id, "recover")).receipt, rid);
  assert.equal(await balance(), 6);
  const follow = await propose("export_report");
  assert.equal(await value(`agent_report_ref('${a}','${conversation}','${follow}',null)`), rid);
  await assert.rejects(
    value(`agent_report_ref('${b}','${conversation}','${follow}','${rid}')`),
    /NOT_FOUND/,
  );
  const declined = await request("b");
  assert.equal((await action(declined.id, "cancel")).state, "cancelled");
  assert.equal((await action(declined.id, "approve", declined.approval)).claimed, false);
  const costly = await request("c", 100);
  await assert.rejects(action(costly.id, "approve", costly.approval), /INSUFFICIENT/);
  const stale = await request("d");
  const backdate = (id, col) =>
    sql(
      `alter table agent_verifications disable trigger guard_job; update agent_verifications set ${col}=now()-interval '2 hours' where id='${id}';alter table agent_verifications enable trigger guard_job`,
    );
  await backdate(stale.id, "expires");
  await assert.rejects(action(stale.id, "approve", stale.approval), /REQUOTE/);
  const interrupted = await request("e");
  await action(interrupted.id, "approve", interrupted.approval);
  await backdate(interrupted.id, "updated_at");
  await sql("select recover_agent_verifications()");
  assert.equal((await action(interrupted.id, "recover")).state, "refunded");
  const failed = await request("f");
  await action(failed.id, "approve", failed.approval);
  await sql(
    "alter table credit_ledger add constraint simulate_failure check(reason<>'refund') not valid",
  );
  assert.equal((await action(failed.id, "fail", { error: "TIMEOUT" })).state, "refund_pending");
  await sql("alter table credit_ledger drop constraint simulate_failure");
  assert.equal((await action(failed.id, "recover")).state, "refunded");
  assert.equal(await balance(), 6);
  await sql("set role authenticated");
  await assert.rejects(action(id, "recover"), /permission denied/);
  await assert.rejects(sql("select * from agent_verifications"), /permission denied/);
  await sql("reset role");
  console.log(
    "Approval, scope, context, atomic settlement, worker recovery and refund reconciliation passed",
  );
  await migration("supabase", "20261212000500");
  await sql(`create or replace function public.is_admin(uuid) returns boolean language sql as $$select $1='${a}'::uuid$$;
  update agent_runs set started_at=now()-interval '30 minutes'`);
  const { service } = await import(process.cwd() + "/mcp/gateway/service.mjs");
  const pool = {
    query: (q, params = []) => db.query(q, params),
    release() {},
    connect: async () => pool,
  };
  let calls = 0,
    shape = {
      name: "fixture",
      description: "Echo",
      inputSchema: { type: "object", properties: { text: { type: "string" } } },
    };
  const target = {
    endpoint: "https://example.org/mcp",
    identity: "fixture",
    token: "temporary-fixture-secret",
  };
  const app = service(pool, { sample: target }, new Uint8Array(32), async (c, ms, op) =>
    op({
      protocol: "2025-06-18",
      version: "1",
      tools: [shape],
      call: async () => {
        calls++;
        return { structuredContent: { success: true } };
      },
    }),
  );
  const manage = (action, params = {}) => app.manage(a, { action, ...params });
  await sql("set role authenticated");
  for (const table of ["mcp_servers", "mcp_tools", "mcp_executions", "mcp_audit"])
    await assert.rejects(sql("select * from " + table), /permission denied/);
  await sql("reset role;set role verifai_gateway");
  await assert.rejects(app.manage(b, { action: "list" }), /DENIED/);
  const added = await manage("add", { target: "sample", name: "Test", description: "Test" });
  const server = added.servers[0].id;
  assert.ok(!JSON.stringify(added).includes(target.token));
  await assert.rejects(manage("discover", { id: server }), /BACKOFF/);
  await manage("approve", { id: server });
  let discovered = await manage("discover", { id: server });
  assert.equal(discovered.tools[0].enabled, false);
  const policy = async (t, rate = 1) =>
    manage("policy", {
      id: server,
      name: t.name,
      revision: t.revision,
      enabled: true,
      permission: "authenticated",
      effects: true,
      timeout: 5000,
      rate,
    });
  await policy(discovered.tools[0]);
  async function prepare() {
    const run = crypto.randomUUID();
    await sql("reset role");
    await chat(a, "begin", run, "test");
    await sql("set role verifai_gateway");
    const base = { conversation, run };
    const { catalog } = await app.action(a, { ...base, action: "catalog" });
    const { name, revision } = catalog[0];
    await app.action(a, {
      ...base,
      action: "prepare",
      name,
      revision,
      args: { text: "sample argument" },
      locale: "bn",
    });
    await sql("reset role");
    await value(`agent_chat('${a}','succeeded','${conversation}','${run}','bn','review','mcp')`);
    await sql("set role verifai_gateway");
    await assert.rejects(app.action(b, { ...base, action: "review" }), /DENIED/);
    const view = await app.action(a, { ...base, action: "review" });
    assert.equal(view.args.text, "sample argument");
    return { ...base, action: "execute", id: view.id, digest: view.digest };
  }
  const command = await prepare();
  await assert.rejects(app.action(a, { ...command, digest: "b".repeat(64) }), /DENIED/);
  assert.equal(calls, 0);
  assert.equal((await app.action(a, command)).state, "success");
  assert.equal((await app.action(a, command)).state, "success");
  assert.equal(calls, 1);
  assert.equal((await app.action(a, await prepare())).error, "RATE_LIMIT");
  const decline = await prepare();
  assert.equal((await app.action(a, { ...decline, action: "decline" })).state, "declined");
  const expired = await prepare();
  await sql(`update mcp_executions set expires=now()-interval '1 minute' where id='${expired.id}'`);
  assert.equal((await app.action(a, expired)).state, "expired");
  const pending = await prepare();
  await policy((await manage("list")).tools[0], 10);
  assert.equal((await app.action(a, pending)).error, "CHANGED");
  const drift = await prepare();
  shape = { ...shape, description: "Changed" };
  assert.equal((await app.action(a, drift)).error, "CHANGED");
  assert.equal(calls, 1);
  await sql("update mcp_servers set retry_at=null");
  discovered = await manage("discover", { id: server });
  assert.equal(discovered.tools[0].enabled, false);
  assert.ok(!JSON.stringify(discovered.logs).includes("sample argument"));
  await manage("revoke", { id: server });
  await assert.rejects(manage("approve", { id: server }), /DENIED/);
  await sql("reset role");
  console.log(
    "Gateway role, encrypted proposals, approvals, replay, rate, expiry, schema drift and audit passed",
  );
  await chat(a, "delete");
  assert.equal(await value("(select count(*)::int from agent_messages)"), 0);
  console.log(
    "Chat ownership, message order, duplicate, cancellation, privacy, deletion and RLS passed",
  );
  console.log("Passed migration, settlement, recovery, budget, authorization and RLS checks.");
} finally {
  await db.close();
}

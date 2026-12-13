import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { readFileSync } from "node:fs";
export default async function run({ q, first, check, deny, A, B, team }) {
  const role = async (user) => {
    const iat = Math.floor(Date.now() / 1000);
    await q("reset role");
    await q("select set_config('request.jwt.claims',$1,false)", [
      JSON.stringify(
        user
          ? {
              role: "authenticated",
              aud: "authenticated",
              sub: user,
              iat,
              exp: iat + 3600,
              aal: "aal1",
            }
          : { role: "anon" },
      ),
    ]);
    await q(user ? "set role authenticated" : "set role anon");
  };
  await q(
    `create or replace function auth.uid() returns uuid language sql stable as $$select (current_setting('request.jwt.claims',true)::jsonb->>'sub')::uuid$$`,
  );
  const change = (id) => `update public.profiles set display_name='local' where id='${id}'`;
  await role(A);
  assert.equal((await q(change(A))).rowCount, 1);
  assert.equal((await q(change(B))).rowCount, 0);
  await q("reset role");
  await q(`update public.profiles set email=null where id='${B}'`);
  await role(B);
  await deny(change(B));
  await q("reset role");
  const forward = readFileSync(
    new URL("../docs/phase-4.1.3/10-security.sql", import.meta.url),
    "utf8",
  );
  await q(forward);
  await role(B);
  assert.equal((await q(change(B))).rowCount, 1);
  await deny("update public.profiles set role='admin'");
  await deny("update public.profiles set is_admin=true");
  await deny("update public.profiles set email=null");
  assert.equal((await q(change(A))).rowCount, 0);
  console.log(
    "PASS JWT owner update before/after, null email fixed, protected fields and cross-owner denied",
  );
  const post = (user) =>
    `insert into public.community_posts(username_anon,body,user_id) values ('test','hello',${user})`;
  await deny(post("null"));
  await deny(post(`'${A}'`));
  const id = (await first(post("auth.uid()") + " returning id")).id;
  const vote = `select public.increment_community_support('${id}') n`;
  await deny("update public.community_posts set user_id=null");
  await role(null);
  await q(post("null"));
  await deny(vote);
  await deny(post(`'${A}'`));
  await role(A);
  assert.equal((await first(vote)).n, 1);
  assert.equal((await first(vote)).n, 1);
  await role(B);
  assert.equal((await first(vote)).n, 2);
  await q("reset role");
  await deny(
    `update public.community_posts set user_id='${A}',support_count=3 where id='${id}'`,
    "P0001",
  );
  console.log("PASS ownership, vote replay, anonymous and authenticated grants");
  await q("set role service_role");
  for (const [lang, msg] of [
    ["bn", "আমি যাচাই করতে চাই"],
    ["en", "Check this"],
    ["banglish", "eta ki fake"],
  ]) {
    const conv = randomUUID(),
      run = randomUUID();
    const chat = async (action, user = A) =>
      (
        await first(
          `select public.agent_chat('${user}','${action}','${conv}','${run}','${lang}','${msg}') result`,
        )
      ).result;
    assert.equal((await chat("create")).id, conv);
    assert.equal((await chat("begin")).history[0].content, msg);
    assert.equal((await chat("begin")).code, "DUPLICATE");
    assert.equal((await chat("succeeded")).status, "succeeded");
    assert.equal((await chat("get", B)).code, "NOT_FOUND");
    const saved = await chat("get");
    assert.equal(saved.language, lang);
    assert.deepEqual(
      saved.messages.map((m) => [m.role, m.content]),
      [
        ["user", msg],
        ["assistant", msg],
      ],
    );
    await role(B);
    await check(`not exists(select from public.agent_messages where conversation_id='${conv}')`);
    await role(A);
    await check(`(select count(*)=2 from public.agent_messages where conversation_id='${conv}')`);
    await q("reset role;set role service_role");
  }
  console.log("PASS Bangla, English, Banglish history, duplicate runs and cross-owner reads");
  const buy = `select public.org_purchase('${team}','${A}',2,'paddle:sandbox:fixture')`;
  await deny(buy.replace(A, randomUUID()));
  await deny(
    `select public.grant_credits('${B}',1,'adjustment','test','admin:${A}:${randomUUID()}')`,
  );
  await q(`insert into public.subscriptions(user_id,paddle_subscription_id,paddle_customer_id,product_id,price_id,status,updated_at)
 values ('${A}','sub','customer','item','price','canceled','2026-01-03')`);
  await q(
    "update public.subscriptions set status='active',updated_at='2026-01-01' where paddle_subscription_id='sub'",
  );
  await check(
    "(select status='canceled' from public.subscriptions where paddle_subscription_id='sub')",
  );
  const failure =
    "insert into public.abuse_flags(kind,detail) values ('payment_failed','sandbox:synthetic')";
  await q(failure);
  await deny(failure, "23505");
  await q(buy);
  await q(buy);
  await check(`public.org_balance('${team}')=2`);
  await deny(buy.replace(A, B), "P0001");
  console.log("PASS purchase membership and replay");
  await q("reset role");
  const c = randomUUID();
  await q(`insert into public.agent_conversations(user_id,id) values ('${A}','${c}')`);
  const proposal = async (tool) => {
    const run = randomUUID(),
      id = randomUUID();
    await q(
      `insert into public.agent_runs(user_id,id,conversation_id) values ('${A}','${run}','${c}')`,
    );
    await q(
      `insert into public.agent_messages(user_id,conversation_id,run_id,role,content,tool,tool_run_id) values ('${A}','${c}','${run}','assistant','test','${tool}','${id}')`,
    );
    return { run, id };
  };
  for (const success of [false, true]) {
    const { id } = await proposal("analyze_media::1:en");
    const meta = {
      hash: (success ? "a" : "b").repeat(64),
      mime: "video/mp4",
      bytes: 20,
      seconds: 1,
      cost: 1,
    };
    const rpc = (action, data = meta) =>
      `select public.agent_verify('${A}','${c}','${id}','${action}','${JSON.stringify(data)}') j`;
    await role(B);
    await check(`not exists(select from public.agent_conversations where id='${c}')`);
    await deny(rpc("quote"));
    await q("reset role;set role service_role");
    await check(
      `public.claim_agent_run('${A}','${c}',gen_random_uuid(),'admin_health_count')='FORBIDDEN'`,
    );
    await deny(rpc("quote").replace(A, B), "P0001");
    const quote = (await first(rpc("quote"))).j.quote_id;
    const input = { ...meta, quote, consent: true, language: "en" };
    await deny(rpc("approve", { ...input, consent: false }), "P0001");
    const j = (await first(rpc("approve", input))).j;
    assert.equal(j.claimed, true);
    assert.equal((await first(rpc("approve", input))).j.claimed, false);
    const receipt = `insert into public.verification_receipts(media_sha256,verdict,score,model_version,signature,key_id,signed_payload,user_id,reservation_key,consent_id) values ('${meta.hash}','test',0,'mock','mock','mock','mock','${A}','${j.reservation}',null)`;
    await deny(receipt, "P0001");
    if (success) await q(receipt.replace("null)", `'${j.approval_id}')`));
    for (let i = 0; i < 2; i++)
      assert.equal((await first(rpc("fail"))).j.state, success ? "completed" : "refunded");
    await check(`public.credit_balance('${A}')=${success ? 5 : 6}`);
    await q("reset role");
  }
  console.log(
    "PASS conversation isolation, tool denial, approval, receipt binding, retry and refunds",
  );
  const { run } = await proposal("mcp");
  await q("set role verifai_gateway");
  const insert = `insert into public.mcp_executions(user_id,conversation_id,run_id,server_id,tool,revision,digest,sealed,input_bytes,locale) select '${A}','${c}','${run}',server_id,name,revision,'hash','mock',1,'en' from public.mcp_tools`;
  await deny(insert.replace(A, B), "23503");
  await q(insert);
  const start =
    "update public.mcp_executions set state='running',decision='allowed',started_at=now(),approved_at=now(),approval_id=gen_random_uuid(),sealed=null";
  const finish = "update public.mcp_executions set state='success',finished_at=now()";
  await deny(start);
  await deny(finish);
  await q("update public.mcp_servers set approval='approved',status='connected'");
  await q("update public.mcp_tools set enabled=true,permission='authenticated'");
  await q(start);
  await q(finish);
  await deny(finish);
  await deny("delete from public.mcp_audit");
  await check("(select state='success' and approval_id is not null from public.mcp_audit)");
  console.log("PASS MCP owner FK, disabled tool, approval, finality and audit ACL");
}

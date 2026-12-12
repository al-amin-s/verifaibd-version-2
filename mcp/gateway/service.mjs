import { randomBytes, createCipheriv, createDecipheriv } from "node:crypto";
import { z } from "zod";
import {
  alias,
  argumentsFor,
  endpoint,
  ensure,
  hash,
  outputFor,
  remote,
  safe,
  size,
} from "./transport.mjs";
const uuid = z.string().uuid();
const text = z.string().trim().min(1).max(100);
const adminSchema = z.discriminatedUnion("action", [
  z.object({ action: z.literal("list") }).strict(),
  z
    .object({
      action: z.literal("add"),
      target: text,
      name: text,
      description: z.string().max(300),
    })
    .strict(),
  z
    .object({ action: z.literal("edit"), id: uuid, name: text, description: z.string().max(300) })
    .strict(),
  ...["approve", "disable", "revoke", "discover"].map((a) =>
    z.object({ action: z.literal(a), id: uuid }).strict(),
  ),
  z
    .object({
      action: z.literal("policy"),
      id: uuid,
      name: text,
      revision: uuid,
      enabled: z.boolean(),
      effects: z.boolean(),
      permission: z.enum(["public", "authenticated", "owned", "admin"]),
      timeout: z.number().int().min(1000).max(20000),
      rate: z.number().int().min(1).max(30),
    })
    .strict(),
]);
const identity = { conversation: uuid, run: uuid };
const userSchema = z.discriminatedUnion("action", [
  z.object({ action: z.literal("catalog"), ...identity }).strict(),
  z
    .object({
      action: z.literal("prepare"),
      ...identity,
      name: text,
      revision: uuid,
      args: z.record(z.unknown()),
      locale: z.enum(["bn", "en", "banglish"]),
    })
    .strict(),
  z.object({ action: z.literal("review"), ...identity }).strict(),
  ...["execute", "decline"].map((a) =>
    z
      .object({ action: z.literal(a), ...identity, id: uuid, digest: z.string().length(64) })
      .strict(),
  ),
]);
const rows = async (db, q, args = []) => (await db.query(q, args)).rows;
const one = async (...args) => (await rows(...args))[0];
async function transaction(pool, fn) {
  const db = await pool.connect();
  try {
    await db.query("begin");
    const result = await fn(db);
    await db.query("commit");
    return result;
  } catch (e) {
    await db.query("rollback");
    throw e;
  } finally {
    db.release();
  }
}
function seal(key, data, aad) {
  const iv = randomBytes(12),
    cipher = createCipheriv("aes-256-gcm", key, iv);
  cipher.setAAD(Buffer.from(aad));
  return Buffer.concat([
    iv,
    cipher.update(JSON.stringify(data)),
    cipher.final(),
    cipher.getAuthTag(),
  ]).toString("base64");
}
function open(key, text, aad) {
  const data = Buffer.from(text, "base64"),
    cipher = createDecipheriv("aes-256-gcm", key, data.subarray(0, 12));
  cipher.setAAD(Buffer.from(aad));
  cipher.setAuthTag(data.subarray(-16));
  return JSON.parse(
    Buffer.concat([cipher.update(data.subarray(12, -16)), cipher.final()]).toString(),
  );
}
export function permitted(t, admin, config) {
  return !!(
    config &&
    config.endpoint === t.endpoint &&
    config.identity === t.identity &&
    (config.token ? "bearer" : "none") === t.auth &&
    t.approval === "approved" &&
    t.status === "connected" &&
    !["analyze_video", "quote_video"].includes(t.name) &&
    t.enabled &&
    t.present &&
    (t.permission !== "admin" || admin) &&
    (t.permission !== "owned" || config.contextKey?.length >= 32) &&
    !(t.effects && t.permission === "public")
  );
}
const join = " from mcp_tools t join mcp_servers s on t.server_id=s.id ";
const select =
  "select t.*,s.target,s.endpoint,s.identity,s.auth,s.approval,s.status,s.name as server,s.generation " +
  join;
async function actor(db, user, p) {
  const { flags } = await one(db, "select public.mcp_actor($1,$2,$3) flags", [
    user,
    p.conversation ?? null,
    p.run ?? null,
  ]);
  ensure(flags.active, "DENIED");
  return flags;
}
export function service(pool, targets, key, connect = remote) {
  ensure(key.length === 32);
  const config = (t) => (Object.hasOwn(targets, t.target) ? targets[t.target] : undefined);
  async function discover(id) {
    const server = await one(
      pool,
      `update mcp_servers set status='connecting',retry_at=now()+interval '30 seconds',generation=gen_random_uuid()
 where id=$1 and approval='approved' and (retry_at is null or retry_at<=now()) returning *`,
      [id],
    );
    ensure(server, "BACKOFF");
    const c = config(server),
      start = Date.now();
    try {
      ensure(
        c &&
          c.endpoint === server.endpoint &&
          c.identity === server.identity &&
          server.auth === (c.token ? "bearer" : "none"),
        "DENIED",
      );
      const result = await connect(c, 15000, async ({ tools, protocol, version }) => ({
        tools,
        protocol,
        version,
      }));
      ensure(!c.token || !JSON.stringify(result).includes(c.token), "SENSITIVE");
      await transaction(pool, async (db) => {
        ensure(
          await one(
            db,
            `update mcp_servers set status='connected',protocol=$3,version=$4,latency_ms=$5,last_connection=now(),last_health=now(),retry_at=now()+interval '5 seconds',failures=0 where id=$1 and generation=$2 and approval='approved' returning id`,
            [id, server.generation, result.protocol, safe(result.version, 128), Date.now() - start],
          ),
          "DENIED",
        );
        await db.query("update mcp_tools set present=false where server_id=$1", [id]);
        for (const tool of result.tools) {
          await db.query(
            `insert into mcp_tools(server_id,name,alias,definition,schema_hash) values($1,$2,$3,$4,$5)
 on conflict(server_id,name) do update set present=true,definition=excluded.definition,schema_hash=excluded.schema_hash,
 enabled=mcp_tools.enabled and mcp_tools.schema_hash=excluded.schema_hash,
 revision=case when mcp_tools.schema_hash=excluded.schema_hash then mcp_tools.revision else gen_random_uuid() end`,
            [id, tool.name, alias(id, tool.name), JSON.stringify(tool), hash(tool)],
          );
        }
        await db.query(
          "update mcp_tools set enabled=false,revision=gen_random_uuid() where server_id=$1 and not present",
          [id],
        );
      });
    } catch (e) {
      await failure(id, server.generation);
      throw e;
    }
  }
  async function failure(id, generation) {
    await pool.query(
      `update mcp_servers set status='unhealthy',failures=failures+1,last_failure=now(),retry_at=now()+least(300,5*power(2,least(failures,6)))*interval '1 second' where id=$1 and generation=$2 and approval='approved'`,
      [id, generation],
    );
  }
  async function manage(user, input) {
    const p = adminSchema.parse(input);
    ensure((await actor(pool, user, p)).admin, "DENIED");
    safe(p);
    if (p.action === "add") {
      const c = config(p);
      ensure(c, "DENIED");
      endpoint(c.endpoint);
      await pool.query(
        "insert into mcp_servers(target,name,description,endpoint,identity,auth) values($1,$2,$3,$4,$5,$6)",
        [p.target, p.name, p.description, c.endpoint, c.identity, c.token ? "bearer" : "none"],
      );
    } else if (p.action === "edit")
      await pool.query("update mcp_servers set name=$2,description=$3 where id=$1", [
        p.id,
        p.name,
        p.description,
      ]);
    else if (["approve", "disable", "revoke"].includes(p.action)) {
      await transaction(pool, async (db) => {
        const approval = { approve: "approved", disable: "disabled", revoke: "revoked" }[p.action];
        ensure(
          await one(
            db,
            "update mcp_servers set approval=$2,status='disconnected',generation=gen_random_uuid(),retry_at=null where id=$1 and approval<>'revoked' and approval<>$2 returning id",
            [p.id, approval],
          ),
          "DENIED",
        );
        await db.query(
          "update mcp_tools set enabled=false,revision=gen_random_uuid() where server_id=$1",
          [p.id],
        );
      });
    } else if (p.action === "policy") {
      ensure(
        !(p.effects && p.permission === "public") &&
          (!p.enabled || !["analyze_video", "quote_video"].includes(p.name)),
        "DENIED",
      );
      const server = await one(
        pool,
        "select * from mcp_servers where id=$1 and approval='approved'",
        [p.id],
      );
      ensure(
        server && (p.permission !== "owned" || config(server)?.contextKey?.length >= 32),
        "DENIED",
      );
      ensure(
        await one(
          pool,
          `update mcp_tools set enabled=$4,effects=$5,permission=$6,timeout_ms=$7,per_minute=$8,revision=gen_random_uuid() where server_id=$1 and name=$2 and revision=$3 and present returning name`,
          [p.id, p.name, p.revision, p.enabled, p.effects, p.permission, p.timeout, p.rate],
        ),
        "CHANGED",
      );
    } else if (p.action === "discover") await discover(p.id);
    return {
      targets: Object.keys(targets),
      servers: await rows(
        pool,
        `select s.*, (select count(*) from mcp_tools t where t.server_id=s.id and present) tool_count,
 (select count(*) from mcp_audit a where a.server_id=s.id and error_code='TIMEOUT') timeouts,
 (select round(100*avg((state in ('failed','unknown'))::int),1) from mcp_audit a where a.server_id=s.id and started_at is not null) error_pct
 from mcp_servers s order by created_at desc limit 50`,
      ),
      tools: await rows(pool, "select * from mcp_tools where present order by name limit 256"),
      logs: await rows(pool, "select * from mcp_audit order by created_at desc limit 100"),
    };
  }
  async function action(user, input) {
    const p = userSchema.parse(input);
    const flags = await actor(pool, user, p);
    const ids = [user, p.conversation, p.run];
    if (p.action === "catalog") {
      ensure(flags.running, "DENIED");
      const tools = await rows(
        pool,
        select +
          " where t.enabled and t.present and s.approval='approved' order by t.alias limit 128",
      );
      const catalog = [];
      for (const t of tools.filter((t) => permitted(t, flags.admin, config(t))).slice(0, 20)) {
        const item = {
          name: t.alias,
          revision: t.revision,
          description:
            t.server.slice(0, 48) + " · " + t.name + " · " + t.definition.description.slice(0, 320),
          parameters: t.definition.inputSchema,
        };
        if (size(catalog) + size(item) <= 48000) catalog.push(item);
      }
      const recent = await rows(
        pool,
        "select tool,state from mcp_executions where user_id=$1 and conversation_id=$2 order by created_at desc limit 3",
        ids.slice(0, 2),
      );
      return {
        catalog,
        recent,
        offline: tools.some(
          (t) => t.status !== "connected" && (t.permission !== "admin" || flags.admin),
        ),
      };
    }
    if (p.action === "prepare") {
      ensure(flags.running, "DENIED");
      const t = await one(pool, select + " where t.alias=$1 and t.revision=$2", [
        p.name,
        p.revision,
      ]);
      ensure(t && permitted(t, flags.admin, config(t)), "DENIED");
      const args = argumentsFor(t.definition, p.args),
        digest = hash(args);
      await pool.query(
        `insert into mcp_executions(user_id,conversation_id,run_id,server_id,tool,revision,digest,sealed,input_bytes,locale)
 values($1,$2,$3,$4,$5,$6,$7,$8,$9,$10)`,
        [
          ...ids,
          t.server_id,
          t.name,
          t.revision,
          digest,
          seal(key, args, ids.join(":")),
          size(args),
          p.locale,
        ],
      );
      return { prepared: true };
    }
    ensure(flags.linked, "DENIED");
    const claim = await transaction(pool, async (db) => {
      await db.query("select pg_advisory_xact_lock(hashtext($1))", ["mcp:" + user]);
      const e = await one(
        db,
        "select *,expires<=now() stale from mcp_executions where user_id=$1 and conversation_id=$2 and run_id=$3 for update",
        ids,
      );
      ensure(e, "DENIED");
      const t = await one(db, select + " where t.server_id=$1 and t.name=$2 for share", [
        e.server_id,
        e.tool,
      ]);
      const view = {
        id: e.id,
        tool: e.tool,
        server: t.server,
        endpoint: new URL(t.endpoint).hostname,
        effects: t.effects,
        expires: e.expires,
        digest: e.digest,
        state: e.state,
        locale: e.locale,
        error: e.error_code,
      };
      if (e.state !== "pending") return { view };
      const allowed = t.revision === e.revision && permitted(t, flags.admin, config(t));
      let state = e.stale
        ? "expired"
        : p.action === "decline"
          ? "declined"
          : !allowed
            ? "denied"
            : null;
      if (p.action !== "review") ensure(e.id === p.id && p.digest === e.digest, "DENIED");
      if (!state && p.action === "execute") {
        const { n } = await one(
          db,
          `select count(*)::int n from mcp_audit where user_id=$1 and server_id=$2 and tool=$3 and started_at>now()-interval '1 minute'`,
          [user, e.server_id, e.tool],
        );
        if (n >= t.per_minute) state = "denied";
      }
      if (state) {
        const error = state === "denied" ? (allowed ? "RATE_LIMIT" : "CHANGED") : null;
        await db.query(
          "update mcp_executions set state=$2,error_code=$3,sealed=null,decision='denied',finished_at=now() where id=$1",
          [e.id, state, error],
        );
        return { view: { ...view, state, error } };
      }
      const args = argumentsFor(t.definition, open(key, e.sealed, ids.join(":")));
      ensure(hash(args) === e.digest, "DENIED");
      if (p.action === "review") return { view: { ...view, args } };
      await db.query(
        "update mcp_executions set state='running',decision='allowed',started_at=now(),approved_at=now(),approval_id=gen_random_uuid(),sealed=null where id=$1",
        [e.id],
      );
      return { view, t, args };
    });
    const { view, t, args } = claim;
    if (!t) return view;
    const start = Date.now(),
      c = config(t);
    let result,
      error = null,
      attempted = false;
    try {
      result = await connect(
        c,
        t.timeout_ms,
        async ({ tools, call }) => {
          const tool = tools.find((item) => item.name === t.name);
          ensure(tool && hash(tool) === t.schema_hash, "CHANGED");
          const fresh = await one(
            pool,
            select + " where t.alias=$1 and t.revision=$2 and s.generation=$3",
            [t.alias, t.revision, t.generation],
          );
          const now = await actor(pool, user, p);
          ensure(
            fresh &&
              now.linked &&
              permitted(fresh, now.admin, c) &&
              Date.parse(view.expires) > Date.now(),
            "DENIED",
          );
          attempted = true;
          return outputFor(tool, await call(tool, args), c.token);
        },
        t.permission === "owned"
          ? { sub: user, execution: view.id, tool: t.name, digest: view.digest }
          : undefined,
      );
    } catch (e) {
      error = [
        "CHANGED",
        "DENIED",
        "TIMEOUT",
        "SENSITIVE",
        "OUTPUT",
        "TOOL_ERROR",
        "OVERSIZE",
      ].includes(e.message)
        ? e.message
        : "OFFLINE";
    }
    const state = error ? (attempted && t.effects ? "unknown" : "failed") : "success";
    await pool.query(
      "update mcp_executions set state=$2,finished_at=now(),duration_ms=$3,error_code=$4,output_bytes=$5 where id=$1 and state='running'",
      [view.id, state, Date.now() - start, error, result ? size(result) : 0],
    );
    if (error && error !== "DENIED" && error !== "TOOL_ERROR")
      await failure(t.server_id, t.generation);
    else if (!error)
      await pool.query("update mcp_servers set last_connection=now() where id=$1", [t.server_id]);
    return { ...view, state, error, result };
  }
  async function tick() {
    await pool.query("select public.mcp_cleanup()");
    const queued = await rows(
      pool,
      `select id from mcp_servers where approval='approved' and (retry_at is null or retry_at<=now()) and (status<>'connected' or last_health<now()-interval '5 minutes') order by last_health nulls first limit 3`,
    );
    for (const { id } of queued) await discover(id).catch(() => {});
  }
  return { manage, action, tick };
}

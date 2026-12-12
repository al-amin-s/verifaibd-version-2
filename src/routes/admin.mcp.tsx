import { createFileRoute } from "@tanstack/react-router";
import { useEffect, useState } from "react";
import { PageHeader, Section } from "@/components/ui-kit";
import { api } from "@/components/agent/client";
import { supabase } from "@/integrations/supabase/client";
export const Route = createFileRoute("/admin/mcp")({
  ssr: false,
  staticData: { sitemap: false },
  component: Management,
  head: () => ({
    meta: [{ title: "MCP connections | VerifAI" }, { name: "robots", content: "noindex" }],
  }),
});
type Server = {
  id: string;
  name: string;
  description: string;
  endpoint: string;
  auth: string;
  identity: string;
  approval: string;
  status: string;
  protocol: string;
  version: string;
  last_health: string;
  last_failure: string;
  latency_ms: number;
  error_pct: string;
  timeouts: string;
  tool_count: string;
};
type Tool = {
  server_id: string;
  name: string;
  definition: unknown;
  revision: string;
  enabled: boolean;
  permission: string;
  effects: boolean;
  timeout_ms: number;
  per_minute: number;
  schema_hash: string;
};
type Data = {
  servers: Server[];
  targets: string[];
  tools: Tool[];
  logs: {
    execution_id: string;
    tool: string;
    state: string;
    duration_ms: number;
    created_at: string;
    error_code: string;
    decision: string;
  }[];
};
function Management() {
  const [state, set] = useState<Data>(),
    [busy, wait] = useState(false),
    [error, fail] = useState(""),
    [failedOnly, filter] = useState(false);
  async function call(action: string, fields: Record<string, unknown> = {}) {
    wait(true);
    fail("");
    try {
      const { data } = await supabase.auth.getSession();
      if (!data.session) throw Error("DENIED");
      const response = await api(data.session.user.id, "agent/mcp-admin", "POST", {
        action,
        ...fields,
      });
      set(await response.json());
    } catch (e) {
      const reason = e instanceof Error ? e.message : "OFFLINE";
      if (["DENIED", "UNAUTHENTICATED", "DISABLED"].includes(reason)) set(undefined);
      fail("Unable to access or update MCP connections · " + reason);
    } finally {
      wait(false);
    }
  }
  useEffect(() => {
    void call("list");
    const { data } = supabase.auth.onAuthStateChange((event) => {
      if (event === "SIGNED_OUT") set(undefined);
    });
    return () => data.subscription.unsubscribe();
  }, []);
  if (!state) return <p className="mx-auto max-w-xl p-10">{error || "Checking access…"}</p>;
  return (
    <main className="mx-auto max-w-6xl px-5 pb-16">
      <PageHeader
        eyebrow="Administration"
        title="MCP connections"
        intro="Review external services and approve individual tools. Newly discovered tools stay disabled until reviewed."
      />
      <fieldset
        disabled={busy}
        className="space-y-6 [&_input]:rounded-lg [&_input]:border [&_input]:bg-background [&_input]:p-2 [&_select]:rounded-lg [&_select]:border [&_select]:bg-background [&_select]:p-2"
      >
        {error && <p role="alert">{error}</p>}
        <div className="flex flex-wrap items-center gap-3">
          <button className="btn-secondary" onClick={() => call("list")}>
            {busy ? "Checking…" : "Refresh"}
          </button>
          <span>
            {state.servers.length} registered · {state.tools.filter((t) => t.enabled).length}{" "}
            enabled tools
          </span>
        </div>
        <Section title="Register a service">
          <form
            className="flex flex-wrap gap-3"
            onSubmit={(e) => {
              e.preventDefault();
              void call("add", Object.fromEntries(new FormData(e.currentTarget)));
            }}
          >
            <select name="target" required aria-label="Approved deployment target">
              <option value="">Deployment target</option>
              {state.targets.map((t) => (
                <option key={t}>{t}</option>
              ))}
            </select>
            <input required maxLength={100} name="name" placeholder="Display name" />
            <input name="description" maxLength={300} placeholder="Description" />
            <button className="btn-primary">Register for review</button>
          </form>
        </Section>
        {state.servers.map((s) => (
          <section key={s.id} className="space-y-4 rounded-2xl border p-5 [overflow-wrap:anywhere]">
            <h2 className="text-xl font-semibold">
              {s.name} · {s.approval} / {s.status}
            </h2>
            <p>{s.description}</p>
            <code>{s.endpoint}</code>
            <p className="text-sm">
              {s.identity} {s.version} · Streamable HTTP · {s.auth} ·{" "}
              {s.protocol || "No handshake yet"}
            </p>
            <p className="text-sm">
              {s.tool_count} tools · Health check {s.last_health ?? "—"} · {s.latency_ms ?? "—"} ms
              · Last failure {s.last_failure ?? "—"} · Error rate {s.error_pct ?? "—"}% ·{" "}
              {s.timeouts} timeouts
            </p>
            {s.approval !== "revoked" && (
              <>
                <div className="flex flex-wrap gap-2">
                  {(s.approval === "approved"
                    ? ["discover", "disable", "revoke"]
                    : ["approve", "revoke"]
                  ).map((a) => (
                    <button
                      key={a}
                      className="btn-secondary capitalize"
                      onClick={() => {
                        if (a !== "revoke" || confirm("Permanently revoke this service?"))
                          void call(a, { id: s.id });
                      }}
                    >
                      {a === "discover" ? "Test & discover" : a}
                    </button>
                  ))}
                </div>
                <details>
                  <summary>Edit details</summary>
                  <form
                    className="flex flex-wrap gap-2 py-3"
                    onSubmit={(e) => {
                      e.preventDefault();
                      void call("edit", {
                        id: s.id,
                        ...Object.fromEntries(new FormData(e.currentTarget)),
                      });
                    }}
                  >
                    <input name="name" defaultValue={s.name} required />
                    <input name="description" defaultValue={s.description} />
                    <button className="btn-secondary">Save</button>
                  </form>
                </details>
              </>
            )}
            {state.tools
              .filter((t) => t.server_id === s.id)
              .map((t) => (
                <details className="border-t pt-3" key={t.revision}>
                  <summary>
                    {t.name} · {t.enabled ? "Enabled" : "Disabled"} · {t.permission}
                  </summary>
                  <pre className="my-3 max-h-80 overflow-auto whitespace-pre-wrap bg-muted p-3 text-xs">
                    {JSON.stringify(t.definition, null, 2)}
                  </pre>
                  <code className="text-xs">SHA-256 {t.schema_hash}</code>
                  <form
                    className="mt-4 flex flex-wrap items-center gap-3"
                    onSubmit={(e) => {
                      e.preventDefault();
                      const f = new FormData(e.currentTarget);
                      void call("policy", {
                        id: s.id,
                        name: t.name,
                        revision: t.revision,
                        permission: f.get("permission"),
                        enabled: f.has("enabled"),
                        effects: f.has("effects"),
                        rate: Number(f.get("rate")),
                        timeout: Number(f.get("timeout")),
                      });
                    }}
                  >
                    <label>
                      <input type="checkbox" name="enabled" defaultChecked={t.enabled} /> Enabled
                    </label>
                    <label>
                      <input type="checkbox" name="effects" defaultChecked={t.effects} /> External
                      effects
                    </label>
                    <select
                      name="permission"
                      aria-label="Required permission"
                      defaultValue={t.permission}
                    >
                      {["public", "authenticated", "owned", "admin"].map((v) => (
                        <option key={v}>{v}</option>
                      ))}
                    </select>
                    <label>
                      Calls/min{" "}
                      <input
                        className="w-20"
                        required
                        type="number"
                        min="1"
                        max="30"
                        name="rate"
                        defaultValue={t.per_minute}
                      />
                    </label>
                    <label>
                      Timeout (ms){" "}
                      <input
                        required
                        type="number"
                        min="1000"
                        max="20000"
                        name="timeout"
                        defaultValue={t.timeout_ms}
                      />
                    </label>
                    <button className="btn-primary" disabled={s.approval !== "approved"}>
                      Save policy
                    </button>
                  </form>
                </details>
              ))}
          </section>
        ))}
        <Section title="Recent executions">
          <label>
            <input
              type="checkbox"
              checked={failedOnly}
              onChange={(e) => filter(e.target.checked)}
            />{" "}
            Failures and unknown outcomes
          </label>
          {state.logs
            .filter((l) => !failedOnly || ["denied", "failed", "unknown"].includes(l.state))
            .map((l) => (
              <div className="border-b py-3 text-sm" key={l.execution_id}>
                {l.created_at} · {l.tool} · {l.decision} · {l.state} {l.error_code} ·{" "}
                {l.duration_ms ?? "—"} ms
                <br />
                <code>{l.execution_id}</code>
              </div>
            ))}
        </Section>
      </fieldset>
    </main>
  );
}

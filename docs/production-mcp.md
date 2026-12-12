# Phase 4 MCP operations

This branch is for staging review. Both features default to off. No external server is preapproved. Codex connections are unrelated to these runtime connections.

## Runtime boundary

The TanStack Start deployment uses the Cloudflare module preset with nodejs_compat. A request-scoped HTTP client is feasible there, but the Worker cannot own local stdio children, a long-running health loop or the Node socket lookup used here to pin an HTTPS connection to a checked DNS answer. The Worker authenticates the Supabase user, checks admin rights on management requests and sends only a derived actor UUID and a bounded operation over TLS. The managed Node 24 gateway authenticates the Worker and checks account status, roles and conversation/run ownership again in PostgreSQL. It accepts no URLs, arbitrary commands, SQL or shell scripts from users. The authenticated gateway is a trusted service. Its bearer secret can assert actor identities, so restrict ingress to the application and rotate it on suspected exposure.

The Worker routes are POST /api/agent/mcp and POST /api/agent/mcp-admin. Catalog discovery and preparation are internal to chat. The browser can only review, decline or execute a previously prepared action. All remote actions, including reads, require a click. The existing application registry, proof serialization, detector, pricing, reservation and recovery services remain authoritative. The gateway blocks remote quote_video and analyze_video.

## Configuration

1. Complete the [Phase 3 checklist](agent-verification.md) before enabling production. Live Hugging Face inference, Supabase billing transactions, Gemini orchestration, staging migration validation and settlement reconciliation scheduling remain open.
2. Review the existing migrations through 20261212000400. Apply 20261212000500_mcp.sql to an isolated staging database with a migration role that can create the verifai_gateway NOLOGIN role. Provision a separate login with INHERIT and membership in verifai_gateway. Grant only database connection and gateway privileges. Inspect inherited PUBLIC grants. Do not use the database owner or a service-role key. Use a trusted search path containing public. The gateway requires a PostgreSQL connection with verified TLS. Use a dedicated database login for each environment.
3. Use Node 24 with npm ci --prefix mcp followed by npm run gateway --prefix mcp. Run under a managed process supervisor. Provide private HTTPS ingress through a TLS terminator. The process binds to loopback by default. Allow outbound access only to the database, trusted DNS and approved HTTPS services. Block metadata, private ranges and internal destinations at the egress firewall as well. Disable request body, query and authorization header logging at every proxy. Set upstream deadlines above the 28-second Worker gateway deadline and allow additional time for AI summaries.
4. Supply server secrets via the deployment secret manager. Never use VITE_ prefixes or place credentials in endpoints, descriptions, schemas or committed configuration.

| Variable | Runtime | Purpose |
| --- | --- | --- |
| VERIFAI_AGENT_ENABLED | Worker | Existing agent switch |
| VERIFAI_MCP_ENABLED | Worker | Additional switch, requires both flags equal to true |
| MCP_GATEWAY_URL | Worker | HTTPS origin only, without credentials, path or query |
| MCP_GATEWAY_SECRET | Both | Identical high-entropy random bearer secret, at least 32 characters |
| MCP_DATABASE_URL | Gateway | Dedicated PostgreSQL URI without query options |
| MCP_DB_CA | Gateway | Optional trusted PEM CA for database TLS |
| MCP_SEAL_KEY | Gateway | Independent 32 random bytes encoded as base64 for AES-256-GCM |
| MCP_TARGETS_JSON | Gateway | Secret JSON object of approved deployment targets |
| MCP_BIND, PORT | Gateway | Optional listener overrides, default 127.0.0.1 and 8788 |
| LOVABLE_API_KEY, VERIFAI_CHAT_MODEL, VERIFAI_EXPLANATION_MODEL | Worker | Existing model provider and optional model overrides |

The existing Supabase variables remain required. Each target key matches a lowercase letter followed by up to 39 lowercase letters, digits, underscores or hyphens. An empty JSON object is a valid initial allowlist. Each value requires endpoint (canonical HTTPS URL, default port, no URL secrets) and identity (expected MCP serverInfo.name). Optional token supplies a service bearer credential. Optional contextKey is an independent shared HMAC key of at least 32 characters. Omit token for a public service. There is no OAuth grant or refresh flow. Do not configure OAuth-only services. Restart the gateway after changing secrets. Drain outstanding proposals before seal key rotation.

## Approving a server

Sign in as an administrator and open /admin/mcp. Register a deployment target, review its identity and address, approve, then test and discover. Endpoint changes require a fresh deployment target and review. Revocation is terminal. Disable is reversible but clears enabled tools. Review the exact schemas and external impact before enabling each tool. The server cannot grant its own permissions. Recheck permissions after a schema change. New, removed or changed definitions remain disabled until reviewed. All tools default to admin, disabled and potentially side-effecting.

- Public is for non-personal read-only information within authenticated chat. Anonymous chat remains disabled.
- Authenticated is for services safe to share across signed-in users. Never grant this to a service exposing private account data.
- Owned requires an upstream enforcing signed subject scoping on every call. The X-VerifAI-Context header contains base64url JSON followed by a dot and base64url HMAC-SHA256 over the encoded body. Verify the signature with contextKey and check aud against the exact endpoint, exp in epoch milliseconds, sub against resource ownership, execution UUID, tool and digest of JSON.stringify(arguments) using SHA-256 hex. Preserve argument ordering. Deduplicate execution UUIDs upstream. An endpoint that ignores these checks must stay disabled.
- Admin requires a current database administrator decision. Mark mutations and paid actions as external effects. Review remote billing separately. No external service can settle native verification credits through this gateway.

## Discovery, execution and recovery

The gateway uses @modelcontextprotocol/sdk 1.32.2 and Streamable HTTP only. Each bounded operation resolves DNS, rejects non-public answers, pins one validated address, retains TLS hostname verification and rejects redirects. A single SDK session serves initialization, discovery and any authorized call. Credentials and sessions are never shared between users. Session termination is best effort. Configure remote session TTLs. A disconnect starts no automatic tool retry.

Discovery supports four pages and 64 tools per server. It reads names, descriptions and object schemas. Unsupported schema constructs, including external references, arbitrary patterns and composition, fail closed. The model sees up to 20 eligible tools within 48 KB with hashed server/tool aliases. The administrator sees original names and schemas. Keep the initial registry small. The management snapshot is capped at 50 servers, 256 tools, 100 recent audit entries and 4 MiB.

The model proposes one step per turn. Before a click, encrypted arguments are bound to the user, conversation and run. Pending reviews expire after five minutes. The database binds execution, server, tool, policy revision, digest, approval UUID and timestamp. A transaction serializes claims per user, checks rate limits and erases sealed arguments on claim. The gateway initializes a new session and checks the current schema, permissions, identity, expiry and revision again before dispatch. A policy change invalidates pending reviews. An interrupted or ambiguous mutation becomes unknown. Never replay it automatically. Check the external provider's records first. Revocation cannot retract an already dispatched request.

Remote data is bounded and rendered as text. Only validated data enters an isolated summary request without tools. Recent tool names and states are available to follow-up turns. Remote payloads and summaries are ephemeral, so reloading restores status only. Do not send credentials, private files or confidential results through these integrations. Filters are not a comprehensive data-loss-prevention system. Review the model provider's retention policy.

The background loop runs every 30 seconds, checks up to three due servers, refreshes health after five minutes and backs off failures up to five minutes. It expires pending proposals and flags running jobs older than two minutes as unknown. Monitor unhealthy, failed and unknown states. Audit entries contain identifiers, decisions, timestamps, durations, byte counts and controlled failure categories. They survive conversation deletion. Establish a retention and deletion schedule in staging. To stop new traffic disable VERIFAI_MCP_ENABLED, keep cleanup running and reconcile outstanding actions before stopping the gateway.

## Validation

Run npm test, npm test --prefix mcp, npm run typecheck and npm run build. Follow the disposable database procedure in [agent-foundation.md](agent-foundation.md) after installing mcp dependencies. The database test now imports the gateway service from the checkout. Automated tests use local fixtures only. Test actual DNS, TLS, credentials, tenant isolation, policy changes, timeouts and tool schemas on each approved staging endpoint before release.

For local stdio discovery set VERIFAI_ORIGIN to the HTTPS issuer and run npm run inspect --prefix mcp. The fixed CLI launches only the repository's server.mjs, lists schemas and exits. verify_receipt requires signed_payload and signature. With VERIFAI_API_KEY and VERIFAI_VIDEO configured, quote_video accepts an empty object and analyze_video requires hash and credits. VERIFAI_MAX_CREDITS controls the operator budget. Stdio file selection and quotes stay process-local. No stdio command is available over HTTP.

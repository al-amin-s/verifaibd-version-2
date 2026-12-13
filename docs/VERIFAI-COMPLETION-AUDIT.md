# VerifAI completion audit · Part 1

13 December 2026 · Local source and prior test evidence · **Release HOLD**

The working copy contains application, agent and gateway implementations. The database package still needs security review. A working hosted application, migration history and deployment configuration remain unverified. No SQL, external requests, commits, pushes or deployments were needed for this audit.

## Repository snapshot before this report

- PASS — al-amin-s/verifaibd-version-2, branch chore/connect-new-supabase-project at 0d3420dceeed98660f303be1e149f3e18e1063f0. Ahead/behind 0/0 against the cached version2 tracking ref. Remote freshness is unknown. Main untouched.
- Recent commits, newest first — 0d3420d targets Supabase, 2cd120a adds MCP, e0652c7 binds media approval and settlement, be68cdf adds multilingual streaming and 5d386f2 adds the agent foundation.
- Staged — removal from Git of .env, .env.development and .env.production. All three still exist locally. These deletions alone would make an incomplete commit.
- Nine unstaged files (+87/−336) — .gitignore, AGENTS.md, src/agent/mcp.server.ts and mcp.test.ts, src/integrations/supabase/client.server.ts, supabase/config.toml, both analyze-video and forensic-explain Edge Function entry points, and vite.config.ts. Changes cover secret exclusions, manual admin guidance, redirect rejection, privileged keys, migration controls, retired functions and browser environment checks.
- 68 untracked files — 55 under docs/database-initialization, the Phase 4.1.3 diff, Supabase inventory, .env.example, mcp/audit-database.mjs, three Python scripts, three library tests, checkBrowserEnv.ts and two fixture scripts. Review the entire intended index before any future commit. Inspect the historical diff for identifiers before publishing.

## Database and identity

**PASS locally.** supabase/config.toml and the local .env URL point at sikrksokimfhnocfamqe. No native migration changes relative to HEAD. scripts/check-baseline.py with pglast 8.9 verified all 43 mappings, controls, checksums, unique versions, Drizzle journal and markers. scripts/package-db.py --check verified 43 sources and 47 tables. The parser counted 55 SQL files, 1,088 statements and 72 PL/pgSQL units including copies.

The 33 Supabase and 10 Drizzle inputs have ten historical candidate differences. docs/phase-4.1.3/original-v2.diff records entries 32, 34, 35, 37–43. The separate v411 package tracks its own provenance. Native migration execution is disabled in config. Only consider stages 00–09 for a confirmed fresh target after approval. Admin bootstrap and optional maintenance are separate decisions. Never combine native replay with this baseline. Earlier stage commits survive later validation failures.

**BLOCKED hosted.** All 43 remote statuses remain UNKNOWN. Recheck project identity, catalog, native ledgers, effective grants, role memberships, extension ownership, Storage policies and backups before approval. If populated, stop for a reviewed forward bridge. Verify GitHub integration branch and auto-apply settings independently before any push.

## Implemented paths and outstanding work

| Area | Local implementation | Remaining acceptance check |
|---|---|---|
| Authentication | src/integrations/supabase/auth-middleware.ts validates bearer claims via getClaims. Browser uses publishable credentials. Privileged server client uses SUPABASE_SECRET_KEY with legacy SUPABASE_SERVICE_ROLE_KEY fallback. | Verify Auth callback allowlist, session renewal, profile provisioning, owner-only reports, Storage ownership and denial across accounts. Retired functions return 401/410 locally. Confirm any old hosted copies are inactive. |
| Agent | src/agent/chat.server.ts, execution.server.ts and verification.server.ts implement multilingual chat, scoped history, tool proposals and verification approval. Stage 05 binds users, conversations and runs. | Test Bengali, English and Banglish streaming, denied tools, stale proposals, identity mismatches and interrupted settlement. Lovable AI gateway and Gemini access remain unverified. |
| MCP | src/agent/mcp.server.ts rejects redirects. mcp/gateway/service.mjs checks proposal digest and records approval. Stage 06 separates registry, execution and audit access. | Provision a separate Node gateway with TLS, restricted DB login, sealing key, signed requests and reviewed allowlist. Verify isolation, retry and health checks. No external target approved. |
| Credits | src/lib/credits.server.ts and stages 03–05 cover allocations, reservations, refunds and signed receipt settlement. Admin checks use is_admin. Payments webhook verifies signatures and derives stable grant keys. | Test signed sandbox replays including changed payloads, team entitlement, interrupted events and receipt/refund reconciliation. Confirm idempotent retries of admin operations. No live billing. |
| Video | src/lib/apiLimits.ts sets 25 MiB and 30 seconds for MP4, MOV and WebM. Agent media validation checks format, duration and hash. pipeline.server.ts discovers the Gradio contract, uploads and calls Hugging Face. spacePrediction.ts parses results. | Verify provider availability, retention disclosure, timeout recovery and refund behavior with approved synthetic media only. Preserve transient processing. Verify report/PDF retrieval and Ed25519 receipts across key rotation using receipts.server.ts. |

## Open security review

Severity reflects potential impact. These are source observations and outstanding tests, with no claim of hosted exploitation.

1. **High — migration path and privileges.** Historical scripts include automatic promotion logic excluded from v411. Keep native replay disabled. Validate owner-only bootstrap with confirmed UUID, operator authorization and a unique audit reference. No administrator creation. Check inherited grants and all 32 local SECURITY DEFINER owners when authorized.
2. **Medium — profile updates.** In 02-foundation.sql lines 862–869 the final UPDATE policy reads profiles and compares email with equality. A null email may deny legitimate edits. Recursion remains unconfirmed. Test own and cross-user updates with authenticated JWT claims, null email and protected columns. Preserve column grants at line 924.
3. **Medium — community integrity.** Lines 876–889 grant anonymous increments without a vote ledger. Line 922 permits null ownership even for signed-in inserts. The tamper trigger omits user_id. Direct client updates are revoked. Define anonymous posting separately, enforce signed-in ownership and unique votes, and test owner deletion and foreign-key behavior.
4. **High — financial authorization.** Inspect org_purchase in 03-drizzle.sql for actor membership enforcement before new credits. src/lib/admin.functions.ts uses a fresh random key on each grant. Bind retries to a stable authorized operation and verify actor, amount and target. Distinguish payment delivery retries from new purchases.
5. **High — agent settlement.** In 05-agent.sql finish_agent_verification returns early for null consent_id. Prove that an agent reservation cannot settle with missing or mismatched approval. Test failed and successful retries and concurrent refund requests before deciding the forward guard.
6. **Medium — gateway trust.** Stage 06 grants gateway state updates and mcp_record upserts a per-execution audit snapshot. Verify terminal transition restrictions and decide whether immutable event history is required. Test cross-owner runs, disabled tools, revocation, secrets in logs and denied registry writes. The gateway remains a trusted service.

Phase 4.1.3 currently contains the comparison diff only. Forward SQL, authenticated role tests and integrated regression results for the open issues are outstanding. Preserve original migrations and v411 evidence.

## Configuration and hosting

- The current shell exports none of the .env.example names. Ignored local files supply some Vite values. Hosted settings are unknown. A clean checkout needs explicit configuration. Git history still contains public project/client settings. Review history for privileged material and rotate credentials disclosed outside secret storage, including the previously shared audit password.
- Provide matching SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY plus browser VITE_SUPABASE_URL and VITE_SUPABASE_PUBLISHABLE_KEY. Keep privileged keys, RECEIPT_SIGNING_SEED and gateway credentials server-side. Preserve RECEIPT_PREVIOUS_PUBLIC_KEYS. Keep audit, CLI and migration credentials out of runtime. checkBrowserEnv.ts detects common privileged values, without guaranteeing arbitrary secret detection.
- Complete template coverage for VITE_PAYMENTS_CLIENT_TOKEN, PADDLE_SANDBOX_API_KEY, PADDLE_LIVE_API_KEY, PAYMENTS_SANDBOX_WEBHOOK_SECRET, PAYMENTS_LIVE_WEBHOOK_SECRET and optional HF_API_TOKEN or HF_TOKEN. paddle.server.ts uses the Lovable connector and LOVABLE_API_KEY. Separate sandbox and live settings.
- Keep VERIFAI_AGENT_ENABLED and VERIFAI_MCP_ENABLED disabled. App gateway settings include MCP_GATEWAY_URL and MCP_GATEWAY_SECRET. Isolate MCP_DATABASE_URL, MCP_DB_CA, MCP_SEAL_KEY and MCP_TARGETS_JSON in the gateway.
- **BLOCKED for release.** vite.config.ts and wrangler.jsonc target Cloudflare with TanStack Start SSR. No root vercel.json or repository GitHub Actions workflow was found. Verify Vercel project ownership, branch mapping and preview triggers. Validate a compatible SSR adapter, API routing, streaming, runtime secrets, function duration and payload limits before selecting Vercel. Test the largest permitted clip end to end. If ingress rejects it, design an approved transient transfer path. No permanent evidence bucket. Verify the gateway separately.

## Evidence and next gates

| Check | Status | Evidence |
|---|---|---|
| Application / MCP / TypeScript | PASS | Latest local baseline 142/142, 9/9 and tsc success. Reused without rerunning. |
| Git whitespace | PASS | Rechecked staged and unstaged tracked diffs. Untracked files require separate review. |
| Static migration package | PASS | Both Python checks rerun for this audit. No SQL executed. |
| Build, changed-file lint, synthetic PostgreSQL 17.10 | PASS previously | database-initialization/review/Results.md. Local Auth and Storage stubs limit coverage. |
| Repository ESLint | FAIL previously | 2,547 errors and 14 warnings recorded. Establish current scope and fix without suppressing tests. |
| Hosted database, Vercel, live AI, payment and remote MCP | NOT TESTED | No external validation in Part 1. |

Next complete the forward security review, reconcile runtime configuration, then rerun affected tests, build, lint and secret checks against the proposed commit. Review automatic integration side effects before any push. Database initialization, GitHub publication and deployment remain separately held.

# Agent foundation operations

## Reproducible development

Use Node 24 with npm 11.19.1 for the application and the isolated MCP package. The old root lock disagreed with the manifest, including the Lovable Vite configuration and missing payment and rendering dependencies. Commit npm lock updates with manifest changes. The legacy Bun files remain for historical context. Do not use them for installs or CI. The Bun release-age guard does not automatically apply to npm. Review dependency age and installation scripts when updating locks.

```sh
npm ci
npm ci --prefix mcp
npm test
npm test --prefix mcp
npm run typecheck
npm run lint
npm run build
```

Run the disposable database smoke test from the checkout root with Node 24. It uses an in-memory PostgreSQL engine with test auth roles, a stub admin check and the relevant historical Drizzle migrations. It reads no service credentials. It does not exercise live Supabase, PostgREST, concurrency under load, or all historical migrations.

```sh
check_dir=$(mktemp -d)
npm install --prefix "$check_dir" --ignore-scripts @electric-sql/pglite@0.6.3
cp tests/phase1-db.mjs "$check_dir/"
node "$check_dir/phase1-db.mjs"
```

## Release order

1. Keep VERIFAI_AGENT_ENABLED unset. Check deployed Supabase history and Drizzle 0000 through 0009 against staging. Verify auth.users, auth.uid, is_admin, account_flags, subscriptions, credit functions, allocation triggers and verification_receipts are present. Do not blindly replay either migration history.
2. Review and apply the two new Supabase SQL files in timestamp order to a disposable staging copy. The settlement migration is required for paid web and API verification even with agents disabled. It adds an optional receipt column, a job table, restricted RPCs and a receipt trigger. It does not backfill or change existing balances. The agent migration adds three metadata tables, read policies, service-only operations and indexes.
3. Refresh the Supabase schema cache and regenerate database types from the reviewed schema. The checked-in additions cover the new client calls. Test with real staging roles, concurrent repeats and simulated network loss. Drain requests from the old release before changing the job-key scheme. Do not retry old pending requests across this boundary.
4. Configure a trusted scheduler to run the following functions every five minutes. No scheduler is installed by the migrations. Monitor unresolved reservations, settlement errors, audit failures and scheduler health. Repeat the first function until it processes fewer than 100 rows when clearing a backlog.

```sql
select public.reconcile_verifications();
select public.expire_agent_runs();
```

5. Deploy the compatible server after migrations. Test normal web and developer flows with the flag off. Enable only in a reviewed environment by setting the server variable VERIFAI_AGENT_ENABLED to exactly true. Roll back by disabling it and draining work. If a server rollback is required, leave the additive schema in place and keep reconciliation running. Older receipt inserts omit the reservation key. Reconcile any pre-migration reservations separately with the operator.

## Execution rules

The authenticated TanStack POST route `/api/agent-tool` accepts JSON up to 4096 bytes with conversationId and runId UUIDs, a registered name and strict arguments. The server derives identity from Supabase auth.getUser with the bearer token, matching the web analysis route. Conversation and run identity are scoped to the authenticated account. An identical conversation UUID under another account represents a separate empty namespace. Each run can execute one read, with ten claims per account per minute and zero paid operations. The claim RPC serializes the budget check. Only claimed operations enter the durable audit. Invalid proposals are rejected before recording any submitted data.

- receipt_summary accepts an owned receipt UUID in the id field and returns id, hash, verdict and score. It does not perform signature verification. Keep using the existing verifier for that purpose.
- admin_health_count takes an empty object, requires admin permission and returns a count.
- One run ID cannot execute twice. Failed read-only work can be retried with a fresh run ID. Stale runs expire after five minutes through scheduled recovery. Cancellation uses AbortSignal at the executor boundary. Agent approval references must remain null until a separate approval flow is reviewed.
- External model suggestions carry no permissions. The existing explanation gateway accepts structured JSON with a bounded deadline. VERIFAI_EXPLANATION_MODEL overrides the adapter default. A future provider implements Provider.complete and optionally stream. Qwen, Gemma, Ollama and vLLM have no active adapters here. The MCP package remains a separate local stdio host integration.

## Credit recovery

Reuse the same job_id on web retries or Idempotency-Key on API retries. Replays return HTTP 409 without another reservation. After a confirmed refund, use a new ID for a deliberate retry. Unkeyed web submissions use the consent UUID. Unkeyed API submissions deduplicate identical bytes for the same owner while outstanding and for five minutes from job start on success. Use an explicit key for reliable long-lived retry protection. Admin tests bypass metering.

The receipt transaction changes a live reservation to usage and captures its receipt ID. Confirmation RPC failure after commit cannot cause an automatic refund. On SETTLEMENT_PENDING, inspect verification_jobs and ledger status before resubmitting. Recovery refunds jobs still reserved after one hour and rejects late receipt insertion. The existing allocation trigger restores the original draws. The service role alone may call the new operational RPCs.

## Privacy boundary

New reports keep numeric evidence, controlled labels, a configured detector identifier and optional validated explanations. The canonical Ed25519 payload is unchanged. Agent tables store identifiers, timestamps and restricted status/tool values. They have no message bodies, tool payloads, media or open JSON fields. Existing stored reports are not rewritten. Review historical thumbnails separately under the applicable retention policy.

The web service processes media in memory. Hugging Face receives the submitted file and may apply independent retention. Dropping a local reference cannot prove deletion by that provider. The explanation provider receives selected metadata. Confirm provider terms and retention independently before making deletion guarantees. Image receipts hash the generated clip. The application does not store the original image in agent history.

# Forward security review · HOLD

For the fresh, closed v411 path only. The 43 original migrations, v411 manifest and review ZIP retain their original checksums. The forward file is a separate proposed release. It is **not** an entry in either native migration system. It has not run on Supabase.

## Operator sequence after separate approval

1. Verify target sikrksokimfhnocfamqe and isolation, owner permissions, provider-managed schemas, histories, backups, maintenance window and paused automation. Stop if either native ledger, application data or baseline markers already exist. An existing installation needs independent reconciliation.
2. Follow ../database-initialization/README.md in order. Check 00-preflight, 01-extensions, 02-foundation, 03-drizzle, 04-verification, 05-agent, 06-mcp, 07-security, 08-storage and 09-validation. Require all catalog and marker checks before proceeding. Do not interleave native migrations, bootstrap, optional maintenance or app traffic.
3. From the repository root check sha256sum -c docs/phase-4.1.3/SHA256SUMS and review the exact forward file. Use an authorized database owner only for initialization. Stage 10 needs table, trigger, policy, function and private schema ownership. Never use the audit role, app credential or gateway login for DDL.
4. Apply 10-security.sql once in a stop-on-error session following separate approval. It uses a single transaction and checks inherited ACLs before commit. Record its digest, operator, target and outcome separately. Never fabricate Supabase or Drizzle migration rows. On failure roll back the open transaction, retain prior stages and keep traffic closed. If the commit is uncertain inspect the vote table, policies, indexes, trigger definitions and grants before any retry. Recover by a reviewed forward correction or separately authorized backup restoration.
5. Verify effective permissions with actual JWT subjects, provider storage, gateway login and synthetic app accounts in an authorized environment. Confirm webhook sequencing and reconciliation. Only then consider application rollout. Keep feature flags disabled and approval for admin bootstrap separate.

## Local regression evidence

The disposable Unix-socket PostgreSQL 17.10 runner uses mock auth and storage schemas. Set TEST_PG_BIN to trusted PostgreSQL binaries with pgcrypto and run node tests/baseline.mjs. The final section imports tests/security413.mjs. No hosted URL is used.

| Area | Evidence, change and reproduction | Local result |
|---|---|---|
| Profile | Stage 02 policy users can update own profile compares email with equality. Owner UPDATE succeeded without recursion. A null email blocked display_name. Stage 10 uses IS NOT DISTINCT FROM. Re-run as two JWT subjects with SELECT/UPDATE RLS and protected fields. | PASS |
| Community | Stage 02 post_identity allowed null owner and anonymous increment. Stage 10 signed_post_owner, private composite vote key and authenticated RPC serialize repeats. Trigger rejects owner mutation combined with a vote. Anonymous null-owner posts remain allowed. | PASS for spoof, null owner, replay, second voter and denied anonymous voting. Prior votes cannot be reconstructed. |
| Money | Stages 03–04 serialize ledger operations. Compete for funds, retry reservations/refunds, inject rollback, race settlement, replay team funding and cross-ledger purchase. Stage 10 locks membership for new team purchases. | PASS on synthetic balances. |
| Payments | Payment handler uses signed occurrence time and stable grant keys. Duplicate creation cannot overwrite a newer state. Failed payment events use a unique detail key. Stage 10 keeps newer subscription state on stale updates. | PASS for local SDK signatures, stale/changed payloads, DB replay and out-of-order checks. Live provider delivery NOT TESTED. |
| Admin | Form UUID survives retries while open. Server binds key to authenticated admin and operation. SQL validates tagged adjustments against confirmed, active administrator records. | PASS unauthorized grant denied. Positive admin grant NOT TESTED. No administrator created. |
| Agent | Stage 05 finish_agent_verification returned early on null consent. Stage 10 checks matching owner, approval, hash, reservation and processing state before receipt insertion. | PASS wrong owner, missing consent, duplicate approval, failure twice, completed job refund denial and persisted multilingual history. |
| Gateway | Stage 06 grants the gateway selected update columns. Stage 10 validates transitions, linked message, revision, tool and server approvals. | PASS disabled tool, mixed-owner FK, premature success, approved execution, terminal update rejection and direct audit write denial. Audit is a latest-state snapshot. Gateway remains trusted for user intent. |
| Privileges | Baseline checks 32 public definers. New private triggers use explicit paths and revoked direct execution. Owner, access and vote table checks run before commit. | PASS fixture. Recheck actual inherited roles before launch. |
| Storage | Baseline private uploads require both owner_id and first folder segment equal auth.uid(). Public presentations and avatars retain admin-only writes. Stage 08 restricts types and limits. | PASS metadata and simulated RLS. Hosted object enforcement NOT TESTED. |

For every subsequent upgrade require explicit predecessor and forward digest. The protected database role, application consent checks and gateway controls all remain necessary. No automatic administrator, permanent evidence storage or live payment operation is part of these tests.

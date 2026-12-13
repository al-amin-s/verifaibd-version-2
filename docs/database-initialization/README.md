# VerifAI • Phase 4.1.1 • review only

**HOLD. No hosted authorization.** Candidate for sikrksokimfhnocfamqe only. Branch chore/connect-new-supabase-project, Git anchor 0d3420dceeed98660f303be1e149f3e18e1063f0. All remote statuses are UNKNOWN. Start with review/Results.md, review/Security.md and review/01-lineage.md. Only a throwaway PostgreSQL fixture ran the grouped SQL.

## Why a separate baseline
All 43 Git sources are immutable. The ten prior edits at positions 1, 3, 8, 9, 10, 15, 23, 32, 38 and 43 have been moved out of native execution. Native files match Git byte for byte, including obsolete and unsafe historical promotion, confirmation and seed logic. **Never run those originals on a fresh project.** The local Supabase config disables native migrations. This cannot guarantee that integrations, older CLI versions or other automation honor it. Disable automatic migration runners independently before any future push. Never run the Drizzle journal against this baseline.

V2 resolves 21 separate inputs in baseline/ plus 22 unchanged originals. The ten earlier changes remain traceable by their V1 hashes. Controls in controls/ are part of the stage transaction, followed by removal of TRIGGER, REFERENCES and TRUNCATE from nonowners on newly created public tables. review/01-lineage.md lists Git, prior candidate, V2 and grouped-body hashes with positions. The final column describes changes, with controls documented separately in Security.md. The dependency graph uses solid edges for chosen order and dotted edges for inferred object references. It is conservative, not exhaustive runtime analysis. Source 34 uses a deferred PL/pgSQL purchase lookup of org_ledger created at 35. No RPC calls are allowed between these definitions. Both are in one transaction.

Only verifai_init.baseline_v411 records candidate source, position and digest. It makes no claim about historical effects omitted at 10, 15, 23 or 38. Both native ledgers stay untouched. A full join checks exact prefixes before and after each grouped stage. This detects missing, extra or changed tuples. Literal digests cannot attest to arbitrary manual edits, independent catalog drift, privileged tampering or skipped controls. Verify the archive digest through a trusted channel. Never paste fragments or execute source inputs separately.

## Proposed sequence only after separate approval
First confirm dashboard project identity independently, freeze signup, traffic, jobs and migration automation, verify restore capability, and review provider permissions. A database named postgres is insufficient identification. Use a stop-on-error client and one operator. Check each committed prefix before proceeding.

| Stage in exact order | Prerequisite and effect |
|---|---|
| 00-preflight.sql | Read-only catalog inspection. Check audit permissions, extension location, role inheritance, default ACLs, storage metadata, existing objects, users and both ledgers separately. Stop on unexpected state. |
| 01-extensions.sql | Trusted database owner. Fresh project only. Requires pgcrypto, schema creation and access to managed metadata. Creates private baseline ledger. |
| 02-foundation.sql | Positions 1–28 in manifest order. Profiles before identity-dependent policies. Requires auth trigger and managed storage policy rights. Keep access closed through 09. |
| 03-drizzle.sql | 29–38, journal indices 0000–0009. Receipt schema first, then privacy, ledger, organizations, allocations and bootstrap controls. No native journal records. |
| 04-verification.sql | 39. Receipt and balance routines must exist before verification jobs and atomic settlement. |
| 05-agent.sql | 40–42. Runs before messages, then verification approvals and report links. |
| 06-mcp.sql | 43. Depends on agent keys and message constraint. Needs CREATEROLE. NOLOGIN group only. |
| 07-security.sql | Read-only effective ACL and owner assertions. Review all policy results. Any error blocks release. |
| 08-storage.sql | Separate transaction. Requires delegated rights on storage.buckets. Verify supported provider method first. Sets limits and snapshots visibility. Rejects replay. |
| 09-validation.sql | Read-only exact history, RLS presence and bucket snapshot checks. Independently verify schema, ACLs and signed application workflows. |

admin-bootstrap.sql and maintenance-optional.sql are excluded. Each requires separate approval. Maintenance needs reviewed pg_cron permissions and can trigger financial recovery. Never schedule by default.

## Existing installations and future releases
Do not retrofit v411 over native history. For an existing project first reconcile both native ledgers, effective schema and owners. Prepare a new uniquely versioned forward bridge for trigger, ACL, settlement, storage and promotion changes after reconciling balances and ownership. Preserve all receipts, users and historic metadata. Never mark the bridge applied on a fresh project. Compare canonical catalogs for parity before both tracks join one new forward-only release stream with explicit predecessor, digest and migration ID. Retain a separate baseline or bridge provenance record. No bridge or native conversion is authorized or supplied.

## Recovery
01–06 and 08 commit separately. Advisory locks expire at each commit. On any error stop and roll back the open transaction. On uncertain commit inspect the exact prefix and all affected objects before considering a continuation. Do not replay, reset or fabricate success markers. Keep access closed and prepare reviewed forward repair or separately approved restore. Reconcile storage files, scheduler state, group memberships and external events independently. An 07/09 error cannot undo prior commits.

## Reproduction
From ZIP root verify SHA256SUMS and run python3 scripts/check-baseline.py with pglast 8.9 and assertions enabled. The bundle includes effective inputs, without superseded native files. In the original repository python3 scripts/package-db.py --check also checks the immutable native sources. scripts/review-baseline.py needs Git anchor and pglast. tests/baseline.mjs requires installed mcp dependencies and TEST_PG_BIN pointing to trusted PostgreSQL 17 binaries with pgcrypto. It uses a disposable local Unix socket, custom Auth/Storage stubs and synthetic records. No hosted URI is accepted.

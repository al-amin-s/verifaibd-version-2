# Findings and control boundaries

## HIGH • history and posts
PASS on the isolated path. See README for the native runner hazard. Legacy promotion and confirmation statements are excluded from all effective inputs. Post category belongs to analyses. No community category field or write path was found. Position 25 removes only the invalid comparison. The remaining trigger allows increments by one. The browser has no direct UPDATE or DELETE privilege. INSERT starts at zero and can only name the caller or leave ownership null. Anonymous submission remains allowed without RETURNING. Final reads are owner/admin scoped. The existing public increment RPC accepts a post UUID and can be called repeatedly. It is not a distinct-voter mechanism.

## HIGH • credits and settlement
PASS for tested synthetic cases. Pricing, expiry semantics and receipt signing code are unchanged. Private helper execution and direct monetary writes are revoked from clients and service. A trusted service may call verification, grant and team RPCs. It must derive actors and prices from authenticated server context. Database job and ledger keys are unique. Account advisory locks serialize spending, while earliest-expiring allocations are locked, drawn and bounded. Insufficient draws abort. A reservation is converted to usage in place, so this ledger is not strictly append-only. A receipt trigger requires the reserved job owner and ties settlement to the receipt ID. Job row locking serializes refund and settlement. A refund restores matched draws once, including original expirations. An expired allocation does not become spendable again. Null reservation keys still support uncharged receipts. SQL does not verify Ed25519 signatures.

Grants bind duplicate keys to user, amount and reason, with source and expiry for sourced grants. Negative manual adjustments remain permitted only within available funds. Administrative refund grants use the admin key namespace and are distinct from job reversals. Team transfers require membership, manager authority for grants, matching recipient and sufficient funds. A transaction key lock serializes personal versus team purchase callbacks. Five interleavings confirm actual blocking with pg_blocking_pids. See PostgreSQL.txt. A second request with a new unrelated key is a new operation. Provider signature validation and stable event IDs remain essential. No live payment, external webhook, detector, expiration sweep or scheduler was exercised.

## MEDIUM • privileged routines
See Definers.md for all final signatures and 03-routines.md for replacements. All 32 final definers run as postgres in this fixture with pg_catalog then pg_temp. Application relations are schema qualified. Explicit client calls are limited to the admin predicate and community increment. Admin lookup is self scoped for web users. Trigger entry points and low-level balance mutation helpers are owner internal. Service-only agent RPCs depend on authenticated server identities. Access to the audit role and gateway must be checked for indirect grants. Stage 07 checks effective permissions, role attributes, membership, ownership and search paths. Hosted default ACLs and provider ownership remain BLOCKED. postgres has extensive authority. A dedicated owner transition requires separately reviewed grants and RLS compatibility.

## MEDIUM • Storage
| Bucket | Visibility | Writes | Limit and allowed types |
|---|---|---|---|
| uploads | Private | Authenticated owner_id plus exact first UID folder and nonempty suffix, including update destination | 10 MiB • PNG JPEG WebP PDF |
| presentations | Public | Admin only | 20 MiB • PNG JPEG WebP PDF PPTX |
| team-avatars | Public | Admin only | 5 MiB • PNG JPEG WebP |

PostgreSQL policies and metadata passed. Public URLs remain readable regardless of application page visibility. Never put private evidence in them. Verify managed owner_id population, signed URL behavior, MIME and size enforcement through the Storage API separately. SQL metadata does not validate bytes. No permanent video storage was added. Provider retention is outside this test.

## MEDIUM • MCP
| Object | verifai_gateway | Browser and service |
|---|---|---|
| mcp_servers | SELECT, insert configuration, update description, approval and health fields. No endpoint rewrite | No direct rights |
| mcp_tools | SELECT, insert discovery fields, update metadata, permission, enablement, budget and revisions. No alias rewrite | No direct rights |
| mcp_executions | SELECT, insert pending request data, update decision, approval, sealed payload and outcome. No actor rewrite | No direct rights |
| mcp_audit | SELECT. Trigger upserts state | No direct rights |
| mcp_actor and mcp_cleanup | EXECUTE | No direct rights |

The gateway remains a trusted cross-tenant principal. Server policy verifies actor, ownership, approval, permission and effects. A compromised gateway credential is not contained by per-user RLS. Keep the group NOLOGIN and unassigned until separate provisioning. No DELETE or audit writes granted. Audit rows reflect latest state, not an immutable event stream. Token material and database TLS configuration stay in server environment. Gateway tests covered redirect refusal, target restrictions and unauthorized access. Hosted key installation and rotation are NOT TESTED.

## MEDIUM • admin
No bootstrap executed successfully. The disabled template requires both postgres identities, no JWT context, explicit UUID, structured ticket and an existing nonanonymous, nondeleted confirmed account with a profile. Locks protect the first assignment and audit insert in one transaction. Service and website profile writes exclude privileged fields. Verify operator identity, independent approval and ticket authenticity outside SQL. Database owners can override controls. The positive assignment path is intentionally NOT TESTED.

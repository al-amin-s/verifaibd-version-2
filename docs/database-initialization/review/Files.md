# Worktree scope

All 43 native SQL files match Git. The ten prior edits were preserved as baseline inputs with additional corrections. Untracked docs, scripts and tests are outside the tracked statistic. The complete working tree includes earlier Phase 4.1/4.2 work. No secret-bearing diffs included.

~~~
 .env                                         |   6 -
 .env.development                             |   1 -
 .env.production                              |   1 -
 .gitignore                                   |   6 +
 AGENTS.md                                    |   2 +-
 src/agent/mcp.server.ts                      |  18 ++-
 src/agent/mcp.test.ts                        |  15 ++
 src/integrations/supabase/client.server.ts   |  31 ++--
 supabase/config.toml                         |  10 +-
 supabase/functions/analyze-video/index.ts    | 222 +--------------------------
 supabase/functions/forensic-explain/index.ts | 106 +------------
 vite.config.ts                               |  13 ++
 12 files changed, 87 insertions(+), 344 deletions(-)
.env.example
docs/database-initialization/00-preflight.sql
docs/database-initialization/01-extensions.sql
docs/database-initialization/02-foundation.sql
docs/database-initialization/03-drizzle.sql
docs/database-initialization/04-verification.sql
docs/database-initialization/05-agent.sql
docs/database-initialization/06-mcp.sql
docs/database-initialization/07-security.sql
docs/database-initialization/08-storage.sql
docs/database-initialization/09-validation.sql
docs/database-initialization/README.md
docs/database-initialization/admin-bootstrap.sql
docs/database-initialization/baseline/0003_pilots_reviews_health.sql
docs/database-initialization/baseline/0005_credits_foundation.sql
docs/database-initialization/baseline/0006_billing_and_org_teams.sql
docs/database-initialization/baseline/0008_credit_allocations_and_pricing.sql
docs/database-initialization/baseline/0009_owner_admin_on_confirm.sql
docs/database-initialization/baseline/20260522101609_36962a01-4cac-490f-9836-46ed3e0cdffb.sql
docs/database-initialization/baseline/20260523201247_568aa9d6-0991-4baf-8985-3d6bcc88cf83.sql
docs/database-initialization/baseline/20260526200330_eca43220-23ea-4340-a20b-160bb0f3afee.sql
docs/database-initialization/baseline/20260526201810_dec54695-58c5-4b37-a06a-7adc03d84086.sql
docs/database-initialization/baseline/20260526202844_eef62ee5-ca8e-4b2d-a19c-bef6ae115de2.sql
docs/database-initialization/baseline/20260527092107_68b81778-584a-4b9b-b76f-538e8a491d6f.sql
docs/database-initialization/baseline/20260530151138_89e9ad27-5690-4d3b-b270-b0ac56e1e912.sql
docs/database-initialization/baseline/20260530151215_786bd136-fbc7-4225-bf5f-231a371c4f83.sql
docs/database-initialization/baseline/20260606203436_ed6d884c-85ab-4d78-9a78-d99d0bbd3db0.sql
docs/database-initialization/baseline/20260608153357_69e5e078-2271-41f7-af8f-32ff8f44e046.sql
docs/database-initialization/baseline/20260611054321_4f5bef76-eee2-4523-8d62-e28b8e36de03.sql
docs/database-initialization/baseline/20261212000100_verification_settlement.sql
docs/database-initialization/baseline/20261212000200_agent_foundation.sql
docs/database-initialization/baseline/20261212000300_agent_chat.sql
docs/database-initialization/baseline/20261212000400_agent_verification.sql
docs/database-initialization/baseline/20261212000500_mcp.sql
docs/database-initialization/controls/02-foundation.sql
docs/database-initialization/controls/03-drizzle.sql
docs/database-initialization/controls/04-verification.sql
docs/database-initialization/controls/05-agent.sql
docs/database-initialization/controls/06-mcp.sql
docs/database-initialization/history.lock.json
docs/database-initialization/maintenance-optional.sql
docs/database-initialization/migration-manifest.json
docs/database-initialization/review/01-lineage.md
docs/database-initialization/review/02-graph.md
docs/database-initialization/review/03-routines.md
docs/database-initialization/review/04-policies.md
docs/database-initialization/review/05-grants.md
docs/database-initialization/review/06-owner.md
docs/database-initialization/review/07-tables.md
docs/database-initialization/review/Definers.md
docs/database-initialization/review/PostgreSQL.txt
docs/database-initialization/review/Results.md
docs/database-initialization/review/Security.md
docs/database-initialization/review/dependencies.mmd
docs/database-initialization/review/static-results.txt
docs/supabase-init-inventory.md
mcp/audit-database.mjs
scripts/check-baseline.py
scripts/package-db.py
scripts/review-baseline.py
src/lib/__tests__/baseline.test.ts
src/lib/__tests__/initialization.test.ts
src/lib/__tests__/security.test.ts
src/lib/checkBrowserEnv.ts
tests/baseline.mjs
tests/role-predicates.mjs
~~~

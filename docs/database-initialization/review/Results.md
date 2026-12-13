# Phase 4.1.1 • local results
| Check | Before | After |
|---|---|---|
| Application | 139 | PASS 142 including three new manifest tests |
| MCP | 9 | PASS 9 |
| TypeScript | PASS | PASS |
| Production build | PASS | PASS with existing bundler/deprecation warnings |
| Changed TS and MJS ESLint | — | PASS |
| Repository ESLint | FAIL | FAIL 2547 errors and 14 warnings on full run |
| PostgreSQL | Previously static review | PASS 17.10 isolated fixture, see PostgreSQL.txt |
| Static SQL and migration mapping | 43 sources | PASS 43, see static-results.txt |
| Hosted validation | — | BLOCKED by authorization |
| Admin creation, live billing, deployed flags and recovery drill | — | NOT TESTED |

SEC-001 PASS in baseline. No email promotion. Historical files must remain inactive.
SEC-002 PASS locally. Signup role allowlist and protected profile grants reject escalation.
SEC-003 PASS locally. No confirmation promotion callback or swallowed bootstrap errors.
SEC-004 PASS locally. Secret-first server credentials, legacy fallback and browser guard. Live project keys NOT TESTED.
SEC-005 PASS locally. Retired endpoints disabled with JWT verification configured, no provider call. Hosted status NOT TESTED.
SEC-006 PASS locally. Manual redirects in MCP client tests. Deployed Cloudflare runtime NOT TESTED.

The 151 application and MCP tests exclude PostgreSQL and parser checks. The local fixture models broad default table and routine privileges. Actual provider Auth, Storage, memberships, extension availability, pre-existing migration history and platform owner restrictions remain unverified. Do not initialize or enable migration automation. No hosted operations or Git push occurred.

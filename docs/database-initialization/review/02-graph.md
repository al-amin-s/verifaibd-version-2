# Execution and object edges · arrows in the table point to prerequisites

| # | Previous required | Referenced definitions | Managed names | Introduces | Replaces |
|---|---|---|---|---|---|
| 1 | Start |  | auth.uid, auth.users | profiles, handle_new_user |  |
| 2 | 1 | handle_new_user → 1 |  |  |  |
| 3 | 2 | profiles → 1 | auth.uid | prevent_role_change |  |
| 4 | 3 | prevent_role_change → 3 |  |  |  |
| 5 | 4 | profiles → 1 | auth.uid | submission_links |  |
| 6 | 5 |  | auth.uid, storage.buckets, storage.objects | analyses, public_analyses |  |
| 7 | 6 | analyses → 6 | storage.objects |  |  |
| 8 | 7 | analyses → 6, handle_new_user → 1, profiles → 1 | auth.uid, auth.users | is_admin, presentations, public_feed | handle_new_user |
| 9 | 8 | analyses → 6, handle_new_user → 8, is_admin → 8, prevent_role_change → 3, profiles → 1 | auth.uid, storage.foldername, storage.objects |  | prevent_role_change |
| 10 | 9 | is_admin → 8, presentations → 8 | auth.uid, storage.foldername, storage.objects |  |  |
| 11 | 10 | profiles → 1 |  |  |  |
| 12 | 11 | is_admin → 8 |  |  |  |
| 13 | 12 | is_admin → 8 |  |  |  |
| 14 | 13 | presentations → 8 | storage.buckets, storage.objects |  |  |
| 15 | 14 |  |  |  |  |
| 16 | 15 | presentations → 8 | storage.objects |  |  |
| 17 | 16 | presentations → 8 | storage.buckets, storage.objects |  |  |
| 18 | 17 | is_admin → 8 |  |  |  |
| 19 | 18 | is_admin → 8, presentations → 8 | auth.uid | analysis_reports |  |
| 20 | 19 | is_admin → 8 | auth.uid, storage.buckets, storage.objects | docs_config, team_members, docs_sections |  |
| 21 | 20 | docs_config → 20, docs_sections → 20, is_admin → 8, presentations → 8, team_members → 20 | auth.uid | docs_publicly_available |  |
| 22 | 21 | docs_config → 20, docs_publicly_available → 21 |  |  | docs_publicly_available |
| 23 | 22 |  | auth.users | community_posts |  |
| 24 | 23 | analyses → 6, is_admin → 8, submission_links → 5 | auth.uid |  |  |
| 25 | 24 | community_posts → 23, is_admin → 8, presentations → 8, profiles → 1 | auth.uid, storage.objects | prevent_community_post_tampering |  |
| 26 | 25 | analyses → 6, community_posts → 23, is_admin → 8, profiles → 1 | auth.uid |  |  |
| 27 | 26 | community_posts → 23 |  | increment_community_support |  |
| 28 | 27 |  |  | feature_waitlist |  |
| 29 | 28 |  | auth.uid | consent_records, verification_receipts, api_keys, api_usage, pilot_waitlist |  |
| 30 | 29 | verification_receipts → 29 |  | report_feedback, analysis_rate_limits |  |
| 31 | 30 | api_usage → 29 |  | sandbox_keys |  |
| 32 | 31 | is_admin → 8, pilot_waitlist → 29 | auth.uid | review_requests, health_checks |  |
| 33 | 32 | analysis_reports → 19, community_posts → 23, is_admin → 8, pilot_waitlist → 29, submission_links → 5 | auth.uid |  |  |
| 34 | 33 | analyses → 6, is_admin → 8, verification_receipts → 29 | auth.uid | app_settings, credit_ledger, credit_balance, reserve_credits, consume_credits, refund_credits, grant_credits, impact_applications, referrals, webhooks, webhook_deliveries, abuse_flags, changelog_entries |  |
| 35 | 34 | credit_balance → 34, credit_ledger → 34 | auth.uid | subscriptions, org_teams, org_members, org_ledger, org_balance, org_fund, org_grant, org_purchase |  |
| 36 | 35 | app_settings → 34 |  |  |  |
| 37 | 36 | app_settings → 34, credit_balance → 34, credit_ledger → 34, org_ledger → 35 |  | credit_allocations, credit_draws, account_flags, credit_ledger_allocate, grant_credits_src, credit_breakdown | credit_balance |
| 38 | 37 | account_flags → 37, api_usage → 29, consent_records → 29, credit_allocations → 37, credit_balance → 37, credit_draws → 37, credit_ledger → 34, profiles → 1, verification_receipts → 29 | auth.users | admin_assignment_audit |  |
| 39 | 38 | consume_credits → 34, credit_ledger → 34, refund_credits → 34, reserve_credits → 34, verification_receipts → 29 |  | verification_jobs, reserve_verification, settle_verified_receipt, confirm_verification, refund_verification, reconcile_verifications |  |
| 40 | 39 | account_flags → 37, is_admin → 8 | auth.uid, auth.users | agent_conversations, agent_runs, agent_tool_calls, claim_agent_run, finish_agent_run, expire_agent_runs |  |
| 41 | 40 | account_flags → 37, agent_conversations → 40, agent_runs → 40, agent_tool_calls → 40 | auth.uid | agent_messages, agent_chat |  |
| 42 | 41 | agent_messages → 41, agent_runs → 40, consent_records → 29, is_admin → 8, refund_verification → 39, reserve_verification → 39, verification_jobs → 39, verification_receipts → 29 |  | agent_verifications, agent_refund_events, guard_agent_verification, finish_agent_verification, agent_verify, recover_agent_verifications, agent_report_ref |  |
| 43 | 42 | account_flags → 37, agent_messages → 41, agent_runs → 40, is_admin → 8, profiles → 1 | auth.users | mcp_servers, mcp_tools, mcp_executions, mcp_audit, mcp_record, mcp_actor, mcp_cleanup |  |

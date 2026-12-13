# Explicit grants and revokes in order · inherited and automatic grants require a live catalog

| Source | Statement |
|---|---|
| 2 @ byte 0 | REVOKE EXECUTE ON FUNCTION public.handle_new_user () FROM PUBLIC, anon, authenticated |
| 4 @ byte 0 | REVOKE EXECUTE ON FUNCTION public.prevent_role_change () FROM PUBLIC, anon, authenticated |
| 6 @ byte 1303 | GRANT SELECT ON TABLE public.public_analyses TO anon, authenticated |
| 8 @ byte 3102 | GRANT SELECT ON TABLE public.presentations TO anon, authenticated |
| 8 @ byte 3163 | GRANT INSERT, UPDATE, DELETE ON TABLE public.presentations TO authenticated |
| 8 @ byte 3234 | GRANT ALL PRIVILEGES ON TABLE public.presentations TO service_role |
| 8 @ byte 4317 | GRANT SELECT ON TABLE public.public_feed TO anon, authenticated |
| 8 @ byte 4536 | GRANT SELECT, INSERT ON TABLE public.analyses TO anon |
| 8 @ byte 4585 | GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.analyses TO authenticated |
| 8 @ byte 4659 | GRANT ALL PRIVILEGES ON TABLE public.analyses TO service_role |
| 8 @ byte 6655 | REVOKE INSERT ON TABLE public.profiles FROM PUBLIC, anon, authenticated |
| 9 @ byte 1143 | REVOKE UPDATE (role, is_admin) ON TABLE public.profiles FROM authenticated, anon |
| 9 @ byte 1308 | REVOKE SELECT ON TABLE public.analyses FROM anon, authenticated |
| 9 @ byte 1367 | GRANT SELECT (id, user_id, image_url, original_filename, file_size_bytes, trust_score, fake_probability, real_probability, verdict, verdict_bn, confidence, model_version, explanation_en, explanation_bn, analysis_time_ms, created_at, expires_at, content_type, is_visible, category) ON TABLE public.analyses TO anon, authenticated |
| 9 @ byte 3010 | REVOKE EXECUTE ON FUNCTION public.is_admin (uuid) FROM anon, authenticated, PUBLIC |
| 9 @ byte 3093 | REVOKE EXECUTE ON FUNCTION public.handle_new_user () FROM anon, authenticated, PUBLIC |
| 9 @ byte 3179 | REVOKE EXECUTE ON FUNCTION public.prevent_role_change () FROM anon, authenticated, PUBLIC |
| 11 @ byte 0 | GRANT SELECT, INSERT, UPDATE ON TABLE public.profiles TO authenticated |
| 11 @ byte 66 | GRANT SELECT ON TABLE public.profiles TO anon |
| 11 @ byte 107 | GRANT ALL PRIVILEGES ON TABLE public.profiles TO service_role |
| 12 @ byte 0 | GRANT EXECUTE ON FUNCTION public.is_admin (uuid) TO authenticated |
| 12 @ byte 66 | GRANT EXECUTE ON FUNCTION public.is_admin (uuid) TO service_role |
| 13 @ byte 0 | REVOKE EXECUTE ON FUNCTION public.is_admin (uuid) FROM authenticated |
| 13 @ byte 69 | REVOKE EXECUTE ON FUNCTION public.is_admin (uuid) FROM anon |
| 18 @ byte 0 | GRANT EXECUTE ON FUNCTION public.is_admin (uuid) TO anon, authenticated, service_role |
| 19 @ byte 310 | GRANT SELECT, INSERT ON TABLE public.analysis_reports TO anon |
| 19 @ byte 367 | GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.analysis_reports TO authenticated |
| 19 @ byte 449 | GRANT ALL PRIVILEGES ON TABLE public.analysis_reports TO service_role |
| 20 @ byte 655 | GRANT SELECT ON TABLE public.docs_config TO anon, authenticated |
| 20 @ byte 714 | GRANT ALL PRIVILEGES ON TABLE public.docs_config TO service_role |
| 20 @ byte 763 | GRANT INSERT, UPDATE, DELETE ON TABLE public.docs_config TO authenticated |
| 20 @ byte 1659 | GRANT SELECT ON TABLE public.team_members TO anon, authenticated |
| 20 @ byte 1719 | GRANT ALL PRIVILEGES ON TABLE public.team_members TO service_role |
| 20 @ byte 1769 | GRANT INSERT, UPDATE, DELETE ON TABLE public.team_members TO authenticated |
| 20 @ byte 2527 | GRANT SELECT ON TABLE public.docs_sections TO anon, authenticated |
| 20 @ byte 2588 | GRANT ALL PRIVILEGES ON TABLE public.docs_sections TO service_role |
| 20 @ byte 2639 | GRANT INSERT, UPDATE, DELETE ON TABLE public.docs_sections TO authenticated |
| 21 @ byte 388 | GRANT EXECUTE ON FUNCTION public.docs_publicly_available () TO anon, authenticated, service_role |
| 22 @ byte 388 | GRANT EXECUTE ON FUNCTION public.docs_publicly_available () TO anon, authenticated, service_role |
| 23 @ byte 374 | GRANT SELECT, INSERT ON TABLE public.community_posts TO anon, authenticated |
| 23 @ byte 445 | GRANT UPDATE (support_count) ON TABLE public.community_posts TO anon, authenticated |
| 23 @ byte 524 | GRANT ALL PRIVILEGES ON TABLE public.community_posts TO service_role |
| 25 @ byte 1247 | REVOKE EXECUTE ON FUNCTION public.prevent_community_post_tampering () FROM PUBLIC, anon, authenticated |
| 27 @ byte 476 | REVOKE ALL PRIVILEGES ON FUNCTION public.increment_community_support (uuid) FROM PUBLIC |
| 27 @ byte 553 | GRANT EXECUTE ON FUNCTION public.increment_community_support (uuid) TO anon, authenticated |
| 28 @ byte 286 | GRANT INSERT ON TABLE public.feature_waitlist TO anon, authenticated |
| 28 @ byte 350 | GRANT ALL PRIVILEGES ON TABLE public.feature_waitlist TO service_role |
| 28 @ byte 726 | REVOKE UPDATE, DELETE, TRUNCATE ON TABLE public.community_posts FROM PUBLIC, anon, authenticated |
| 28 @ byte 814 | REVOKE UPDATE (support_count) ON TABLE public.community_posts FROM PUBLIC, anon, authenticated |
| 28 @ byte 901 | REVOKE EXECUTE ON FUNCTION public.handle_new_user (), public.prevent_community_post_tampering (), public.prevent_role_change () FROM PUBLIC, anon, authenticated, service_role |
| 28 @ byte 1069 | REVOKE EXECUTE ON FUNCTION public.is_admin (uuid) FROM PUBLIC |
| 28 @ byte 1131 | GRANT EXECUTE ON FUNCTION public.is_admin (uuid) TO anon, authenticated, service_role |
| 28 @ byte 1392 | REVOKE INSERT, UPDATE, DELETE ON TABLE public.profiles FROM PUBLIC, anon, authenticated, service_role |
| 28 @ byte 1484 | GRANT UPDATE (display_name, full_name, organization) ON TABLE public.profiles TO authenticated, service_role |
| 28 @ byte 1585 | REVOKE TRUNCATE, REFERENCES, TRIGGER ON TABLE public.profiles, public.submission_links, public.analyses, public.presentations, public.analysis_reports, public.docs_config, public.team_members, public.docs_sections, public.community_posts, public.feature_waitlist FROM PUBLIC, anon, authenticated, service_role |
| 29 @ byte 234 | GRANT ALL PRIVILEGES ON TABLE public.consent_records TO service_role |
| 29 @ byte 882 | GRANT ALL PRIVILEGES ON TABLE public.verification_receipts TO service_role |
| 29 @ byte 1275 | GRANT SELECT, INSERT, UPDATE ON TABLE public.api_keys TO authenticated |
| 29 @ byte 1341 | GRANT ALL PRIVILEGES ON TABLE public.api_keys TO service_role |
| 29 @ byte 2075 | GRANT ALL PRIVILEGES ON TABLE public.api_usage TO service_role |
| 29 @ byte 2628 | GRANT INSERT ON TABLE public.pilot_waitlist TO anon, authenticated |
| 29 @ byte 2690 | GRANT ALL PRIVILEGES ON TABLE public.pilot_waitlist TO service_role |
| 30 @ byte 312 | GRANT ALL PRIVILEGES ON TABLE public.report_feedback TO service_role |
| 30 @ byte 702 | GRANT ALL PRIVILEGES ON TABLE public.analysis_rate_limits TO service_role |
| 31 @ byte 232 | GRANT ALL PRIVILEGES ON TABLE public.sandbox_keys TO service_role |
| 32 @ byte 157 | GRANT SELECT ON TABLE public.pilot_waitlist TO authenticated |
| 32 @ byte 563 | GRANT SELECT, UPDATE ON TABLE public.review_requests TO authenticated |
| 32 @ byte 628 | GRANT ALL PRIVILEGES ON TABLE public.review_requests TO service_role |
| 32 @ byte 1262 | GRANT ALL PRIVILEGES ON TABLE public.health_checks TO service_role |
| 34 @ byte 213 | GRANT SELECT ON TABLE public.app_settings TO anon, authenticated |
| 34 @ byte 273 | GRANT ALL PRIVILEGES ON TABLE public.app_settings TO service_role |
| 34 @ byte 1333 | GRANT SELECT ON TABLE public.credit_ledger TO authenticated |
| 34 @ byte 1388 | GRANT ALL PRIVILEGES ON TABLE public.credit_ledger TO service_role |
| 34 @ byte 4922 | REVOKE EXECUTE ON FUNCTION public.reserve_credits (uuid, integer, text), public.consume_credits (text, text), public.refund_credits (text), public.grant_credits (uuid, integer, text, text, text) FROM PUBLIC, anon, authenticated |
| 34 @ byte 5132 | GRANT EXECUTE ON FUNCTION public.reserve_credits (uuid, integer, text), public.consume_credits (text, text), public.refund_credits (text), public.grant_credits (uuid, integer, text, text, text) TO service_role |
| 34 @ byte 5324 | REVOKE EXECUTE ON FUNCTION public.credit_balance (uuid) FROM PUBLIC, anon |
| 34 @ byte 5398 | GRANT EXECUTE ON FUNCTION public.credit_balance (uuid) TO authenticated, service_role |
| 34 @ byte 5905 | GRANT ALL PRIVILEGES ON TABLE public.impact_applications TO service_role |
| 34 @ byte 6253 | GRANT SELECT ON TABLE public.referrals TO authenticated |
| 34 @ byte 6304 | GRANT ALL PRIVILEGES ON TABLE public.referrals TO service_role |
| 34 @ byte 6815 | GRANT ALL PRIVILEGES ON TABLE public.webhooks TO service_role |
| 34 @ byte 7488 | GRANT ALL PRIVILEGES ON TABLE public.webhook_deliveries TO service_role |
| 34 @ byte 7802 | GRANT ALL PRIVILEGES ON TABLE public.abuse_flags TO service_role |
| 34 @ byte 8260 | GRANT SELECT ON TABLE public.changelog_entries TO anon, authenticated |
| 34 @ byte 8325 | GRANT ALL PRIVILEGES ON TABLE public.changelog_entries TO service_role |
| 35 @ byte 606 | GRANT SELECT ON TABLE public.subscriptions TO authenticated |
| 35 @ byte 661 | GRANT ALL PRIVILEGES ON TABLE public.subscriptions TO service_role |
| 35 @ byte 1868 | GRANT ALL PRIVILEGES ON TABLE public.org_teams, public.org_members, public.org_ledger TO service_role |
| 35 @ byte 5807 | REVOKE EXECUTE ON FUNCTION public.org_balance (uuid), public.org_fund (uuid, uuid, integer, text), public.org_grant (uuid, uuid, uuid, integer, text, text), public.org_purchase (uuid, uuid, integer, text) FROM PUBLIC, anon, authenticated |
| 35 @ byte 6019 | GRANT EXECUTE ON FUNCTION public.org_balance (uuid), public.org_fund (uuid, uuid, integer, text), public.org_grant (uuid, uuid, uuid, integer, text, text), public.org_purchase (uuid, uuid, integer, text) TO service_role |
| 36 @ byte 62 | REVOKE SELECT ON TABLE public.app_settings FROM anon |
| 37 @ byte 698 | GRANT ALL PRIVILEGES ON TABLE public.credit_allocations TO service_role |
| 37 @ byte 1123 | GRANT ALL PRIVILEGES ON TABLE public.credit_draws TO service_role |
| 37 @ byte 1399 | GRANT ALL PRIVILEGES ON TABLE public.account_flags TO service_role |
| 37 @ byte 3710 | REVOKE EXECUTE ON FUNCTION public.credit_ledger_allocate () FROM PUBLIC, anon, authenticated |
| 37 @ byte 5576 | REVOKE EXECUTE ON FUNCTION public.grant_credits_src (uuid, integer, text, text, text, text, timestamptz) FROM PUBLIC, anon, authenticated |
| 37 @ byte 5704 | GRANT EXECUTE ON FUNCTION public.grant_credits_src (uuid, integer, text, text, text, text, timestamptz) TO service_role |
| 37 @ byte 6240 | REVOKE EXECUTE ON FUNCTION public.credit_breakdown (uuid) FROM PUBLIC, anon, authenticated |
| 37 @ byte 6331 | GRANT EXECUTE ON FUNCTION public.credit_breakdown (uuid) TO service_role |
| 38 @ byte 253 | REVOKE EXECUTE ON FUNCTION public.credit_balance (uuid) FROM PUBLIC, anon, authenticated |
| 38 @ byte 342 | GRANT EXECUTE ON FUNCTION public.credit_balance (uuid) TO service_role |
| 38 @ byte 765 | REVOKE ALL PRIVILEGES ON TABLE public.admin_assignment_audit FROM PUBLIC, anon, authenticated, service_role |
| 38 @ byte 951 | REVOKE ALL PRIVILEGES ON TABLE public.profiles FROM PUBLIC, anon, authenticated |
| 38 @ byte 1015 | GRANT SELECT, UPDATE (display_name, full_name, organization) ON TABLE public.profiles TO authenticated |
| 38 @ byte 1110 | REVOKE INSERT, UPDATE, DELETE, TRUNCATE ON TABLE public.credit_ledger FROM PUBLIC, anon, authenticated |
| 38 @ byte 1208 | REVOKE ALL PRIVILEGES ON TABLE public.credit_allocations, public.credit_draws, public.account_flags, public.verification_receipts, public.consent_records, public.api_usage FROM PUBLIC, anon, authenticated |
| 38 @ byte 1458 | REVOKE INSERT, UPDATE, DELETE, TRUNCATE ON TABLE public.credit_ledger, public.org_ledger, public.credit_allocations, public.credit_draws FROM PUBLIC, anon, authenticated, service_role |
| 38 @ byte 1628 | REVOKE EXECUTE ON FUNCTION public.credit_ledger_allocate (), public.reserve_credits (uuid, integer, text), public.consume_credits (text, text), public.refund_credits (text) FROM PUBLIC, anon, authenticated, service_role |
| 38 @ byte 1832 | REVOKE INSERT, UPDATE, DELETE, TRUNCATE ON TABLE public.profiles FROM service_role |
| 38 @ byte 1910 | GRANT UPDATE (display_name, full_name, organization) ON TABLE public.profiles TO service_role |
| 38 @ byte 1998 | REVOKE ALL PRIVILEGES ON TABLE public.org_members, public.org_teams, public.org_ledger FROM PUBLIC, anon, authenticated |
| 38 @ byte 2098 | REVOKE EXECUTE ON FUNCTION public.credit_breakdown (uuid) FROM PUBLIC, anon, authenticated |
| 38 @ byte 2188 | REVOKE TRUNCATE, REFERENCES, TRIGGER ON TABLE public.consent_records, public.verification_receipts, public.api_keys, public.api_usage, public.pilot_waitlist, public.report_feedback, public.analysis_rate_limits, public.sandbox_keys, public.review_requests, public.health_checks, public.app_settings, public.credit_ledger, public.impact_applications, public.referrals, public.webhooks, public.webhook_deliveries, public.abuse_flags, public.changelog_entries, public.subscriptions, public.org_teams, public.org_members, public.org_ledger, public.credit_allocations, public.credit_draws, public.account_flags, public.admin_assignment_audit FROM PUBLIC, anon, authenticated, service_role |
| 39 @ byte 521 | REVOKE ALL PRIVILEGES ON TABLE public.verification_jobs FROM PUBLIC, anon, authenticated |
| 39 @ byte 592 | GRANT SELECT ON TABLE public.verification_jobs TO service_role |
| 39 @ byte 4485 | REVOKE ALL PRIVILEGES ON FUNCTION public.reserve_verification (uuid, integer, text), public.settle_verified_receipt (), public.confirm_verification (text, text), public.refund_verification (text), public.reconcile_verifications () FROM PUBLIC, anon, authenticated |
| 39 @ byte 4727 | GRANT EXECUTE ON FUNCTION public.reserve_verification (uuid, integer, text), public.confirm_verification (text, text), public.refund_verification (text), public.reconcile_verifications () TO service_role |
| 39 @ byte 4931 | REVOKE INSERT, UPDATE, DELETE, TRUNCATE ON TABLE public.verification_jobs FROM PUBLIC, anon, authenticated, service_role |
| 39 @ byte 5041 | REVOKE EXECUTE ON FUNCTION public.settle_verified_receipt () FROM service_role |
| 39 @ byte 5121 | REVOKE TRUNCATE, REFERENCES, TRIGGER ON TABLE public.verification_jobs FROM PUBLIC, anon, authenticated, service_role |
| 40 @ byte 1584 | REVOKE ALL PRIVILEGES ON TABLE public.agent_conversations, public.agent_runs, public.agent_tool_calls FROM PUBLIC, anon, authenticated |
| 40 @ byte 1699 | GRANT SELECT ON TABLE public.agent_conversations, public.agent_runs, public.agent_tool_calls TO authenticated, service_role |
| 40 @ byte 3798 | REVOKE ALL PRIVILEGES ON FUNCTION public.claim_agent_run (uuid, uuid, uuid, text), public.finish_agent_run (uuid, uuid, text), public.expire_agent_runs () FROM PUBLIC, anon, authenticated |
| 40 @ byte 3965 | GRANT EXECUTE ON FUNCTION public.claim_agent_run (uuid, uuid, uuid, text), public.finish_agent_run (uuid, uuid, text), public.expire_agent_runs () TO service_role |
| 41 @ byte 1497 | REVOKE ALL PRIVILEGES ON TABLE public.agent_messages FROM PUBLIC, anon, authenticated |
| 41 @ byte 1565 | GRANT SELECT ON TABLE public.agent_messages TO authenticated, service_role |
| 41 @ byte 6501 | REVOKE ALL PRIVILEGES ON FUNCTION public.agent_chat (uuid, text, uuid, uuid, text, text, text, uuid) FROM PUBLIC, anon, authenticated |
| 41 @ byte 6615 | GRANT EXECUTE ON FUNCTION public.agent_chat (uuid, text, uuid, uuid, text, text, text, uuid) TO service_role |
| 42 @ byte 2097 | REVOKE ALL PRIVILEGES ON TABLE public.agent_verifications FROM PUBLIC, anon, authenticated |
| 42 @ byte 2170 | GRANT SELECT ON TABLE public.agent_verifications TO service_role |
| 42 @ byte 2627 | REVOKE ALL PRIVILEGES ON TABLE public.agent_refund_events FROM PUBLIC, anon, authenticated |
| 42 @ byte 2700 | GRANT SELECT ON TABLE public.agent_refund_events TO service_role |
| 42 @ byte 8456 | REVOKE ALL PRIVILEGES ON FUNCTION public.agent_verify (uuid, uuid, uuid, text, jsonb), public.recover_agent_verifications (), public.finish_agent_verification (), public.guard_agent_verification () FROM PUBLIC, anon, authenticated |
| 42 @ byte 8664 | GRANT EXECUTE ON FUNCTION public.agent_verify (uuid, uuid, uuid, text, jsonb), public.recover_agent_verifications () TO service_role |
| 42 @ byte 10197 | REVOKE ALL PRIVILEGES ON FUNCTION public.agent_report_ref (uuid, uuid, uuid, uuid) FROM PUBLIC, anon, authenticated |
| 42 @ byte 10297 | GRANT EXECUTE ON FUNCTION public.agent_report_ref (uuid, uuid, uuid, uuid) TO service_role |
| 42 @ byte 10394 | REVOKE EXECUTE ON FUNCTION public.finish_agent_verification (), public.guard_agent_verification () FROM service_role |
| 42 @ byte 10510 | REVOKE TRUNCATE, REFERENCES, TRIGGER ON TABLE public.agent_conversations, public.agent_runs, public.agent_tool_calls, public.agent_messages, public.agent_verifications, public.agent_refund_events FROM PUBLIC, anon, authenticated, service_role |
| 43 @ byte 5989 | REVOKE ALL PRIVILEGES ON TABLE public.mcp_servers, public.mcp_tools, public.mcp_executions, public.mcp_audit FROM PUBLIC, anon, authenticated, service_role |
| 43 @ byte 6123 | REVOKE ALL PRIVILEGES ON FUNCTION public.mcp_actor (uuid, uuid, uuid), public.mcp_cleanup (), public.mcp_record () FROM PUBLIC, anon, authenticated, service_role |
| 43 @ byte 6302 | GRANT USAGE ON SCHEMA public TO verifai_gateway |
| 43 @ byte 6351 | GRANT SELECT ON TABLE public.mcp_servers, public.mcp_tools, public.mcp_executions TO verifai_gateway |
| 43 @ byte 6445 | GRANT INSERT (target, name, description, endpoint, identity, auth), UPDATE (name, description, approval, status, generation, retry_at, protocol, version, latency_ms, last_connection, last_health, failures, last_failure) ON TABLE public.mcp_servers TO verifai_gateway |
| 43 @ byte 6687 | GRANT INSERT (server_id, name, alias, definition, schema_hash), UPDATE (present, definition, schema_hash, enabled, revision, effects, permission, timeout_ms, per_minute) ON TABLE public.mcp_tools TO verifai_gateway |
| 43 @ byte 6882 | GRANT INSERT (user_id, conversation_id, run_id, server_id, tool, revision, digest, sealed, input_bytes, locale), UPDATE (state, error_code, sealed, decision, finished_at, started_at, approved_at, approval_id, duration_ms, output_bytes) ON TABLE public.mcp_executions TO verifai_gateway |
| 43 @ byte 7142 | GRANT SELECT ON TABLE public.mcp_audit TO verifai_gateway |
| 43 @ byte 7195 | GRANT EXECUTE ON FUNCTION public.mcp_actor (uuid, uuid, uuid), public.mcp_cleanup () TO verifai_gateway |
| 43 @ byte 8166 | REVOKE ALL PRIVILEGES ON TABLE public.mcp_servers, public.mcp_tools, public.mcp_executions, public.mcp_audit FROM verifai_audit |
| 43 @ byte 8276 | REVOKE TRUNCATE, REFERENCES, TRIGGER ON TABLE public.mcp_servers, public.mcp_tools, public.mcp_executions, public.mcp_audit FROM PUBLIC, anon, authenticated, service_role |

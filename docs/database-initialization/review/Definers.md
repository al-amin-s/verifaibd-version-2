# Effective EXECUTE • local PostgreSQL 17.10

Probed anon, authenticated, verifai_audit, service_role and verifai_gateway. Owner implicit.

| Function | Owner | Fixed path | Effective callers among probes |
|---|---|---|---|
| agent_chat(uuid,text,uuid,uuid,text,text,text,uuid) | postgres | search_path=pg_catalog, pg_temp | service_role |
| agent_report_ref(uuid,uuid,uuid,uuid) | postgres | search_path=pg_catalog, pg_temp | service_role |
| agent_verify(uuid,uuid,uuid,text,jsonb) | postgres | search_path=pg_catalog, pg_temp | service_role |
| claim_agent_run(uuid,uuid,uuid,text) | postgres | search_path=pg_catalog, pg_temp | service_role |
| confirm_verification(text,text) | postgres | search_path=pg_catalog, pg_temp | service_role |
| consume_credits(text,text) | postgres | search_path=pg_catalog, pg_temp | None |
| credit_balance(uuid) | postgres | search_path=pg_catalog, pg_temp | service_role |
| credit_breakdown(uuid) | postgres | search_path=pg_catalog, pg_temp | service_role |
| credit_ledger_allocate() | postgres | search_path=pg_catalog, pg_temp | None |
| expire_agent_runs() | postgres | search_path=pg_catalog, pg_temp | service_role |
| finish_agent_run(uuid,uuid,text) | postgres | search_path=pg_catalog, pg_temp | service_role |
| finish_agent_verification() | postgres | search_path=pg_catalog, pg_temp | None |
| grant_credits(uuid,integer,text,text,text) | postgres | search_path=pg_catalog, pg_temp | service_role |
| grant_credits_src(uuid,integer,text,text,text,text,timestamp with time zone) | postgres | search_path=pg_catalog, pg_temp | service_role |
| handle_new_user() | postgres | search_path=pg_catalog, pg_temp | None |
| increment_community_support(uuid) | postgres | search_path=pg_catalog, pg_temp | anon, authenticated, service_role |
| is_admin(uuid) | postgres | search_path=pg_catalog, pg_temp | anon, authenticated, service_role |
| mcp_actor(uuid,uuid,uuid) | postgres | search_path=pg_catalog, pg_temp | verifai_gateway |
| mcp_cleanup() | postgres | search_path=pg_catalog, pg_temp | verifai_gateway |
| mcp_record() | postgres | search_path=pg_catalog, pg_temp | None |
| org_balance(uuid) | postgres | search_path=pg_catalog, pg_temp | service_role |
| org_fund(uuid,uuid,integer,text) | postgres | search_path=pg_catalog, pg_temp | service_role |
| org_grant(uuid,uuid,uuid,integer,text,text) | postgres | search_path=pg_catalog, pg_temp | service_role |
| org_purchase(uuid,uuid,integer,text) | postgres | search_path=pg_catalog, pg_temp | service_role |
| prevent_community_post_tampering() | postgres | search_path=pg_catalog, pg_temp | None |
| reconcile_verifications() | postgres | search_path=pg_catalog, pg_temp | service_role |
| recover_agent_verifications() | postgres | search_path=pg_catalog, pg_temp | service_role |
| refund_credits(text) | postgres | search_path=pg_catalog, pg_temp | None |
| refund_verification(text) | postgres | search_path=pg_catalog, pg_temp | service_role |
| reserve_credits(uuid,integer,text) | postgres | search_path=pg_catalog, pg_temp | None |
| reserve_verification(uuid,integer,text) | postgres | search_path=pg_catalog, pg_temp | service_role |
| settle_verified_receipt() | postgres | search_path=pg_catalog, pg_temp | None |

# VerifAI runtime and deployment review

## Credentials and routing

Use isolated preview settings. Never upload .env files or copy private variables into VITE_* bindings. The local template is a list of names. Staged removals of the previous files leave their history intact. Rotate previously disclosed credentials before use. Run a secret scan on the proposed commit and history before publication.

| Boundary | Inputs and checks |
|---|---|
| Browser | VITE_SUPABASE_URL=https://sikrksokimfhnocfamqe.supabase.co, VITE_SUPABASE_PUBLISHABLE_KEY from this project, optional VITE_SUPABASE_PROJECT_ID=sikrksokimfhnocfamqe. VITE_PAYMENTS_CLIENT_TOKEN must match the intended Paddle environment. Public values are embedded at build time. |
| SSR and API | SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY must match the browser. Set SUPABASE_SECRET_KEY server-side or the legacy SUPABASE_SERVICE_ROLE_KEY fallback. Set RECEIPT_SIGNING_SEED per receipts.server.ts and retain RECEIPT_PREVIOUS_PUBLIC_KEYS across rotations. Confirm actual signing, JWKS and historical verification before traffic. |
| Detection and chat | HF_API_TOKEN if required by the configured Space. HF_TOKEN is its fallback. LOVABLE_API_KEY is required for gateway-based AI and Paddle operations. VERIFAI_CHAT_MODEL and VERIFAI_EXPLANATION_MODEL are optional overrides. Do not send customer files to unreviewed providers. |
| Payments | PADDLE_SANDBOX_API_KEY and PAYMENTS_SANDBOX_WEBHOOK_SECRET belong in sandbox only. PADDLE_LIVE_API_KEY and PAYMENTS_LIVE_WEBHOOK_SECRET belong in approved live settings only. Never attach sandbox webhooks to a live ledger. Use /api/public/payments/webhook with env=sandbox or env=live and verify the matching signature. |
| Agent and MCP | Leave VERIFAI_AGENT_ENABLED and VERIFAI_MCP_ENABLED false. Only after approval configure MCP_GATEWAY_URL and MCP_GATEWAY_SECRET. The separate Node 24 gateway needs matching secret, MCP_DATABASE_URL for a restricted gateway login, MCP_DB_CA, MCP_SEAL_KEY and reviewed MCP_TARGETS_JSON. See production-mcp.md for TLS and target validation. No approved external target. |
| Operations | Keep SUPABASE_AUDIT_DATABASE_URL, SUPABASE_ACCESS_TOKEN, SUPABASE_DB_PASSWORD and LOVABLE_DB_MIGRATION_URL outside browser, app runtime and preview builds. No database connection is needed for offline fixture tests. |

## Build and release gates

1. Install locked dependencies for the app and mcp separately. Use Node 24. Run npm test, npm run typecheck, npm run lint and npm run build at the root and npm test in mcp. Default local production output uses Nitro cloudflare-module. A Vercel candidate can be evaluated locally with NITRO_PRESET=vercel npm run build. Inspect .vercel/output/config.json and the SSR function. Do not serve only the static directory. No Vercel project linkage or deployment is performed by this command.
2. Before a future push, check GitHub-triggered Supabase and Vercel automation, target branch, environment scopes, auth redirects, CORS, signing keys, network restrictions, scheduler, gateway TLS and provider quotas. Keep traffic closed until the approved database sequence passes. Never run schema or billing operations during build.
3. [Vercel request limits](https://vercel.com/docs/functions/limitations) currently allow 4.5 MB by default and 20 MiB in the larger-body beta. Neither covers the full 25 MiB file plus multipart overhead. Route large uploads to a separately approved streaming ingress with TLS, the same auth, consent, quota and settlement controls, and bounded transient processing. Include web, extension, API and agent quote/approve flows. No persistent evidence storage. Do not advertise full upload support on Vercel until verified.
4. Test real preview login, cross-account isolation, streaming and cancellation, cold starts, timeouts, callback retries, PDF and receipt verification. Check 30-second boundary files, request size limits, MIME checks, provider outages and refunds. No production flag changes or public rollout follow automatically.

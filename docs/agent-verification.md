# Agent verification operations

Phase 3 extends [chat](agent-chat.md) and the [foundation](agent-foundation.md). The Phase 2 local-preview description now applies only until a user chooses to upload for a quote. Keep VERIFAI_AGENT_ENABLED unset by default.

## Staging checklist

1. Apply the foundation and chat migrations in order to an isolated staging database, then apply 20261212000400_agent_verification.sql. Refresh PostgREST's schema cache. Verify service-role RPC grants and check that ordinary users cannot write execution state.
2. Configure the existing Supabase server credentials, RECEIPT_SIGNING_SEED and LOVABLE_API_KEY. Keep the existing detector configuration. Optionally supply RECEIPT_PREVIOUS_PUBLIC_KEYS as a JSON array of historical public JWKs with kid and x. The server publishes only public fields. Keep old public keys across rotations. Confirm the existing well-known key endpoint resolves every historical kid before rotating.
3. Schedule the following service-role commands every five minutes, in order, in addition to existing maintenance. No scheduler is installed by this change.

```sql
select public.recover_agent_verifications();
select public.reconcile_verifications();
select public.expire_agent_runs();
```

4. Alert on refund_pending and processing older than an hour. Inspect agent_refund_events, verification_jobs and the matching credit ledger by reservation. Fix the underlying database issue and rerun recovery. Never manually retry inference to settle a job. The claim and payment functions lock state in PostgreSQL. Failed refunds retain an audit row. Late settlement of refunded work is rejected.
5. Enable the flag only in staging after review. Use two test accounts, test credits and approved synthetic media to check actual provider latency, multilingual tool selection, insufficient funds, duplicate submission, interruption and report access. Verify the Cloudflare request, memory, bundle size and CPU limits on the chosen plan. Disable the flag to stop new requests. Keep recovery scheduled.

## Request and trust boundaries

The chat provider gets recent text and optionally the local attachment kind. It can propose a registry operation. A strict schema excludes owner, price, approval and balance fields. A proposal is attached to its authenticated chat run. POST /api/agent/verification requires a bearer session, conversation UUID, proposal UUID and action. The server looks up the original proposal with both owner and conversation predicates. The browser never gets service-role credentials.

Read actions are read, verify and explain. History uses zero-based page numbers, at most ten rows per page. Opening a result binds a report reference. Follow-ups resolve an explicit owned report or the previous report in conversation order, otherwise the latest owned receipt at message time. Deleted and inaccessible targets do not return data. Phase 3 report links require owner authentication. Legacy public receipt links retain their established sharing semantics. PDF creation uses the shared browser renderer. The signed payload covers ID, media digest, verdict, score, model, creation time and key ID. Timing, signals, derived real probability and model explanations are outside the signature. A signature authenticates the record, not media truth. Unavailable signals and independent confidence values are omitted.

For quote and approve, the browser posts a raw video with its MIME type and length. The server parses tracks, codec, dimensions, packets and duration using MediaBunny, then applies getPricing and the existing quote engine. This checks container structure, not full decodability. Unsupported, empty, oversized or overlong clips fail before billing. The browser converts supported stills using imageToClip. Original SHA-256 stays local. Video pricing and the receipt use the actual generated WebM. A reload discards local bytes. Reattach the exact clip or request a new quote if regeneration changes the digest.

The quote upload stays in request memory. No upload queue, object storage, original filenames, thumbnails or raw frames are added to agent persistence. On approval, only a generically named clip goes to the configured Hugging Face Space. Its public configuration advertises analyze with a file and crop checkbox. No confirmed remote deletion or retention guarantee was found. A model explanation uses only the verdict, score and available signal values. Treat generated wording as advisory.

## Lifecycle

- Initial validation is stateless. The first valid quote creates awaiting_approval tied to the Phase 1 run, owner, conversation and proposal. Quotes expire after ten minutes. Cancel ends an unclaimed quote without spending. For a new quote, send a fresh request.
- Explicit consent and approval resend the file. The server repeats validation, pricing and wallet checks. The database checks quote ID, digest, MIME, cost, expiry and owner, records consent and reserves credits atomically. Admin exemptions follow the existing unlimited policy. One claimant transitions to processing. Replays read state. Same-account duplicate hashes are blocked while running and for five minutes after success.
- The approved request invokes the existing detector once. The agent disables retries of the inference POST. Signing and verification happen before receipt insertion. The Phase 1 receipt trigger consumes the reservation and validates the ledger. The Phase 3 trigger matches consent, hash, owner and reservation and marks completed in that transaction. Explanation failure cannot reverse settlement.
- Processing cannot be cancelled safely at the Space. Refresh status after a disconnect. No worker attempts to reconstruct media or resubmit inference. Failure becomes refunded, refund_pending or failed for unmetered work. Stalled work is reconciled after one hour. Terminal execution metadata follows conversation deletion. Active reservations block deletion. Existing receipts, consent and accounting records have separate lifetimes.

## Local checks

Run npm test, npm test --prefix mcp, npm run typecheck and npm run build. Follow the foundation PGlite instructions for tests/phase1-db.mjs, which now also tests Phase 3. The tiny synthetic files under tests/media are solid colors generated with ffmpeg. Tests simulate provider responses and never require real billing.

# VerifAI chat

## Staging setup

1. Follow [the foundation checklist](agent-foundation.md) including migration 20261212000200 and scheduled recovery with `public.expire_agent_runs()`. Keep the agent disabled during setup.
2. Apply `supabase/migrations/20261212000300_agent_chat.sql` in staging. Check that authenticated clients cannot invoke the service-only chat function. Test ownership with two accounts.
3. Configure the existing Supabase server credentials and server-only `LOVABLE_API_KEY`. Choose a streaming model with tool calling via `VERIFAI_CHAT_MODEL`. The fallback is `VERIFAI_EXPLANATION_MODEL`, then `google/gemini-2.5-flash`. Enable with `VERIFAI_AGENT_ENABLED=true` only in the reviewed environment. Unset the flag to disable requests.
4. Open /agent, send one message in each supported language, then reload /agent/$conversationId. Check manual language selection, cancellation, a permitted receipt request, denied admin access and deletion. Verify the wallet is unchanged. Compare the browser network payload with and without a preview.

## API and behavior

The server verifies the Supabase bearer token and derives the owner. Under /api/agent, GET conversations lists threads and POST conversations creates one or updates language with `update: true`. GET and DELETE conversations/:id read and delete a thread. POST chat streams server-sent events and POST cancel stops a run from committing an answer. Cancellation may reach a remote provider after generation has begun.

Automatic language selection uses Bengali script and romanized Bengali cues, falling back to English. Use the thread selector for ambiguous messages. Model adherence is best effort. A turn accepts up to 4,000 characters and generation has a 45-second deadline. Regeneration creates another turn. Interrupted turns can retain the user's message. The ten-run minute limit counts retained runs, so deletion can reduce the count. Use an independent gateway quota before public rollout.

Tool proposals require a click and a separate Phase 1 authorization check at /api/agent-tool. Only receipt summaries and admin health counts are offered. Chat does not spend verification credits or run media analysis.

## Data retention

Conversation text, language, run metadata and proposals persist until thread or account deletion. Thread deletion cascades through associated runs, messages and tool call records. Existing receipts and wallet records remain separate. Tool cards reload status. The chat transcript does not store the full tool response.

The model gateway receives a system prompt and up to 12 recent text messages from this thread including the current turn. Provider retention depends on the gateway and model operator. Avoid pasting credentials or sensitive data. Pattern filters cannot identify every secret.

Image and video previews use temporary browser object URLs. Chat does not upload attachments or send filenames, bytes or preview URLs to the model. Selecting a file does not start verification.

# VerifAI MCP

Use a tool-calling assistant with a local stdio MCP client. The client supplies the language model and manages user approval. No separate LLM key is needed here. The existing website remains unchanged.

## Setup

1. Deploy the accompanying VerifAI API changes to your trusted HTTPS origin. Both analysis routes now return a proof containing the original signed payload and signature. Multipart quote_only=true returns a credit quote before inference or billing. A quote consumes API rate quota.
2. With Node 24, run `npm ci --prefix mcp` and `npm test --prefix mcp` from the repository root.
3. Configure the client using absolute paths. For receipt verification alone, omit everything except VERIFAI_ORIGIN from env. For analysis, provide your account key through the client's secret manager or private local environment. Never commit it.

```json
{
  "mcpServers": {
    "verifai": {
      "command": "node",
      "args": ["/absolute/path/verifaibd/mcp/server.mjs"],
      "env": {
        "VERIFAI_ORIGIN": "https://your-verifai.example",
        "VERIFAI_API_KEY": "REPLACE_PRIVATELY",
        "VERIFAI_VIDEO": "/absolute/path/clip.mp4",
        "VERIFAI_MAX_CREDITS": "2"
      }
    }
  }
}
```

4. Enable manual tool approval in the client. Invoke the investigate prompt with language bn or en. Alternatively ask “Quote the configured video, wait for my approval, then verify the signed analysis and explain in Bangla.” For a previous report, supply only the API proof object to verify_receipt.

## Privacy and cost

The configured origin receives the API key and video. Only use a trusted deployment. Both quote and analysis send the video, with a generic filename. Select a stable, authorized MP4, MOV or WebM within the app limits. The server writes no media to disk. Your original stays on your device. The assistant sees hashes and receipt metadata, which its provider may retain.

A missing budget disables analysis. Setting zero permits only free analysis. The quote, hash and cap must match before upload. Each server process permits one analysis attempt. Restarting starts a fresh allowance. Approval prompts depend on the host, so disable automatic tool approval. If a timeout or verification failure follows upload, check your account before restarting. A signature proves who signed the result. It cannot establish that media is true, or that a receipt is still published. Key rotation can prevent verification of old proofs.

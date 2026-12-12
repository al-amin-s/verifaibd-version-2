import { createFileRoute } from "@tanstack/react-router";
import { mcpApi } from "@/agent/mcp.server";
export const Route = createFileRoute("/api/agent/mcp-admin")({
  staticData: { sitemap: false },
  server: { handlers: { POST: ({ request }) => mcpApi(request, true) } },
});

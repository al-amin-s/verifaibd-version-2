import { createFileRoute } from "@tanstack/react-router";
import { handleAgentTool } from "@/agent/handler.server";

export const Route = createFileRoute("/api/agent-tool")({
  staticData: { sitemap: false },
  server: { handlers: { POST: ({ request }) => handleAgentTool(request) } },
});

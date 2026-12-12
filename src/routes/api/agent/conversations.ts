import { createFileRoute } from "@tanstack/react-router";
import { chatApi } from "@/agent/chat.server";
export const Route = createFileRoute("/api/agent/conversations")({
  staticData: { sitemap: false },
  server: {
    handlers: {
      GET: ({ request }) => chatApi(request, "list"),
      POST: ({ request }) => chatApi(request, "create"),
    },
  },
});

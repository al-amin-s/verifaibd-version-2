import { createFileRoute } from "@tanstack/react-router";
import { chatApi } from "@/agent/chat.server";
export const Route = createFileRoute("/api/agent/conversations/$id")({
  staticData: { sitemap: false },
  server: {
    handlers: {
      GET: ({ request, params }) => chatApi(request, "get", params.id),
      DELETE: ({ request, params }) => chatApi(request, "delete", params.id),
    },
  },
});

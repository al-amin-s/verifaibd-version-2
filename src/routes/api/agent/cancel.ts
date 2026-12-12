import { createFileRoute } from "@tanstack/react-router";
import { chatApi } from "@/agent/chat.server";
export const Route = createFileRoute("/api/agent/cancel")({
  staticData: { sitemap: false },
  server: { handlers: { POST: ({ request }) => chatApi(request, "cancel") } },
});

import { createFileRoute } from "@tanstack/react-router";
export const Route = createFileRoute("/agent/$conversationId")({
  staticData: { sitemap: false },
  component: () => null,
});

import { createFileRoute } from "@tanstack/react-router";
import { verificationApi } from "@/agent/verification.server";
export const Route = createFileRoute("/api/agent/verification")({
  staticData: { sitemap: false },
  server: { handlers: { POST: ({ request }) => verificationApi(request) } },
});

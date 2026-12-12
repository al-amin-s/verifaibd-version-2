import { createFileRoute } from "@tanstack/react-router";
import { AgentChat } from "@/components/agent/AgentChat";
export const Route = createFileRoute("/agent")({
  staticData: { sitemap: false },
  head: () => ({
    meta: [{ title: "Assistant · VerifAI Bangladesh" }, { name: "robots", content: "noindex" }],
  }),
  component: AgentChat,
});

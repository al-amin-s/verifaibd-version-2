import { definitions } from "./verification";
import { z } from "zod";
import { events, proposal } from "./chat";
import type { Provider, ToolRequest } from "./provider.server";

const tools = [
  ...definitions,
  {
    name: "receipt_summary",
    description: "Propose reading the user's receipt fields",
    parameters: {
      type: "object",
      properties: { id: { type: "string", format: "uuid" } },
      required: ["id"],
      additionalProperties: false,
    },
  },
  {
    name: "admin_health_count",
    description: "Propose an administrator health count",
    parameters: { type: "object", properties: {}, additionalProperties: false },
  },
].map((fn) => ({ type: "function", function: fn }));
const part = z.object({
  choices: z
    .array(
      z.object({
        finish_reason: z.string().nullish(),
        delta: z.object({
          content: z.string().nullish(),
          tool_calls: z
            .array(
              z.object({
                index: z.literal(0),
                function: z
                  .object({ name: z.string().optional(), arguments: z.string().optional() })
                  .optional(),
              }),
            )
            .max(1)
            .nullish(),
        }),
      }),
    )
    .max(1),
});
export function chatGateway(
  key: string,
  model = process.env.VERIFAI_CHAT_MODEL ||
    process.env.VERIFAI_EXPLANATION_MODEL ||
    "google/gemini-2.5-flash",
): Provider {
  const stream: NonNullable<Provider["stream"]> = async function* ({
    prompt,
    history,
    signal,
    remote = [],
  }) {
    const response = await fetch("https://ai.gateway.lovable.dev/v1/chat/completions", {
      method: "POST",
      signal,
      headers: { Authorization: "Bearer " + key, "Content-Type": "application/json" },
      body: JSON.stringify({
        model,
        stream: true,
        max_tokens: 1800,
        messages: [{ role: "system", content: prompt }, ...(history ?? [])],
        tools: [
          ...tools,
          ...remote.map(({ name, description, parameters }) => ({
            type: "function",
            function: { name, description, parameters },
          })),
        ],
        tool_choice: "auto",
      }),
    });
    if (response.status === 429) throw Error("RATE_LIMIT");
    if (!response.ok || !response.body) throw Error("UNAVAILABLE");
    let output = "",
      name = "",
      args = "",
      finished = false;
    for await (const data of events(response.body, signal)) {
      if (data === "[DONE]") break;
      const choice = part.parse(JSON.parse(data)).choices[0];
      if (!choice) continue;
      const delta = choice.delta;
      if (delta.content) {
        output += delta.content;
        if (output.length > 12000) throw Error("MALFORMED");
        yield { delta: delta.content };
      }
      const fn = delta.tool_calls?.[0]?.function;
      if (fn) {
        name += fn.name ?? "";
        args += fn.arguments ?? "";
        if (args.length > 4096 || name.length > 64) throw Error("MALFORMED");
      }
      if (choice.finish_reason) {
        if (!["stop", "tool_calls"].includes(choice.finish_reason)) throw Error("MALFORMED");
        finished = true;
      }
    }
    if (!finished || (!output.trim() && !name)) throw Error("MALFORMED");
    const calls: ToolRequest[] = [];
    if (name)
      calls.push({
        id: crypto.randomUUID(),
        ...(remote.some((t) => t.name === name)
          ? { name, arguments: z.record(z.unknown()).parse(JSON.parse(args || "{}")) }
          : proposal.parse({ name, arguments: JSON.parse(args || "{}") })),
      });
    yield { final: { output, calls } };
  };
  return {
    stream,
    async complete(input) {
      for await (const event of stream(input)) if ("final" in event) return event.final;
      throw Error("MALFORMED");
    },
  };
}

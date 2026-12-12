import { z } from "zod";

export type ToolRequest = { id: string; name: string; arguments: unknown };
export type ToolResponse = { id: string; status: "ok" | "error"; result: unknown };
export type ModelRequest = {
  prompt: string;
  remote?: import("./mcp.server").RemoteDefinition[];
  history?: { role: "assistant" | "user"; content: string }[];
  results?: ToolResponse[];
  signal: AbortSignal;
};
export type ModelReply = { output: unknown; calls?: ToolRequest[] };
export interface Provider {
  complete(request: ModelRequest): Promise<ModelReply>;
  stream?(request: ModelRequest): AsyncIterable<{ delta: string } | { final: ModelReply }>;
}

// Abort cooperative work and stop waiting even if an adapter ignores cancellation.
export async function bounded<T>(
  ms: number,
  parent: AbortSignal | undefined,
  run: (signal: AbortSignal) => Promise<T>,
) {
  const controller = new AbortController();
  const cancel = () => controller.abort(new Error("CANCELLED"));
  if (parent?.aborted) cancel();
  parent?.addEventListener("abort", cancel, { once: true });
  const timer = setTimeout(() => controller.abort(new Error("TIMEOUT")), ms);
  const signal = controller.signal;
  try {
    signal.throwIfAborted();
    const interrupted = new Promise<never>((_, reject) =>
      signal.addEventListener("abort", () => reject(signal.reason), { once: true }),
    );
    return await Promise.race([interrupted, run(signal)]);
  } finally {
    clearTimeout(timer);
    parent?.removeEventListener("abort", cancel);
  }
}

const calls = z
  .array(
    z
      .object({
        id: z.string().min(1).max(128),
        name: z.string().regex(/^[a-z][a-z0-9_]{0,63}$/),
        arguments: z.unknown(),
      })
      .strict(),
  )
  .max(8);

export async function structured<T>(
  provider: Provider,
  request: Omit<ModelRequest, "signal">,
  schema: z.ZodType<T>,
  signal?: AbortSignal,
  timeout = 20000,
) {
  return bounded(Math.min(timeout, 60000), signal, async (signal) => {
    try {
      const reply = await provider.complete({ ...request, signal });
      return { output: schema.parse(reply.output), calls: calls.parse(reply.calls ?? []) };
    } catch {
      throw new Error("PROVIDER_FAILURE");
    }
  });
}

// Explanation-only adapter. Future providers may implement native tool turns and streaming.
export function explanationGateway(
  key: string,
  model = process.env.VERIFAI_EXPLANATION_MODEL || "google/gemini-2.5-flash",
): Provider {
  return {
    async complete({ prompt, signal, results }) {
      if (results?.length) throw new Error("UNSUPPORTED_TURN");
      const response = await fetch("https://ai.gateway.lovable.dev/v1/chat/completions", {
        method: "POST",
        signal,
        headers: { Authorization: "Bearer " + key, "Content-Type": "application/json" },
        body: JSON.stringify({
          model,
          messages: [{ role: "user", content: prompt }],
          response_format: { type: "json_object" },
        }),
      });
      if (!response.ok) throw new Error("GATEWAY_FAILURE");
      const content = (await response.json()).choices?.[0]?.message?.content;
      return { output: typeof content === "string" ? JSON.parse(content) : content };
    },
  };
}

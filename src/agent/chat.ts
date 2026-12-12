import { invocation } from "./verification";
import { z } from "zod";
export const language = z.enum(["auto", "en", "bn", "banglish"]);
export type Language = z.infer<typeof language>;
export function detect(text: string, preference: Language) {
  if (preference !== "auto") return preference;
  if (/[\u0980-\u09ff]/.test(text)) return "bn";
  return /\b(ami|amake|amar|apni|ei|eita|eta|ki|kivabe|kibhabe|kina|koro|kore|bolo|bujhao|bujhiye|ache|kemon|hobe|korbo|ta|dekhun|din|chai|kon|koto|korte|korun|jante|bolen|koren|bujhaiya|daw|dao)\b/i.test(
    text,
  )
    ? "banglish"
    : "en";
}
export const cleanText = z
  .string()
  .trim()
  .min(1)
  .max(12000)
  .refine(
    (v) =>
      !v.includes(String.fromCharCode(0)) &&
      !/(data:\S*,|[a-z0-9+/=_-]{160,}|-----BEGIN .*PRIVATE KEY|\bBearer\s+\S{8,})/i.test(v),
  );
const legacy = z.discriminatedUnion("name", [
  z
    .object({
      name: z.literal("receipt_summary"),
      arguments: z.object({ id: z.string().uuid() }).strict(),
    })
    .strict(),
  z.object({ name: z.literal("admin_health_count"), arguments: z.object({}).strict() }).strict(),
]);
export const proposal = legacy.or(invocation);
export type Proposal = z.infer<typeof proposal>;
export type Conversation = {
  id: string;
  title: string | null;
  language: Language;
  updated_at: string;
};
export type Message = {
  role: "user" | "assistant";
  content: string;
  runId: string;
  time: string;
  status?: string;
  tool?: string | null;
  toolRunId?: string | null;
  toolStatus?: string | null;
  receiptId?: string | null;
};
export type Turn = {
  conversationId: string;
  runId: string;
  language: Language;
  message: string;
  attachmentKind?: "image" | "video";
};
export function chatPrompt(mode: Language) {
  const style =
    mode === "bn"
      ? "Bangla in Bengali script"
      : mode === "banglish"
        ? "Banglish (conversational Romanized Bangla mixed with English, Latin script)"
        : "English";
  return (
    "You are VerifAI Bangladesh, a media literacy assistant. Answer in " +
    style +
    ". Use concise Markdown. Preserve identifiers, hashes, receipt IDs, numbers and percentages exactly. UNCERTAIN means inconclusive (অনিশ্চিত). Never infer a verdict or invent evidence. You have no media access. Use exactly one matching tool proposal for verification requests and contextual follow-ups. For analysis always propose analyze_media even if the file is missing. The UI collects uploads separately. Omit id to use the current report. Never guess IDs. Use list_analysis_history for previous analyses. Use language for explicit explanation style. Never present tool results yourself. Do not claim verification, execution or payment. Only propose a receipt lookup when the user explicitly requests their own receipt with its UUID. Propose admin counts only when explicitly requested. Never request credentials."
  );
}
// Both provider and application streams use single-event SSE records.
export async function* events(stream: ReadableStream<Uint8Array>, signal: AbortSignal) {
  const reader = stream.getReader(),
    decoder = new TextDecoder();
  const abort = () => {
    void reader.cancel().catch(() => {});
  };
  signal.addEventListener("abort", abort, { once: true });
  let buffer = "";
  try {
    while (true) {
      signal.throwIfAborted();
      const { value, done } = await reader.read();
      signal.throwIfAborted();
      if (done) break;
      buffer += decoder.decode(value, { stream: true });
      if (buffer.length > 128000) throw Error("MALFORMED");
      const chunks = buffer.split(/\r?\n\r?\n/);
      buffer = chunks.pop()!;
      for (const chunk of chunks) {
        const data = chunk
          .split(/\r?\n/)
          .filter((s) => s.startsWith("data:"))
          .map((s) => s.slice(5).trimStart())
          .join("\n");
        if (data) yield data;
      }
    }
  } finally {
    signal.removeEventListener("abort", abort);
    abort();
    reader.releaseLock();
  }
}

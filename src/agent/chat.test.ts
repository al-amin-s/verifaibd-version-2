import { it, describe, expect, vi, afterEach, beforeEach } from "vitest";
import { createElement } from "react";
import { renderToStaticMarkup } from "react-dom/server";
import { chatApi, type Store } from "./chat.server";
import { chatGateway } from "./chat-provider.server";
import { chatPrompt, detect, events, cleanText } from "./chat";
import { attachmentError } from "../components/agent/client";
import { CreditBalance } from "../components/agent/ConversationSidebar";
import { ToolExecutionCard, EvidenceCard } from "../components/agent/ToolExecutionCard";
import type { Provider } from "./provider.server";
vi.mock("@/lib/pricing.functions", () => ({ getWallet: vi.fn() }));
vi.mock("@/integrations/supabase/client", () => ({ supabase: {} }));
const conversationId = crypto.randomUUID(),
  runId = crypto.randomUUID();
const turn = {
  conversationId,
  runId,
  message: "ei video ta fake kina check kore bolo",
  language: "auto",
};
function post(input: unknown = turn, token = "fixture", signal?: AbortSignal) {
  return new Request("https://example.invalid/api/agent/chat", {
    method: "POST",
    signal,
    headers: { authorization: token ? "Bearer " + token : "", "content-type": "application/json" },
    body: JSON.stringify(input),
  });
}
const store = vi.fn<Store>(async () => ({ history: [{ role: "user", content: turn.message }] }));
const auth = async () => store;
const fake: Provider = {
  complete: async () => ({ output: "done" }),
  async *stream({ prompt }) {
    expect(prompt).toContain("Romanized Bangla");
    yield { delta: "Hello " };
    yield { delta: "বাংলা" };
    yield { final: { output: "Hello বাংলা" } };
  },
};
beforeEach(() => {
  vi.stubEnv("VERIFAI_AGENT_ENABLED", "true");
  vi.stubEnv("LOVABLE_API_KEY", "fixture");
  store.mockClear();
});
afterEach(() => {
  vi.unstubAllEnvs();
  vi.unstubAllGlobals();
  vi.useRealTimers();
});
describe("chat languages and isolation", () => {
  it.each([
    ["এই ভিডিওটা ডিপফেক কিনা পরীক্ষা করো।", "bn"],
    ["Analyze this video and explain the result.", "en"],
    [turn.message, "banglish"],
  ])("detects %s", (input, expected) => expect(detect(input, "auto")).toBe(expected));
  it("respects overrides and retains the uncertainty contract", () => {
    expect(detect("hello", "bn")).toBe("bn");
    expect(chatPrompt("en")).toContain("UNCERTAIN");
    expect(chatPrompt("bn")).toContain("Bengali script");
    expect(chatPrompt("banglish")).toContain("hashes");
  });
  it("rejects disabled and anonymous requests", async () => {
    expect((await chatApi(post(turn, ""), "chat", undefined, auth)).status).toBe(401);
    vi.stubEnv("VERIFAI_AGENT_ENABLED", "false");
    expect((await chatApi(post(), "list", undefined, auth)).status).toBe(503);
    expect(store).not.toHaveBeenCalled();
  });
  it("rejects owner, binary attachment and credential injection before storage", async () => {
    for (const input of [
      { ...turn, user_id: runId },
      { ...turn, file: "video" },
      { ...turn, message: "data:video/mp4;base64,MEDIA" },
      { ...turn, message: "Bearer 1234567890" },
    ]) {
      expect((await chatApi(post(input), "chat", undefined, auth)).status).toBe(400);
    }
    expect(store).not.toHaveBeenCalled();
    expect(cleanText.safeParse("a".repeat(64)).success).toBe(true);
  });
  it("returns owner-scoped not found and duplicate statuses", async () => {
    store.mockRejectedValueOnce(Error("NOT_FOUND")).mockRejectedValueOnce(Error("DUPLICATE"));
    expect((await chatApi(post(), "get", conversationId, auth)).status).toBe(404);
    expect((await chatApi(post(), "chat", undefined, auth)).status).toBe(409);
  });
  it("updates preferences without sending a message", async () => {
    await chatApi(
      post({ update: true, id: conversationId, language: "bn" }),
      "create",
      undefined,
      auth,
    );
    expect(store).toHaveBeenCalledWith({
      _action: "preference",
      _conversation: conversationId,
      _language: "bn",
    });
  });
});
describe("SSE lifecycle", () => {
  it("associates a user message with the run and commits only the complete reply", async () => {
    const r = await chatApi(post(), "chat", undefined, auth, () => fake);
    const data = [];
    for await (const s of events(r.body!, new AbortController().signal)) data.push(JSON.parse(s));
    expect(data).toMatchObject([
      { delta: "Hello " },
      { delta: "বাংলা" },
      { done: true, content: "Hello বাংলা" },
    ]);
    expect(store.mock.calls.map(([v]) => v)).toMatchObject([
      { _action: "begin", _run: runId, _conversation: conversationId, _content: turn.message },
      { _action: "succeeded", _run: runId, _content: "Hello বাংলা" },
    ]);
  });
  it("marks a disconnected stream cancelled", async () => {
    const c = new AbortController();
    const r = await chatApi(post(turn, "fixture", c.signal), "chat", undefined, auth, () => ({
      ...fake,
      async *stream({ signal }) {
        yield { delta: "partial" };
        await new Promise((resolve) => signal.addEventListener("abort", resolve));
      },
    }));
    const reader = r.body!.getReader();
    await reader.read();
    c.abort();
    await reader.read();
    expect(store.mock.calls.map(([v]) => v._action)).toEqual(["begin", "cancelled"]);
  });
  it("binds cancellation to the active user, conversation and run", async () => {
    await chatApi(post({ conversationId, runId }), "cancel", undefined, auth);
    expect(store).toHaveBeenCalledWith({
      _action: "cancelled",
      _run: runId,
      _conversation: conversationId,
    });
  });
  it("recovers on timeout", async () => {
    vi.useFakeTimers();
    const r = await chatApi(post(), "chat", undefined, auth, () => ({
      ...fake,
      async *stream() {
        yield { delta: "start" };
        await new Promise(() => {});
      },
    }));
    const body = r.text();
    await vi.advanceTimersByTimeAsync(45001);
    expect(await body).toContain("TIMEOUT");
    expect(store.mock.calls.at(-1)?.[0]._action).toBe("timeout");
  });
  it.each([
    [429, "RATE_LIMIT"],
    [502, "UNAVAILABLE"],
    [200, "MALFORMED"],
  ] as const)("provider status %i yields safe failure", async (status, code) => {
    vi.stubGlobal(
      "fetch",
      vi.fn(async () => new Response("data: invalid\n\n", { status })),
    );
    const response = await chatApi(post(), "chat", undefined, auth);
    expect(await response.text()).toContain(code);
    expect(store.mock.calls.at(-1)?.[0]._action).toBe("failed");
  });
  it("parses streamed native tool arguments without executing them", async () => {
    const chunks = [
      { tool_calls: [{ index: 0, function: { name: "receipt_summary", arguments: '{"id":' } }] },
      { tool_calls: [{ index: 0, function: { arguments: JSON.stringify(runId) + "}" } }] },
    ];
    const content = chunks
      .map(
        (delta, i) =>
          "data: " +
          JSON.stringify({ choices: [{ delta, finish_reason: i ? "tool_calls" : null }] }) +
          "\n\n",
      )
      .join("");
    vi.stubGlobal(
      "fetch",
      vi.fn(async () => new Response(content)),
    );
    const result = await chatGateway("fixture").complete({
      prompt: "read",
      signal: new AbortController().signal,
    });
    expect(result.calls?.[0]).toMatchObject({ name: "receipt_summary", arguments: { id: runId } });
    expect(store).not.toHaveBeenCalled();
  });
});
describe("composer and cards", () => {
  it("validates type, size and empty attachments", async () => {
    expect(await attachmentError(new File(["x"], "x.png", { type: "image/png" }))).toBeNull();
    expect(await attachmentError(new File(["x"], "bad.txt", { type: "text/plain" }))).toBe("type");
    expect(await attachmentError(new File([], "empty.mp4"))).toBe("empty");
    expect(await attachmentError({ size: 11 * 1024 ** 2, type: "image/png" } as File)).toBe(
      "image",
    );
    expect(await attachmentError({ size: 26 * 1024 ** 2, type: "video/mp4" } as File)).toBe(
      "video",
    );
  });
  it("renders pending lookup, exact evidence and credits", () => {
    const markup = renderToStaticMarkup(
      createElement(ToolExecutionCard, {
        user: "test",
        conversationId,
        message: {
          role: "assistant",
          tool: "receipt_summary",
          receiptId: runId,
          runId,
          time: "",
          content: "",
        },
      }),
    );
    expect(markup).toContain("Pending");
    expect(markup).toContain("0 credits");
    const evidence = renderToStaticMarkup(
      createElement(EvidenceCard, {
        data: { id: runId, media_sha256: "b".repeat(64), score: 0.52, verdict: "UNCERTAIN" },
      }),
    );
    expect(evidence).toContain("UNCERTAIN");
    expect(evidence).toContain("52%");
    expect(evidence).toContain(runId);
    for (const [balance, error, label] of [
      [7, false, "7"],
      [undefined, true, "Unavailable"],
      [undefined, false, "…"],
    ] as const)
      expect(
        renderToStaticMarkup(createElement(CreditBalance, { balance, error, reload: vi.fn() })),
      ).toContain(label);
  });
});

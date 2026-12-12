import { useEffect, useRef, useState } from "react";
import { useNavigate, useParams } from "@tanstack/react-router";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import {
  ArrowUpRight,
  FileCheck2,
  Globe2,
  PanelLeft,
  ShieldQuestion,
  ScanFace,
  SquarePen,
  Sparkles,
} from "lucide-react";
import { Sheet, SheetContent, SheetTitle, SheetTrigger } from "@/components/ui/sheet";
import { supabase } from "@/integrations/supabase/client";
import { events, type Conversation, type Language, type Message, type Turn } from "@/agent/chat";
import { api, useLabel } from "./client";
import { MessageList } from "./MessageList";
import { ConversationSidebar } from "./ConversationSidebar";
import { AgentComposer } from "./AgentComposer";
import "./agent.css";

export function AgentChat() {
  const [user, setUser] = useState("");
  useEffect(() => {
    const { data } = supabase.auth.onAuthStateChange((_event, s) => setUser(s?.user.id ?? ""));
    return () => data.subscription.unsubscribe();
  }, []);
  return <Workspace key={user} user={user} />;
}
type Detail = { id: string; language: Language; messages: Message[] };
function Workspace({ user }: { user: string }) {
  const L = useLabel(),
    navigate = useNavigate(),
    qc = useQueryClient();
  const id = useParams({ strict: false }).conversationId;
  const [open, setOpen] = useState(false),
    [draft, setDraft] = useState(""),
    [error, setError] = useState(""),
    [retry, setRetry] = useState<Turn>(),
    [mode, setMode] = useState<Language>(),
    [pending, setPending] = useState<Message[]>([]);
  const current = useRef<{ ctrl: AbortController; turn: Turn } | null>(null);
  const [attachment, attach] = useState<{ id: string; file: File }>();
  const busy = pending.length > 0;
  const list = useQuery<{ conversations: Conversation[] }>({
    queryKey: ["chats", user],
    enabled: !!user,
    queryFn: async ({ signal }) =>
      (await api(user, "agent/conversations", "GET", undefined, signal)).json(),
    retry: false,
  });
  const chat = useQuery<Detail>({
    queryKey: ["chat", user, id],
    enabled: !!id && !!user && !busy,
    queryFn: async ({ signal }) =>
      (
        await api(user, "agent/conversations/" + encodeURIComponent(id!), "GET", undefined, signal)
      ).json(),
    retry: false,
    refetchInterval: (q) =>
      q.state.data?.messages.at(-1)?.status === "running" ||
      q.state.data?.messages.some((m) => m.toolStatus === "running")
        ? 3000
        : false,
  });
  const messages = chat.data?.messages ?? [];
  const language = mode ?? chat.data?.language ?? "auto";
  const err = error || chat.error?.message || list.error?.message || "";
  const disabled = err === "AGENT_DISABLED";
  const frozen = busy || !!(id && (!chat.data || messages.at(-1)?.status === "running"));
  const shown = pending.length
    ? [...messages.filter((m) => m.runId !== pending[0].runId), ...pending]
    : messages;
  function refresh() {
    void qc.invalidateQueries({ queryKey: ["chats", user] });
    void qc.invalidateQueries({ queryKey: ["chat", user] });
  }
  useEffect(
    () => () => {
      current.current?.ctrl.abort();
      current.current = null;
    },
    [],
  );
  useEffect(() => {
    if (current.current && current.current.turn.conversationId !== id) {
      current.current.ctrl.abort();
      current.current = null;
      setPending([]);
    }
    setMode(undefined);
    setError("");
    setRetry(undefined);
    setDraft("");
  }, [id]);
  function choose(next?: string) {
    attach(undefined);
    if (busy) return;
    setOpen(false);
    setError("");
    setRetry(undefined);
    setDraft("");
    setMode(undefined);
    if (next) void navigate({ to: "/agent/$conversationId", params: { conversationId: next } });
    else void navigate({ to: "/agent" });
  }
  async function preference(next: Language) {
    setMode(next);
    if (!id || !user) return;
    try {
      await api(user, "agent/conversations", "POST", { id, language: next, update: true });
      qc.setQueryData<Detail>(["chat", user, id], (old) => old && { ...old, language: next });
    } catch {
      setError("NETWORK");
    }
  }
  async function remove(target: string) {
    if (
      busy ||
      !confirm(L("Delete this conversation and its messages?", "এই চ্যাট এবং বার্তাগুলো মুছে ফেলবেন?"))
    )
      return;
    try {
      await api(user, "agent/conversations/" + target, "DELETE");
      if (target === id) {
        setOpen(false);
        await navigate({ to: "/agent" });
      }
      qc.removeQueries({ queryKey: ["chat", user, target] });
      void qc.invalidateQueries({ queryKey: ["chats", user] });
    } catch {
      setError("NETWORK");
    }
  }
  async function stop() {
    const active = current.current;
    if (!active) return;
    const { runId, conversationId } = active.turn;
    active.ctrl.abort();
    try {
      await api(user, "agent/cancel", "POST", { conversationId, runId });
    } catch {
      /* The aborted stream may have already finalized. */
    } finally {
      refresh();
    }
  }
  async function send(text: string, repeat?: Turn, file?: File) {
    if (!user || current.current || disabled) return;
    const turn: Turn = repeat ?? {
      attachmentKind: file ? (file.type.startsWith("image/") ? "image" : "video") : undefined,
      message: text,
      conversationId: id ?? crypto.randomUUID(),
      language,
      runId: crypto.randomUUID(),
    };
    const { conversationId, runId } = turn;
    attach(file ? { id: runId, file } : undefined);
    const ctrl = new AbortController();
    current.current = { ctrl, turn };
    setError("");
    setRetry(undefined);
    setDraft("");
    const stamp = new Date().toISOString();
    const outgoing: Message = { role: "user", content: text, time: stamp, runId };
    const incoming: Message = {
      role: "assistant",
      content: "",
      status: "streaming",
      time: stamp,
      runId,
    };
    setPending([outgoing, incoming]);
    const timer = setTimeout(() => ctrl.abort("deadline"), 65000);
    try {
      if (!id) {
        await api(
          user,
          "agent/conversations",
          "POST",
          { id: conversationId, language: turn.language },
          ctrl.signal,
        );
        qc.setQueryData(["chat", user, conversationId], {
          id: conversationId,
          language: turn.language,
          messages: [],
        });
        await navigate({ to: "/agent/$conversationId", params: { conversationId } });
      }
      const response = await api(user, "agent/chat", "POST", turn, ctrl.signal);
      if (!response.body) throw Error("NETWORK");
      let done = false;
      for await (const record of events(response.body, ctrl.signal)) {
        const event = JSON.parse(record);
        if (event.error) throw Error(event.error);
        if (event.delta) {
          incoming.content += event.delta;
          setPending([outgoing, { ...incoming }]);
        }
        if (event.done) {
          done = true;
          const assistant = {
            ...incoming,
            content: event.content,
            tool: event.tool,
            toolRunId: event.toolRunId,
            receiptId: event.receiptId,
            status: "succeeded",
          };
          qc.setQueryData<Detail>(["chat", user, conversationId], (old) => ({
            id: conversationId,
            language: turn.language,
            messages: [
              ...(old?.messages ?? []).filter((m) => m.runId !== runId),
              outgoing,
              assistant,
            ],
          }));
        }
      }
      if (!done) throw Error("NETWORK");
    } catch (e) {
      if (current.current?.ctrl !== ctrl) return;
      if (ctrl.signal.aborted && ctrl.signal.reason !== "deadline") {
        setError("CANCELLED");
        return;
      }
      const reason = e instanceof Error ? e.message : "NETWORK";
      setError(ctrl.signal.aborted ? "TIMEOUT" : reason);
      if (
        !["DUPLICATE", "BUSY", "INVALID_REQUEST", "UNAUTHENTICATED", "AGENT_DISABLED"].includes(
          reason,
        )
      )
        setRetry(turn);
      if (reason === "INVALID_REQUEST") setDraft(text);
    } finally {
      clearTimeout(timer);
      if (current.current?.ctrl === ctrl) {
        current.current = null;
        setPending([]);
        refresh();
      }
    }
  }
  const prompts = [
    {
      icon: ScanFace,
      label: L("Spot a deepfake", "ডিপফেক চিনুন"),
      text: L("What should I check before sharing a video?", "ভিডিও শেয়ারের আগে কী কী যাচাই করব?"),
    },
    {
      icon: ShieldQuestion,
      label: L("Understand a result", "ফলাফল বুঝুন"),
      text: L("What does an UNCERTAIN result mean?", "UNCERTAIN ফলাফল মানে কী?"),
    },
    {
      icon: FileCheck2,
      label: L("Read a receipt", "রসিদ বুঝুন"),
      text: L("How does a signed receipt work?", "স্বাক্ষরিত রসিদ কীভাবে কাজ করে?"),
    },
  ];
  const sidebar = (
    <ConversationSidebar
      user={user}
      items={list.data?.conversations ?? []}
      loading={list.isLoading}
      active={id}
      choose={choose}
      remove={remove}
    />
  );
  const errors: Record<string, string> = {
    AGENT_DISABLED: L(
      "The assistant is disabled in this environment.",
      "এই পরিবেশে সহকারী চালু নেই।",
    ),
    PROVIDER_UNAVAILABLE: L(
      "The language provider is not configured.",
      "ভাষা মডেল কনফিগার করা নেই।",
    ),
    NOT_FOUND: L("Conversation not found.", "চ্যাট পাওয়া যায়নি।"),
    FORBIDDEN: L("This action is unavailable for your account.", "এই কাজের অনুমতি নেই।"),
    UNAUTHENTICATED: L("Sign in again to continue.", "চালিয়ে যেতে আবার সাইন ইন করুন।"),
    RATE_LIMIT: L("The provider is busy. Try again shortly.", "মডেল ব্যস্ত। একটু পরে চেষ্টা করুন।"),
    BUDGET: L("Request limit reached. Wait a minute.", "এক মিনিট পরে আবার চেষ্টা করুন।"),
    CANCELLED: L("Generation stopped.", "উত্তর লেখা থামানো হয়েছে।"),
    DUPLICATE: L(
      "This request is already recorded. Refresh to see its status.",
      "এই অনুরোধটি আগেই পাঠানো হয়েছে। রিফ্রেশ করুন।",
    ),
    TIMEOUT: L("The response timed out.", "উত্তরের সময়সীমা শেষ।"),
    INVALID_REQUEST: L(
      "Check your message. Send plain text only.",
      "বার্তা পরীক্ষা করুন। শুধু লেখা পাঠান।",
    ),
    MALFORMED: L("The model returned an incomplete response.", "মডেল অসম্পূর্ণ উত্তর দিয়েছে।"),
    BUSY: L("This conversation has an active request.", "এই চ্যাটে একটি অনুরোধ চলছে।"),
  };
  return (
    <div className="agent-shell flex min-w-0 flex-1">
      <aside className="hidden w-64 shrink-0 border-r bg-card/60 lg:block xl:w-72">{sidebar}</aside>
      <div className="flex min-w-0 flex-1 flex-col">
        <div className="flex h-16 shrink-0 items-center gap-3 border-b px-4 md:px-7">
          <Sheet open={open} onOpenChange={setOpen}>
            <SheetTrigger aria-label={L("Conversations", "কথোপকথন")} className="lg:hidden">
              <PanelLeft size={19} />
            </SheetTrigger>
            <SheetContent side="left" className="flex flex-col gap-0 p-0">
              <SheetTitle className="px-5 pt-5">VerifAI</SheetTitle>
              <div className="min-h-0 flex-1">{sidebar}</div>
            </SheetContent>
          </Sheet>
          <div className="flex min-w-0 flex-1 items-center gap-2 font-display font-semibold">
            <Sparkles className="hidden shrink-0 text-highlight sm:block" size={17} />
            <span className="truncate">
              {list.data?.conversations.find((c) => c.id === id)?.title || L("Assistant", "সহকারী")}
            </span>
          </div>
          <label className="flex items-center gap-1 rounded-lg border bg-card px-2 py-2 text-xs">
            <Globe2 size={14} />
            <select
              aria-label={L("Response language", "উত্তরের ভাষা")}
              className="bg-card"
              value={language}
              disabled={busy}
              onChange={(e) => void preference(e.target.value as Language)}
            >
              <option value="auto">{L("Auto", "স্বয়ংক্রিয়")}</option>
              <option value="en">English</option>
              <option value="bn">বাংলা</option>
              <option value="banglish">Banglish</option>
            </select>
          </label>
          <button
            className="lg:hidden"
            onClick={() => choose()}
            aria-label={L("New chat", "নতুন চ্যাট")}
          >
            <SquarePen size={18} />
          </button>
        </div>
        {shown.length ? (
          <MessageList
            key={id}
            messages={shown}
            attachment={attachment}
            release={(run) => attach((old) => (old?.id === run ? undefined : old))}
            user={user}
            id={id ?? ""}
            regenerate={(text) => void send(text)}
            busy={frozen}
          />
        ) : (
          <div className="flex min-h-0 flex-1 overflow-y-auto p-4">
            <div className="m-auto w-full max-w-2xl py-4 text-center">
              {chat.isLoading ? (
                <span>{L("Loading conversation…", "চ্যাট লোড হচ্ছে…")}</span>
              ) : (
                <>
                  <svg
                    viewBox="0 0 210 78"
                    aria-hidden
                    className="mx-auto mb-5 w-44 text-primary md:w-52"
                  >
                    {Array.from({ length: 43 }, (_, i) => {
                      const h =
                        4 +
                        Math.pow(Math.sin(i * 0.46), 2) *
                          60 *
                          Math.exp(-Math.pow((i - 21) / 12, 2));
                      return (
                        <rect
                          key={i}
                          x={i * 4.9}
                          y={(78 - h) / 2}
                          width="3.2"
                          height={h}
                          rx="1.6"
                          fill="currentColor"
                          opacity={0.35 + 0.65 * Math.sin((i / 42) * Math.PI)}
                        />
                      );
                    })}
                  </svg>
                  <h1 className="font-display text-3xl font-semibold tracking-tight md:text-[42px] md:leading-tight">
                    {L("What would you like to check?", "কী যাচাই করতে চান?")}
                  </h1>
                  <p className="mx-auto mt-3 max-w-lg text-sm leading-6 text-muted-foreground md:text-base">
                    {L(
                      "Ask about media safety or make sense of a VerifAI report in English, বাংলা or Banglish.",
                      "নিরাপদে মিডিয়া শেয়ার বা VerifAI রিপোর্ট বুঝতে বাংলা, English বা Banglish-এ প্রশ্ন করুন।",
                    )}
                  </p>
                  <div className="mt-7 grid gap-2 sm:grid-cols-3 sm:gap-3">
                    {prompts.map(({ icon: Icon, text, label }) => (
                      <button
                        key={label}
                        disabled={disabled}
                        onClick={() => {
                          setDraft(text);
                          document
                            .querySelector<HTMLTextAreaElement>(".agent-shell textarea")
                            ?.focus();
                        }}
                        className="group flex items-center gap-3 rounded-2xl border bg-card p-3 text-left text-sm font-medium transition-colors hover:border-primary/60 sm:grid sm:grid-cols-[1fr_auto] sm:p-4"
                      >
                        <Icon className="text-sidebar-primary" size={20} />
                        <ArrowUpRight
                          className="ml-auto hidden text-muted-foreground group-hover:text-foreground sm:block"
                          size={16}
                        />
                        <span className="sm:col-span-2">{label}</span>
                      </button>
                    ))}
                  </div>
                </>
              )}
            </div>
          </div>
        )}
        {!user ? (
          <a
            href="/login?next=/agent"
            className="mx-auto mb-2 rounded-xl bg-primary px-5 py-2 text-sm text-primary-foreground"
          >
            {L("Sign in to chat", "চ্যাট করতে সাইন ইন করুন")}
          </a>
        ) : (
          err && (
            <div
              role="alert"
              className="mx-auto max-w-xl px-4 text-center text-sm text-muted-foreground"
            >
              {errors[err] ??
                L(
                  "Could not complete the request. Check your connection.",
                  "অনুরোধ সম্পন্ন হয়নি। সংযোগ পরীক্ষা করুন।",
                )}{" "}
              {!disabled && (
                <button
                  className="underline"
                  onClick={() => {
                    setError("");
                    if (retry && !messages.some((m) => m.runId === retry.runId))
                      void send(retry.message, retry);
                    else refresh();
                  }}
                >
                  {retry && !messages.some((m) => m.runId === retry.runId)
                    ? L("Retry", "আবার চেষ্টা")
                    : L("Refresh", "রিফ্রেশ")}
                </button>
              )}
            </div>
          )
        )}
        <AgentComposer
          key={id ?? "new"}
          busy={busy}
          disabled={!user || disabled || frozen}
          submit={(s, file) => void send(s, undefined, file)}
          stop={() => void stop()}
          draft={draft}
          setDraft={setDraft}
        />
      </div>
    </div>
  );
}

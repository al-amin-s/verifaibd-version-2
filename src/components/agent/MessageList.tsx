import { McpCard } from "./McpCard";
import { detect } from "@/agent/chat";
import { VerificationCard } from "./VerificationCard";
import { useEffect, useRef, useState } from "react";
import Markdown from "react-markdown";
import { Copy, Check, RefreshCw, Sparkles, ArrowDown } from "lucide-react";
import type { Message } from "@/agent/chat";
import { ToolExecutionCard } from "./ToolExecutionCard";
import { useLabel } from "./client";

export function MessageList({
  messages,
  attachment,
  release,
  user,
  id,
  regenerate,
  busy,
}: {
  messages: Message[];
  release: (run: string) => void;
  attachment?: { id: string; file: File };
  user: string;
  id: string;
  regenerate: (text: string) => void;
  busy: boolean;
}) {
  const box = useRef<HTMLDivElement>(null),
    [away, setAway] = useState(false),
    [copied, setCopied] = useState(""),
    L = useLabel();
  useEffect(() => {
    if (box.current && !away) box.current.scrollTop = box.current.scrollHeight;
  }, [messages, away]);
  return (
    <div className="relative min-h-0 flex-1">
      <div
        ref={box}
        className="h-full overflow-y-auto"
        onScroll={(e) => {
          const el = e.currentTarget;
          setAway(el.scrollHeight - el.scrollTop - el.clientHeight > 90);
        }}
      >
        <div className="mx-auto max-w-3xl space-y-6 p-4 md:p-6">
          {messages.map((m, i) => {
            const mine = m.role === "user",
              key = m.runId + m.role;
            return (
              <article
                key={key}
                className={"flex flex-col " + (mine ? "items-end" : "items-start")}
              >
                <div className="mb-2 flex items-center gap-2 text-xs text-muted-foreground">
                  {!mine && <Sparkles size={14} className="text-highlight" />}
                  <span>{mine ? L("You", "আপনি") : "VerifAI"}</span>
                  <time dateTime={m.time}>
                    {new Date(m.time).toLocaleTimeString([], {
                      hour: "2-digit",
                      minute: "2-digit",
                    })}
                  </time>
                </div>
                <div
                  className={
                    "max-w-[94%] rounded-2xl px-4 py-3 text-[15px] leading-7 [overflow-wrap:anywhere] " +
                    (mine
                      ? "whitespace-pre-wrap rounded-tr-sm bg-primary text-primary-foreground"
                      : "rounded-tl-sm border bg-card")
                  }
                >
                  {mine ? (
                    m.content
                  ) : (
                    <div className="agent-copy">
                      <Markdown skipHtml disallowedElements={["img", "a"]} unwrapDisallowed>
                        {m.content}
                      </Markdown>
                      {m.status === "streaming" && (
                        <span className="animate-pulse text-muted-foreground" role="status">
                          {m.content ? "▍" : L("Thinking…", "ভাবছি…")}
                        </span>
                      )}
                    </div>
                  )}
                  {m.tool === "mcp" ? (
                    <McpCard
                      user={user}
                      conversation={id}
                      run={m.runId}
                      language={detect(m.content, "auto")}
                    />
                  ) : m.tool?.includes(":") && m.toolRunId ? (
                    <VerificationCard
                      key={m.toolRunId}
                      user={user}
                      conversation={id}
                      proposalId={m.toolRunId}
                      tool={m.tool}
                      release={() => release(m.runId)}
                      file={attachment?.id === m.runId ? attachment.file : undefined}
                    />
                  ) : (
                    m.tool && <ToolExecutionCard user={user} conversationId={id} message={m} />
                  )}
                </div>
                {mine && m.status && ["cancelled", "failed", "timeout"].includes(m.status) && (
                  <span className="mt-1 text-xs text-muted-foreground">
                    {m.status === "cancelled"
                      ? L("Stopped", "থামানো হয়েছে")
                      : L("Response interrupted", "উত্তর অসম্পূর্ণ")}
                  </span>
                )}
                <div className="mt-1 flex items-center gap-2 text-muted-foreground">
                  {m.content && m.status !== "streaming" && (
                    <button
                      className="p-1 hover:text-foreground"
                      aria-label={L("Copy message", "কপি করুন")}
                      onClick={() =>
                        void navigator.clipboard
                          .writeText(m.content)
                          .then(() => {
                            setCopied(key);
                            setTimeout(() => setCopied(""), 1600);
                          })
                          .catch(() => setCopied(""))
                      }
                    >
                      {copied === key ? <Check size={14} /> : <Copy size={14} />}
                    </button>
                  )}
                  {!busy &&
                    i === messages.length - 1 &&
                    !m.tool &&
                    (!mine || m.status !== "running") && (
                      <button
                        className="inline-flex items-center gap-1 text-xs hover:text-foreground"
                        onClick={() => regenerate(mine ? m.content : messages[i - 1].content)}
                      >
                        <RefreshCw size={13} />
                        {mine ? L("Retry", "আবার চেষ্টা") : L("Regenerate", "আবার উত্তর দিন")}
                      </button>
                    )}
                </div>
              </article>
            );
          })}
        </div>
      </div>
      {away && (
        <button
          className="absolute bottom-2 left-1/2 rounded-full border bg-card p-2 shadow"
          aria-label={L("Latest message", "শেষ বার্তা")}
          onClick={() => setAway(false)}
        >
          <ArrowDown size={18} />
        </button>
      )}
    </div>
  );
}

import { useRef, useState, useEffect } from "react";
import { Wrench, ShieldCheck } from "lucide-react";
import { z } from "zod";
import type { Message } from "@/agent/chat";
import { api, useLabel } from "./client";

const output = z.union([
  z.object({ count: z.number().int().nonnegative() }),
  z.object({
    id: z.string().uuid(),
    media_sha256: z.string().regex(/^[a-f0-9]{64}$/),
    score: z.number().min(0).max(1),
    verdict: z.enum(["UNCERTAIN", "LIKELY_FAKE", "LIKELY_REAL"]),
  }),
]);
export function EvidenceCard({ data }: { data: z.infer<typeof output> }) {
  const L = useLabel();
  return (
    <div className="mt-3 space-y-1 break-all rounded-lg bg-background p-3 text-xs">
      {"count" in data ? (
        <p>
          {L("Health checks", "স্বাস্থ্য পরীক্ষা")} · {data.count}
        </p>
      ) : (
        <>
          <p className="font-semibold">
            {data.verdict} · {L("Fake probability", "ডিপফেক সম্ভাবনা")}{" "}
            {Number((data.score * 100).toFixed(4))}%
          </p>
          <code className="block">SHA-256 {data.media_sha256}</code>
          <a className="underline" href={"/report/" + data.id}>
            {L("Open report", "রিপোর্ট দেখুন")}
          </a>
        </>
      )}
    </div>
  );
}
export function ApprovalCard({ run }: { run: () => void }) {
  const L = useLabel();
  return (
    <button
      className="mt-3 flex items-center gap-2 rounded-lg border bg-background p-2 text-xs"
      onClick={run}
    >
      <ShieldCheck size={15} />
      {L("Run read-only lookup · 0 credits", "তথ্য দেখুন · ০ ক্রেডিট")}
    </button>
  );
}
export function ToolExecutionCard({
  user,
  conversationId,
  message,
}: {
  user: string;
  conversationId: string;
  message: Message;
}) {
  const L = useLabel(),
    control = useRef<AbortController | null>(null);
  const [local, setState] = useState<"pending" | "running" | "completed" | "failed" | "cancelled">(
    "pending",
  );
  const state =
    local !== "pending"
      ? local
      : message.toolStatus === "succeeded"
        ? "completed"
        : message.toolStatus === "running"
          ? "running"
          : message.toolStatus === "cancelled"
            ? "cancelled"
            : message.toolStatus
              ? "failed"
              : "pending";
  const [data, setData] = useState<z.infer<typeof output>>();
  useEffect(() => () => control.current?.abort(), []);
  async function run() {
    if (control.current) return;
    const ctrl = new AbortController();
    control.current = ctrl;
    setState("running");
    const runId = message.toolRunId;
    if (!runId) {
      setState("failed");
      return;
    }
    try {
      const r = await api(
        user,
        "agent-tool",
        "POST",
        {
          runId,
          conversationId,
          name: message.tool,
          arguments: message.receiptId ? { id: message.receiptId } : {},
        },
        ctrl.signal,
      );
      const result = await r.json();
      if (result.status !== "succeeded") throw Error();
      setData(output.parse(result.output));
      setState("completed");
    } catch {
      setState(ctrl.signal.aborted ? "cancelled" : "failed");
    }
  }
  return (
    <div className="mt-3 rounded-xl border p-3 text-sm">
      <div className="flex flex-wrap items-center gap-2">
        <Wrench size={15} />
        <code>{message.tool}</code>
        <span className="ml-auto text-xs text-muted-foreground" role="status">
          {
            {
              pending: L("Pending", "অপেক্ষমাণ"),
              running: L("Running", "চলছে"),
              completed: L("Completed", "সম্পন্ন"),
              failed: L("Failed or already run", "ব্যর্থ অথবা আগেই চলেছে"),
              cancelled: L("Cancelled", "বাতিল"),
            }[state]
          }
        </span>
      </div>
      {message.receiptId && <p className="mt-1 break-all font-mono text-xs">{message.receiptId}</p>}
      {state === "pending" && <ApprovalCard run={() => void run()} />}
      {state === "running" && control.current && (
        <button onClick={() => control.current?.abort()}>{L("Cancel", "বাতিল")}</button>
      )}
      {data && <EvidenceCard data={data} />}
    </div>
  );
}

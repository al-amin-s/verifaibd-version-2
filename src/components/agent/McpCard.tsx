import { useEffect, useState } from "react";
import { api } from "./client";
type Review = {
  id: string;
  tool: string;
  server: string;
  endpoint: string;
  effects: boolean;
  expires: string;
  digest: string;
  state: string;
  args?: unknown;
  result?: unknown;
  locale: string;
  summary?: string;
  error?: string;
};
export function McpCard({
  user,
  conversation,
  run,
  language,
}: {
  user: string;
  conversation: string;
  run: string;
  language: string;
}) {
  const [row, set] = useState<Review>(),
    [busy, wait] = useState(false),
    [error, fail] = useState(false);
  const L = (en: string, bn: string, roman: string) =>
    (row?.locale ?? language) === "bn" ? bn : (row?.locale ?? language) === "banglish" ? roman : en;
  async function act(action: string) {
    wait(true);
    fail(false);
    try {
      const response = await api(user, "agent/mcp", "POST", {
        action,
        conversation,
        run,
        ...(action === "review" ? {} : { id: row?.id, digest: row?.digest }),
      });
      set(await response.json());
    } catch {
      fail(true);
    } finally {
      wait(false);
    }
  }
  useEffect(() => {
    void act("review");
    // Review is read-only. Executing always requires a separate click.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [conversation, run, user]);
  const statuses: Record<string, string> = {
    expired: L("Expired", "মেয়াদ শেষ", "Meyad shesh"),
    declined: L("Declined", "বাতিল", "Batil"),
    success: L("Completed", "সম্পন্ন", "Shesh"),
    running: L("Running", "চলছে", "Cholche"),
    denied: L(
      "Permission or limit changed. Request a new review.",
      "অনুমতি বা সীমা বদলেছে। নতুন অনুরোধ করুন।",
      "Permission ba limit bodleche.",
    ),
    failed: L(
      "Service unavailable or result invalid.",
      "সেবা অনুপলব্ধ বা ফলাফল অবৈধ।",
      "Service unavailable.",
    ),
    unknown: L(
      "Outcome unknown. Check the external service before trying again.",
      "ফলাফল অজানা। আবার চেষ্টা করার আগে সেবাটি দেখুন।",
      "Result ojana. Age service check korun.",
    ),
  };
  return (
    <fieldset
      disabled={busy}
      className="mt-3 min-w-0 space-y-2 rounded-xl border bg-background p-4 text-sm [overflow-wrap:anywhere]"
    >
      {row && (
        <>
          <p className="font-semibold">
            {row.server} · {row.tool}
          </p>
          <p>
            {row.endpoint} ·{" "}
            {row.effects
              ? L(
                  "May change external data or incur charges",
                  "বাইরের তথ্য বদলাতে পারে বা খরচ হতে পারে",
                  "Data bodlate ba charge hote pare",
                )
              : L("Read only", "শুধু দেখা", "Shudhu dekha")}
          </p>
          {row.state === "pending" && !error ? (
            <>
              <p>
                {L(
                  "Review the data sent to this service. Results may be sent to the AI for explanation.",
                  "এই সেবায় পাঠানো তথ্য দেখুন। ব্যাখ্যার জন্য ফলাফল এআইকে দেওয়া হতে পারে।",
                  "Data check korun. Result AI ke pathano hote pare.",
                )}
              </p>
              <pre dir="ltr" className="whitespace-pre-wrap rounded-md bg-muted p-2">
                {JSON.stringify(row.args, null, 2)}
              </pre>
              <p>
                {L("Expires", "মেয়াদ", "Meyad")} {new Date(row.expires).toLocaleTimeString()}
              </p>
              <button className="btn-primary" onClick={() => act("execute")}>
                {L("Approve and run", "অনুমোদন ও চালু", "Approve kore chalai")}
              </button>
              <button className="btn-secondary" onClick={() => act("decline")}>
                {L("Decline", "বাতিল", "Batil")}
              </button>
            </>
          ) : (
            <p>
              {statuses[row.state]} {row.error}
            </p>
          )}
          {row.summary && <p>{row.summary}</p>}
          {row.result !== undefined && (
            <details>
              <summary>{L("External data", "বাইরের তথ্য", "External data")}</summary>
              <pre className="whitespace-pre-wrap">{JSON.stringify(row.result, null, 2)}</pre>
            </details>
          )}
        </>
      )}
      {error && (
        <p role="alert">
          {L(
            "Integration unavailable. Check status before retrying.",
            "সেবা এখন পাওয়া যাচ্ছে না। আগে অবস্থা দেখুন।",
            "Service ekhon unavailable. Age status dekhun.",
          )}
        </p>
      )}
      {busy ? (
        <p role="status">…</p>
      ) : (
        (error || row?.state === "running") && (
          <button onClick={() => act("review")}>{L("Refresh", "আবার দেখুন", "Refresh")}</button>
        )
      )}
    </fieldset>
  );
}

import { useEffect, useState, useRef } from "react";
import { useQueryClient } from "@tanstack/react-query";
import { api, attachmentError } from "./client";
import { mediaOp, unpack, response, type Result } from "@/agent/verification";
import { imageToClip, ACCEPT } from "@/lib/analyzeClient";
import { sha256Hex } from "@/lib/receiptCrypto";
import { getReceipt } from "@/lib/trust.functions";
import type { ReceiptRow } from "@/components/report/ReportView";
import { verdictFor } from "@/lib/report";

type Props = {
  user: string;
  conversation: string;
  proposalId: string;
  tool: string;
  release: () => void;
  file?: File;
};
type Evidence = NonNullable<Result["report"]>;
async function download(r: Evidence) {
  const receipt = (await getReceipt({ data: { id: r.id } })) as ReceiptRow | null;
  if (!receipt || receipt.media_sha256 !== r.media_sha256) throw Error("NOT_FOUND");
  const { reportPdf } = await import("@/lib/reportPdf");
  const pdf = await reportPdf(
    receipt,
    {
      score: r.score,
      verdict: verdictFor(r.score),
      model_version: r.model_version,
      signals: r.signals,
    },
    r.verdict,
    [
      ["Model", r.model_version],
      ["Signature", r.valid ? "Verified" : "Unverified"],
    ],
    location.origin + "/report/" + r.id,
  );
  const a = document.createElement("a");
  a.href = URL.createObjectURL(pdf);
  a.download = "verifai-" + r.id + ".pdf";
  a.click();
  setTimeout(() => URL.revokeObjectURL(a.href), 2000);
}
type Label = (en: string, bn: string, roman?: string) => string;
export function VerificationResultCard({
  report: r,
  L,
  act,
}: {
  report: Evidence;
  L: Label;
  act: (action: string, extra?: Record<string, string>) => void;
}) {
  return (
    <section className="space-y-2 border-t pt-3">
      <p className="text-xs font-semibold uppercase tracking-wide">
        {L("Signed fields", "স্বাক্ষরিত তথ্য")}
      </p>
      <strong className="text-lg">{r.verdict.replaceAll("_", " ")}</strong>
      <p>
        {L("Fake", "নকল")} {(r.score * 100).toFixed(2)}% · {L("Real (derived)", "আসল (হিসাবকৃত)")}{" "}
        {((1 - r.score) * 100).toFixed(2)}%
      </p>
      <p className="text-xs">
        {r.model_version} · {new Date(r.created_at).toLocaleString()}
      </p>
      <p className="font-mono text-xs">
        ID {r.id}
        <br />
        SHA-256 {r.media_sha256}
      </p>
      <p className={r.valid ? "text-emerald-600" : "text-red-500"}>
        Ed25519 ·{" "}
        {r.valid
          ? L("Signature verified", "স্বাক্ষর যাচাই হয়েছে", "Signature verified")
          : L("Unverified — do not rely on this report", "স্বাক্ষর যাচাই হয়নি")}
      </p>
      <p>
        {L(
          "A signature authenticates the record. The prediction is an estimate, not proof.",
          "স্বাক্ষর রেকর্ডের অখণ্ডতা নিশ্চিত করে। মডেলের অনুমান চূড়ান্ত প্রমাণ নয়।",
          "Signature record verify kore. Prediction ekta estimate, proof na.",
        )}
      </p>
      {r.processing_ms !== undefined && (
        <p>
          {L("Processing", "প্রক্রিয়ার সময়")} · {r.processing_ms} ms
        </p>
      )}
      {Object.entries(r.signals ?? {}).map(([k, v]) => (
        <p key={k}>
          {k} · {v}
        </p>
      ))}
      {r.explanation && (
        <blockquote className="border-l-2 border-primary pl-3">
          <b>{L("AI explanation", "এআই ব্যাখ্যা")}</b>
          <br />
          {r.explanation}
        </blockquote>
      )}
      <div className="flex flex-wrap gap-2">
        <a href={"/report/" + r.id} target="_blank" rel="noreferrer" className="underline">
          {L("View full report", "সম্পূর্ণ রিপোর্ট")}
        </a>
        <button onClick={() => act("pdf")}>{L("Download PDF", "PDF ডাউনলোড")}</button>
        <button onClick={() => act("verify")}>{L("Verify receipt", "রসিদ যাচাই")}</button>
        <button onClick={() => act("copy")}>{L("Copy link", "লিংক কপি")}</button>
        {r.valid &&
          (["bn", "en", "banglish"] as const).map((language, i) => (
            <button key={language} onClick={() => act("explain", { language })}>
              {["বাংলায় ব্যাখ্যা", "Explain in English", "Banglish e bujhao"][i]}
            </button>
          ))}
      </div>
    </section>
  );
}
export function VerificationCard({ user, conversation, proposalId, tool, file, release }: Props) {
  const { name, language, limit } = unpack(tool),
    media = mediaOp(name);
  const L: Label = (en, bn, roman) =>
    language === "bn" ? bn : language === "banglish" ? (roman ?? en) : en;
  const [source, select] = useState(file),
    [clip, save] = useState<File>(),
    [original, hashOriginal] = useState(""),
    [data, set] = useState<Result>(),
    [page, setPage] = useState(0),
    [consent, agree] = useState(false),
    [busy, wait] = useState(""),
    [notice, say] = useState("");
  const qc = useQueryClient(),
    lock = useRef(false);
  const j = data?.job;
  async function act(action: string, extra: Record<string, string> = {}) {
    if (lock.current) return;
    lock.current = true;
    wait(action);
    say("");
    try {
      if (action === "copy" && data?.report) {
        await navigator.clipboard.writeText(location.origin + "/report/" + data.report.id);
        say(L("Copied", "কপি হয়েছে"));
        return;
      }
      if (action === "pdf" && data?.report) {
        await download(data.report);
        return;
      }
      const params = new URLSearchParams({ conversation, id: proposalId, action, ...extra });
      if (data?.report && !media && ["verify", "explain"].includes(action))
        params.set("report", data.report.id);
      let upload: File | undefined;
      if (action === "quote" || action === "approve") {
        if (!source || (await attachmentError(source))) throw Error("MEDIA");
        upload = clip ?? source;
        if (!clip && source.type.startsWith("image/")) {
          hashOriginal(await sha256Hex(await source.arrayBuffer()));
          upload = await imageToClip(source);
        }
        save(upload);
        params.set("consent", "true");
        if (action === "approve" && j) {
          if (!consent || (await sha256Hex(await upload.arrayBuffer())) !== j.hash)
            throw Error("REQUOTE");
          params.set("quote", j.quote_id);
        }
      }
      const result = response.parse(
        await (await api(user, "agent/verification?" + params, "POST", upload)).json(),
      );
      set(result);
      if (extra.page) setPage(Number(extra.page));
      if (result.job && result.job.state !== "awaiting_approval") {
        release();
        select(undefined);
        save(undefined);
        void qc.invalidateQueries({ queryKey: ["agent-wallet", user] });
      }
      if (result.report && action === "verify")
        say(
          result.report.valid
            ? L("Signature checked", "স্বাক্ষর যাচাই হয়েছে")
            : L("Signature check failed", "স্বাক্ষর মেলেনি"),
        );
      if (action === "explain" && !result.report?.explanation)
        say(L("Explanation unavailable. Evidence is unchanged.", "ব্যাখ্যা পাওয়া যায়নি।"));
    } catch (e) {
      const code = e instanceof Error ? e.message : "";
      say(
        (
          {
            MEDIA: L(
              "Use MP4, MOV or WebM up to 30 s and 25 MiB with a supported video track.",
              "সমর্থিত MP4, MOV বা WebM দিন। সর্বোচ্চ ৩০ সেকেন্ড ও ২৫ MiB।",
            ),
            REQUOTE: L(
              "File, price or expiry changed. Request a new quote in chat.",
              "ফাইল, দাম বা মেয়াদ বদলেছে। নতুন অনুরোধ করুন।",
            ),
            NOT_FOUND: L(
              "Report or request missing or unavailable.",
              "রিপোর্ট বা অনুরোধটি পাওয়া যায়নি।",
            ),
            DUPLICATE_JOB: L(
              "Already processing or recently completed. Check history.",
              "চলমান বা সদ্য সম্পন্ন। ইতিহাস দেখুন।",
            ),
            INSUFFICIENT_CREDITS: L(
              "Insufficient credits. Refresh the balance.",
              "ক্রেডিট কম। ব্যালেন্স দেখুন।",
            ),
          } as Record<string, string>
        )[code] ?? L("Could not confirm. Refresh before retrying.", "নিশ্চিত করা যায়নি। আবার দেখুন।"),
      );
    } finally {
      lock.current = false;
      wait("");
    }
  }
  useEffect(() => {
    if (media) void act("status");
    // One read per mounted proposal. Never approve on mount or reconnect.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  useEffect(() => {
    if (j?.state !== "processing" || busy) return;
    const t = setTimeout(() => void act("status"), 6000);
    return () => clearTimeout(t);
  });
  const shortfall = Math.max(0, (j?.cost ?? 0) - (data?.balance ?? 0));
  const labels = {
    analyze_media: L("Check for deepfakes", "ডিপফেক যাচাই", "Deepfake check"),
    estimate_analysis_cost: L("Analysis quote", "বিশ্লেষণের খরচ", "Analysis er khoroch"),
    get_credit_balance: L("Credit balance", "ক্রেডিট ব্যালেন্স"),
    get_capabilities: L("Supported checks", "যা যাচাই করা যায়"),
    get_verification_report: L("Verification report", "যাচাই রিপোর্ট"),
    explain_report: L("Explain report", "রিপোর্টের ব্যাখ্যা", "Report bujhiye din"),
    export_report: L("Export PDF", "PDF তৈরি"),
    verify_receipt_signature: L("Verify receipt", "রসিদ যাচাই"),
    list_analysis_history: L("Analysis history", "আগের বিশ্লেষণ", "Ager report"),
  };
  const stateLabels = {
    awaiting_approval: L("Awaiting approval", "অনুমোদনের অপেক্ষায়", "Approval er opekkhay"),
    processing: L("Processing", "বিশ্লেষণ চলছে", "Analysis cholche"),
    cancelled: L("cancelled", "বাতিল", "cancelled"),
    completed: L("Completed", "সম্পন্ন", "Shesh"),
    refunded: L("Refunded", "ক্রেডিট ফেরত দেওয়া হয়েছে", "Credit ferot deya hoyeche"),
    refund_pending: L("Refund pending", "ফেরত বাকি"),
    failed: L("Failed", "ব্যর্থ"),
  };
  const pending = j?.state === "awaiting_approval";
  return (
    <fieldset
      disabled={!!busy}
      className="mt-3 min-w-0 space-y-3 rounded-xl border bg-background p-4 text-sm [overflow-wrap:anywhere] [&_button]:rounded-lg [&_button]:border [&_button]:px-3 [&_button]:py-2 [&_button:hover]:border-primary [&_button:disabled]:opacity-50"
    >
      <b>{labels[name]}</b>
      {busy && (
        <p role="status">
          {busy === "quote"
            ? L("Uploading for validation…", "আপলোড ও যাচাই চলছে…", "Upload hocche…")
            : busy === "approve"
              ? L(
                  "Submitting approval and waiting for analysis…",
                  "অনুমোদন পাঠানো হচ্ছে, ফলাফলের অপেক্ষা…",
                  "Approval pathacchi…",
                )
              : L("Checking…", "দেখছি…")}
        </p>
      )}
      {notice && <p role="alert">{notice}</p>}
      {media && (!j || pending) && (
        <>
          {source && (
            <button
              onClick={() => {
                select(undefined);
                save(undefined);
                release();
                agree(false);
                hashOriginal("");
              }}
            >
              {L("Remove file", "ফাইল সরান")}
            </button>
          )}
          {!source && (
            <input
              className="block w-full"
              type="file"
              accept={ACCEPT}
              onChange={(e) => select(e.target.files?.[0])}
            />
          )}
          {source && (
            <p>
              {source.name} · {source.type} · {source.size} bytes
            </p>
          )}
          {source?.type.startsWith("image/") && (
            <p>
              {L(
                "Image → generated 3 s clip. Video pricing and signature apply to the clip only.",
                "ছবি থেকে ৩ সেকেন্ডের ভিডিও হবে। ভিডিওর খরচ এবং স্বাক্ষর শুধু ক্লিপের জন্য।",
              )}{" "}
              {original && "Original SHA-256 " + original}
            </p>
          )}
          <p>
            {L(
              "Quote uploads the clip to VerifAI temporarily. Approval sends it to Hugging Face. Remote retention is unknown. We keep hashes, execution metadata and the report.",
              "খরচ জানতে ক্লিপ অস্থায়ীভাবে আপলোড হবে। অনুমোদনের পর Hugging Face-এ যাবে। ওদের সংরক্ষণকাল অজানা। হ্যাশ, কাজের তথ্য ও রিপোর্ট রাখা হবে।",
              "Quote er jonno temporary upload. Approval dile Hugging Face e jabe. Remote retention ojana. Hash, metadata ar report thakbe.",
            )}
          </p>
          {!j && (
            <button disabled={!source} onClick={() => act("quote")}>
              {L("Upload & check cost", "আপলোড ও খরচ দেখুন", "Upload kore cost dekhi")}
            </button>
          )}
        </>
      )}
      {j && (
        <>
          <p className="font-mono text-xs">
            {j.mime} · {j.bytes} bytes · {j.seconds.toFixed(2)} s<br />
            SHA-256 {j.hash}
          </p>
          <p>
            {stateLabels[j.state]} · {j.cost} {L("credits", "ক্রেডিট")} {j.error_code}
          </p>
        </>
      )}
      {j && ["refunded", "failed", "cancelled"].includes(j.state) && (
        <p>
          {L(
            "To try again, send a new request for a fresh quote.",
            "আবার চেষ্টা করতে নতুন বার্তা পাঠান।",
          )}
        </p>
      )}
      {data?.balance !== undefined && (
        <p>
          {L("Available balance", "বর্তমান ব্যালেন্স", "Balance")} · {data.balance ?? "∞"}
        </p>
      )}
      {pending && (
        <>
          <p>
            {L("Expires", "মেয়াদ")} {new Date(j.expires).toLocaleString()}
          </p>
          {shortfall > 0 && (
            <p>
              {L("Additional credits needed", "আরও ক্রেডিট দরকার")} {shortfall}
            </p>
          )}
          <label className="block">
            <input type="checkbox" checked={consent} onChange={(e) => agree(e.target.checked)} />{" "}
            {L(
              "I authorize processing this clip at the quoted cost.",
              "আমি এই খরচে ক্লিপটি বিশ্লেষণের অনুমতি দিচ্ছি।",
              "Ei cost e clip analysis approve korchi.",
            )}
          </label>
          <button
            disabled={!consent || !source || !!shortfall}
            className="bg-primary text-primary-foreground"
            onClick={() => act("approve")}
          >
            {L("Approve analysis", "অনুমোদন দিন", "Approve kori")} · {j.cost}
          </button>
          <button onClick={() => act("cancel")}>{L("Decline", "বাতিল", "Batil")}</button>
        </>
      )}
      {j?.state === "processing" && (
        <p>
          {L(
            "Inference cannot be safely cancelled. Refresh for status.",
            "এখন নিরাপদে বাতিল করা যায় না।",
          )}
        </p>
      )}
      {j?.state === "refund_pending" && (
        <p>{L("Refund unconfirmed. Reconciliation pending.", "ফেরত এখনও নিশ্চিত হয়নি।")}</p>
      )}
      {j || (media && notice) ? (
        <button onClick={() => act("status")}>{L("Refresh status", "অবস্থা দেখুন")}</button>
      ) : (
        !media && <button onClick={() => act("read")}>{L("View", "দেখুন", "Dekhi")}</button>
      )}
      {data?.capabilities?.map((c) => (
        <p key={c}>{c}</p>
      ))}
      {data?.history && (
        <>
          {!data.history.length && L("No reports here", "এখানে রিপোর্ট নেই")}
          {data.history.map((r) => (
            <button className="block" key={r.id} onClick={() => act("read", { report: r.id })}>
              {new Date(r.created_at).toLocaleString()} · {r.verdict} · {r.id.slice(0, 8)}
            </button>
          ))}
          {page > 0 && <button onClick={() => act("read", { page: String(page - 1) })}>←</button>}
          {data.history.length === limit && (
            <button onClick={() => act("read", { page: String(page + 1) })}>→</button>
          )}
        </>
      )}
      {data?.report && <VerificationResultCard report={data.report} L={L} act={act} />}
    </fieldset>
  );
}

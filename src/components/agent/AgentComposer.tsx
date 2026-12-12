import { useEffect, useRef, useState } from "react";
import { ArrowUp, Paperclip, Square, X, LockKeyhole } from "lucide-react";
import { ACCEPT } from "@/lib/analyzeClient";
import { attachmentError, useLabel } from "./client";
import { cleanText } from "@/agent/chat";

export function AgentComposer({
  busy,
  disabled,
  submit,
  stop,
  draft,
  setDraft,
}: {
  busy: boolean;
  disabled: boolean;
  submit: (message: string, file?: File) => void;
  stop: () => void;
  draft: string;
  setDraft: (v: string) => void;
}) {
  const L = useLabel(),
    picker = useRef<HTMLInputElement>(null),
    serial = useRef(0);
  const [file, setFile] = useState<File>(),
    [url, setUrl] = useState(""),
    [checking, setChecking] = useState(false),
    [error, setError] = useState(""),
    [drag, setDrag] = useState(false);
  useEffect(() => {
    if (!file) {
      setUrl("");
      return;
    }
    const src = URL.createObjectURL(file);
    setUrl(src);
    return () => URL.revokeObjectURL(src);
  }, [file]);
  async function choose(f?: File) {
    const n = ++serial.current;
    setError("");
    setFile(undefined);
    setChecking(!!f);
    if (!f) return;
    const reason = await attachmentError(f).catch(() => "type");
    if (n !== serial.current) return;
    setChecking(false);
    if (reason)
      setError(
        reason === "empty"
          ? L("This file is empty.", "ফাইলটি খালি।")
          : reason === "video"
            ? L("Video limit is 25 MB and 30 seconds.", "ভিডিও সর্বোচ্চ ২৫ এমবি এবং ৩০ সেকেন্ড।")
            : reason === "image"
              ? L("Image limit is 10 MB.", "ছবি সর্বোচ্চ ১০ এমবি।")
              : L(
                  "Choose MP4, MOV, WebM, JPG, PNG or WebP.",
                  "MP4, MOV, WebM, JPG, PNG বা WebP বাছুন।",
                ),
      );
    else setFile(f);
  }
  function send() {
    if (disabled || busy || !draft.trim()) return;
    if (!cleanText.safeParse(draft).success)
      return setError(
        L(
          "Use short text only. Remove encoded files or credentials.",
          "শুধু লেখা পাঠান। এনকোড করা ফাইল বা গোপন তথ্য সরান।",
        ),
      );
    setError("");
    submit(draft.trim(), file);
    setFile(undefined);
  }
  return (
    <div className="mx-auto w-full max-w-3xl px-4 pb-3 pt-2 md:px-6">
      <div
        onDragOver={(e) => {
          e.preventDefault();
          setDrag(true);
        }}
        onDragLeave={() => setDrag(false)}
        onDrop={(e) => {
          e.preventDefault();
          setDrag(false);
          void choose(e.dataTransfer.files[0]);
        }}
        className={
          "rounded-3xl border bg-card px-4 pt-4 pb-3 shadow-lg shadow-black/5 focus-within:border-primary/70 " +
          (drag ? "ring-2 ring-primary" : "")
        }
      >
        {checking && <p role="status">{L("Checking file…", "ফাইল পরীক্ষা হচ্ছে…")}</p>}
        {file && (
          <div className="mb-3 flex items-center gap-3 rounded-xl bg-muted p-2 text-xs">
            {url &&
              (file.type.startsWith("image") ? (
                <img
                  className="size-14 rounded-lg object-cover"
                  src={url}
                  alt={L("Local preview", "স্থানীয় প্রিভিউ")}
                />
              ) : (
                <video className="h-16 w-28 rounded-lg" src={url} controls muted playsInline />
              ))}
            <div className="min-w-0 flex-1">
              <p className="truncate font-medium">{file.name}</p>
              <p>
                {(file.size / 1048576).toFixed(2)} MB · {file.type}
              </p>
              <p className="text-muted-foreground">
                {L(
                  "Local until you request a quote. Images use a generated video clip.",
                  "খরচ জানতে চাইলে আপলোড হবে। ছবি থেকে ভিডিও তৈরি হবে।",
                )}
              </p>
            </div>
            <button aria-label={L("Remove attachment", "ফাইল সরান")} onClick={() => void choose()}>
              <X size={18} />
            </button>
          </div>
        )}
        {error && (
          <p className="mb-2 text-sm text-destructive" role="alert">
            {error}
          </p>
        )}
        <textarea
          aria-label={L("Message", "বার্তা")}
          className="block max-h-36 min-h-12 w-full resize-none bg-transparent text-base outline-none placeholder:text-muted-foreground"
          rows={2}
          maxLength={4000}
          value={draft}
          onChange={(e) => {
            setDraft(e.target.value);
            e.target.style.height = "auto";
            e.target.style.height = e.target.scrollHeight + "px";
          }}
          onKeyDown={(e) => {
            if (
              e.key === "Enter" &&
              !e.shiftKey &&
              !e.nativeEvent.isComposing &&
              !matchMedia("(pointer: coarse)").matches
            ) {
              e.preventDefault();
              send();
            }
          }}
          placeholder={L(
            "Ask about a result, a receipt, or media safety…",
            "ফলাফল, রসিদ বা নিরাপদে মিডিয়া শেয়ার নিয়ে জিজ্ঞাসা করুন…",
          )}
        />
        <div className="flex items-center gap-2">
          <input
            hidden
            ref={picker}
            type="file"
            accept={ACCEPT}
            onChange={(e) => {
              void choose(e.target.files?.[0]);
              e.target.value = "";
            }}
          />
          <button
            className="inline-flex items-center gap-2 rounded-full border px-3 py-2 text-xs hover:bg-muted"
            onClick={() => picker.current?.click()}
          >
            <Paperclip size={16} />
            {L("Preview file", "ফাইল প্রিভিউ")}
          </button>
          <span className="ml-auto text-xs text-muted-foreground">
            {draft.length > 3500 && draft.length + "/4000"}
          </span>
          <button
            className="grid size-10 place-items-center rounded-full bg-primary text-primary-foreground disabled:opacity-50"
            aria-label={busy ? L("Stop generating", "থামান") : L("Send message", "পাঠান")}
            disabled={!busy && (disabled || !draft.trim())}
            onClick={busy ? stop : send}
          >
            {busy ? <Square size={15} fill="currentColor" /> : <ArrowUp size={20} />}
          </button>
        </div>
      </div>
      <p className="mt-2 flex justify-center gap-1.5 text-center text-xs text-muted-foreground">
        <LockKeyhole size={13} className="shrink-0" />
        {L(
          "Chat sends text. Upload separately to check the price.",
          "চ্যাটে শুধু লেখা যায়। খরচ জানতে আলাদাভাবে আপলোড করুন।",
        )}
      </p>
    </div>
  );
}

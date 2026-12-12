import { MessageSquare, SquarePen, Trash2, Coins, RefreshCw } from "lucide-react";
import { Link } from "@tanstack/react-router";
import { useQuery } from "@tanstack/react-query";
import { useServerFn } from "@tanstack/react-start";
import { getWallet } from "@/lib/pricing.functions";
import type { Conversation } from "@/agent/chat";
import { useLabel } from "./client";

export function CreditBalance({
  balance,
  unlimited,
  error,
  reload,
}: {
  balance?: number;
  unlimited?: boolean;
  error: boolean;
  reload: () => void;
}) {
  const L = useLabel();
  return (
    <div className="rounded-2xl border bg-background p-4 text-sm">
      <div className="flex items-center gap-2">
        <Coins size={16} className="text-highlight" />
        {L("Credits", "ক্রেডিট")}
        <strong className="ml-auto">
          {error ? L("Unavailable", "দেখা যাচ্ছে না") : unlimited ? "∞" : (balance ?? "…")}
        </strong>
        <button aria-label={L("Refresh balance", "ব্যালেন্স দেখুন")} onClick={reload}>
          <RefreshCw size={13} />
        </button>
      </div>
      <div className="mt-1 text-xs text-muted-foreground">
        {L("Chat uses 0 analysis credits", "চ্যাটে বিশ্লেষণের ক্রেডিট কাটে না")}
      </div>
    </div>
  );
}
export function ConversationSidebar({
  user,
  items,
  active,
  choose,
  remove,
  loading,
}: {
  user: string;
  items: Conversation[];
  active?: string;
  choose: (id?: string) => void;
  remove: (id: string) => void;
  loading: boolean;
}) {
  const L = useLabel(),
    wallet = useServerFn(getWallet);
  const q = useQuery({
    queryKey: ["agent-wallet", user],
    queryFn: () => wallet(),
    enabled: !!user,
    staleTime: 30000,
    retry: 1,
  });
  return (
    <div className="flex h-full flex-col gap-4 p-4">
      <button
        className="mt-2 flex items-center gap-2 rounded-xl bg-primary px-4 py-3 text-sm font-medium text-primary-foreground hover:brightness-110"
        onClick={() => choose()}
      >
        <SquarePen size={17} />
        {L("New conversation", "নতুন কথোপকথন")}
      </button>
      <p className="px-2 pt-3 text-xs font-medium uppercase tracking-wider text-muted-foreground">
        {L("Recent chats", "সাম্প্রতিক চ্যাট")}
      </p>
      <div className="min-h-0 flex-1 overflow-y-auto">
        {!items.length && (
          <p className="px-2 text-sm leading-6 text-muted-foreground">
            {loading
              ? "…"
              : L("Your conversations will appear here.", "আপনার চ্যাট এখানে দেখা যাবে।")}
          </p>
        )}
        {items.map((c) => (
          <div
            key={c.id}
            className={
              "my-1 flex items-center rounded-xl p-2 hover:bg-muted " +
              (c.id === active ? "bg-muted" : "")
            }
          >
            <button
              className="flex min-w-0 flex-1 items-center gap-2 text-left text-sm"
              onClick={() => choose(c.id)}
            >
              <MessageSquare className="shrink-0 text-muted-foreground" size={15} />
              <span className="truncate">{c.title || L("New chat", "নতুন চ্যাট")}</span>
            </button>
            <button
              className="p-1.5 text-muted-foreground hover:text-destructive"
              onClick={() => remove(c.id)}
              aria-label={L("Delete conversation", "চ্যাট মুছুন")}
            >
              <Trash2 size={14} />
            </button>
          </div>
        ))}
      </div>
      {user ? (
        <CreditBalance {...q.data} error={q.isError} reload={() => void q.refetch()} />
      ) : (
        <Link to="/login" search={{ next: "/agent" }} className="text-sm underline">
          {L("Sign in for history", "ইতিহাস দেখতে সাইন ইন করুন")}
        </Link>
      )}
    </div>
  );
}

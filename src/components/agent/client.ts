import { supabase } from "@/integrations/supabase/client";
import { IMAGE_MAX_BYTES, IMAGE_TYPES, validateVideo } from "@/lib/analyzeClient";
import { ALLOWED_VIDEO_TYPE, WEB_MAX_BYTES } from "@/lib/apiLimits";
import { useLang, t } from "@/lib/i18n";
export function useLabel() {
  const { lang } = useLang();
  return (en: string, bn: string) => t(en, bn, lang);
}
export async function api(
  user: string,
  path: string,
  method = "GET",
  input?: unknown,
  signal?: AbortSignal,
) {
  const {
    data: { session },
  } = await supabase.auth.getSession();
  if (!session || session.user.id !== user) throw Error("UNAUTHENTICATED");
  const r = await fetch("/api/" + path, {
    method,
    headers: {
      Authorization: "Bearer " + session.access_token,
      "Content-Type": input instanceof File ? input.type : "application/json",
    },
    body: input instanceof File ? input : input ? JSON.stringify(input) : undefined,
    signal,
    cache: "no-store",
  });
  if (!r.ok) throw Error((await r.json().catch(() => ({}))).code || "NETWORK");
  return r;
}
export async function attachmentError(f: File) {
  if (!f.size) return "empty";
  if (IMAGE_TYPES.includes(f.type)) return f.size > IMAGE_MAX_BYTES ? "image" : null;
  if (!ALLOWED_VIDEO_TYPE.test(f.type) && !(f.type === "" && /\.(mp4|mov|webm)$/i.test(f.name)))
    return "type";
  if (f.size > WEB_MAX_BYTES) return "video";
  return (await validateVideo(f)) ? "video" : null;
}

import { WEB_MAX_BYTES } from "./apiLimits";
import { inspectClip } from "@/agent/media.server";
import { getPricing, quoteUpload } from "./pricing.server";
import { quote } from "./pricingEngine";

// Bound actual bytes even for a chunked body or a dishonest Content-Length.
export async function boundedBytes(request: Request, cap: number) {
  const reader = request.body?.getReader();
  if (!reader) throw Error("MEDIA");
  const chunks: Uint8Array[] = [];
  let length = 0;
  try {
    for (;;) {
      const { value, done } = await reader.read();
      if (done) break;
      length += value.byteLength;
      if (length > cap) {
        await reader.cancel().catch(() => {});
        throw new RangeError("MEDIA");
      }
      if (value.length) chunks.push(value);
    }
    const result = new Uint8Array(length);
    let offset = 0;
    for (const chunk of chunks) {
      result.set(chunk, offset);
      offset += chunk.length;
    }
    return result;
  } finally {
    reader.releaseLock();
  }
}
export async function uploadForm(request: Request) {
  const type = request.headers.get("content-type") ?? "";
  if (!/^multipart\/form-data;/i.test(type)) throw Error("MEDIA");
  const bytes = await boundedBytes(request, WEB_MAX_BYTES + 128 * 1024);
  return new Response(bytes, { headers: { "content-type": type } }).formData();
}
export async function inspectUpload(file: File, form: FormData) {
  const meta = await inspectClip(new Uint8Array(await file.arrayBuffer()), file.type || undefined);
  // Both image adapters generate short, downscaled WebM clips.
  if (
    form.get("media_kind") === "image" &&
    (meta.mime !== "video/webm" || meta.seconds > 4 || Math.max(meta.width, meta.height) > 960)
  )
    throw Error("MEDIA");
  return meta;
}
export async function measuredQuote(
  file: File,
  form: FormData,
  meta: Awaited<ReturnType<typeof inspectUpload>>,
) {
  if (form.get("media_kind") === "image") return quoteUpload(file, form);
  return quote(await getPricing(), {
    kind: "video",
    width: meta.width,
    height: meta.height,
    seconds: meta.seconds,
    bytes: file.size,
  });
}

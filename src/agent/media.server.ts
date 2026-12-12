import { Input, BufferSource, WEBM, MP4, QTFF, EncodedPacketSink } from "mediabunny";
import { WEB_MAX_BYTES, WEB_MAX_SECONDS } from "@/lib/apiLimits";
import { sha256Hex } from "@/lib/receiptCrypto";
import { quote, type PricingRules } from "@/lib/pricingEngine";

export async function validateClip(bytes: Uint8Array, mime: string, rules: PricingRules) {
  if (!bytes.length || bytes.length > WEB_MAX_BYTES) throw Error("MEDIA");
  const input = new Input({ source: new BufferSource(bytes), formats: [WEBM, QTFF, MP4] });
  try {
    const format = await input.getFormat();
    if (
      mime !== (format === WEBM ? "video/webm" : format === QTFF ? "video/quicktime" : "video/mp4")
    )
      throw Error();
    const tracks = await input.getVideoTracks();
    const video = tracks[0];
    if (
      tracks.length !== 1 ||
      !["avc", "hevc", "vp8", "vp9", "av1"].includes((await video.getCodec()) ?? "")
    )
      throw Error();
    const width = await video.getDisplayWidth(),
      height = await video.getDisplayHeight();
    const seconds = (await input.computeDuration()) - Math.min(0, await input.getFirstTimestamp());
    if (
      !(seconds > 0 && seconds <= WEB_MAX_SECONDS) ||
      !(await new EncodedPacketSink(video).getFirstPacket())?.byteLength
    )
      throw Error();
    const q = quote(rules, { kind: "video", width, height, seconds, bytes: bytes.length });
    if (!q.ok || !Number.isSafeInteger(q.credits) || q.credits <= 0) throw Error();
    return { hash: await sha256Hex(bytes), cost: q.credits, bytes: bytes.length, seconds, mime };
  } catch {
    throw Error("MEDIA");
  } finally {
    input.dispose();
  }
}

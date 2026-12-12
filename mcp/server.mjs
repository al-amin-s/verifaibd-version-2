import { StdioServerTransport } from "@modelcontextprotocol/sdk/server/stdio.js";
import { open } from "node:fs/promises";
import { extname } from "node:path";
import { API_MAX_BYTES } from "../src/lib/apiLimits.ts";
import { createAgent } from "./agent.mjs";

const { VERIFAI_ORIGIN, VERIFAI_API_KEY, VERIFAI_VIDEO, VERIFAI_MAX_CREDITS } = process.env;
async function loadVideo() {
  const ext = extname(VERIFAI_VIDEO).toLowerCase();
  const type = new Map([
    [".mp4", "video/mp4"],
    [".mov", "video/quicktime"],
    [".webm", "video/webm"],
  ]).get(ext);
  if (!type) throw Error();
  const handle = await open(VERIFAI_VIDEO, "r");
  try {
    const stat = await handle.stat();
    if (!stat.isFile() || !stat.size || stat.size > API_MAX_BYTES) throw Error();
    const bytes = Buffer.alloc(stat.size);
    let offset = 0;
    while (offset < bytes.length) {
      const { bytesRead } = await handle.read(bytes, offset, bytes.length - offset, offset);
      if (!bytesRead) throw Error();
      offset += bytesRead;
    }
    return new File([bytes], "clip" + ext, { type });
  } finally {
    await handle.close();
  }
}
const budget = Number(VERIFAI_MAX_CREDITS);
await createAgent({
  origin: VERIFAI_ORIGIN,
  apiKey: VERIFAI_API_KEY,
  budget: Number.isSafeInteger(budget) && budget >= 0 ? budget : -1,
  loadVideo: VERIFAI_VIDEO ? loadVideo : undefined,
}).connect(new StdioServerTransport());

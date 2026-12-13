import { readFileSync } from "node:fs";
import { expect, it } from "vitest";
import { boundedBytes, inspectUpload, uploadForm } from "../upload.server";

it("bounds streamed bytes independently of declared length", async () => {
  const request = new Request("https://fixture.invalid", {
    method: "POST",
    body: "12345",
    headers: { "content-length": "1" },
  });
  await expect(boundedBytes(request, 4)).rejects.toThrow("MEDIA");
});

it.each([
  ["mp4", "video/mp4"],
  ["mov", "video/quicktime"],
  ["webm", "video/webm"],
])("checks multipart %s before billing despite supplied duration", async (ext, type) => {
  const form = new FormData();
  form.set("video_seconds", "20");
  form.set("file", new File([readFileSync("tests/media/test." + ext)], "clip." + ext, { type }));
  const parsed = await uploadForm(
    new Request("https://fixture.invalid", { method: "POST", body: form }),
  );
  const meta = await inspectUpload(parsed.get("file") as File, parsed);
  expect(meta.seconds).toBeCloseTo(1, 1);
  expect(meta.mime).toBe(type);
});

it("rejects overlong, wrong-container and mislabeled image uploads", async () => {
  const form = new FormData();
  form.set("video_seconds", "1");
  const mp4 = (path: string, type = "video/mp4") =>
    new File([readFileSync("tests/media/" + path)], path, { type });
  await expect(inspectUpload(mp4("long.mp4"), form)).rejects.toThrow("MEDIA");
  await expect(inspectUpload(mp4("test.mp4", "video/webm"), form)).rejects.toThrow("MEDIA");
  form.set("media_kind", "image");
  await expect(inspectUpload(mp4("test.mp4"), form)).rejects.toThrow("MEDIA");
});

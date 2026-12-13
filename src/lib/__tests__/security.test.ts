import { it, expect, vi, afterEach } from "vitest";
import { readFileSync } from "node:fs";
import { runInNewContext } from "node:vm";
import { serverCredentials } from "../../integrations/supabase/client.server";
import { checkBrowserEnv } from "../checkBrowserEnv";
afterEach(() => {
  vi.unstubAllEnvs();
});
it("uses the secret first, allows legacy fallback and fails closed", () => {
  vi.stubEnv("SUPABASE_URL", "https://example.invalid");
  vi.stubEnv("SUPABASE_SECRET_KEY", "sb_secret_dummy");
  vi.stubEnv("SUPABASE_SERVICE_ROLE_KEY", "legacy");
  expect(serverCredentials().key).toBe("sb_secret_dummy");
  vi.stubEnv("SUPABASE_SECRET_KEY", "");
  expect(serverCredentials().key).toBe("legacy");
  vi.stubEnv("SUPABASE_SERVICE_ROLE_KEY", "");
  expect(serverCredentials).toThrow(/Missing/);
  vi.stubEnv("SUPABASE_SECRET_KEY", "sb_publishable_fixture");
  expect(serverCredentials).toThrow(/invalid/);
});
it("denies privileged browser bindings", () => {
  expect(() =>
    checkBrowserEnv({ VITE_SUPABASE_PUBLISHABLE_KEY: "sb_publishable_dummy" }),
  ).not.toThrow();
  for (const val of [
    "sb_secret_dummy",
    "postgresql://example.invalid",
    "eyJ." + btoa(JSON.stringify({ role: "service_role" })) + ".x",
  ])
    expect(() => checkBrowserEnv({ VITE_PUBLIC: val })).toThrow();
  expect(() => checkBrowserEnv({ VITE_SUPABASE_SECRET_KEY: "fixture" })).toThrow();
});
it.each(["analyze-video", "forensic-explain"])("retires %s without any provider calls", (name) => {
  const source = readFileSync("supabase/functions/" + name + "/index.ts", "utf8");
  const config = readFileSync("supabase/config.toml", "utf8");
  expect(config).toContain("[functions." + name + "]\nenabled = false\nverify_jwt = true");
  const fetch = vi.fn();
  const serve = vi.fn();
  runInNewContext(source, { Response, fetch, Deno: { serve } });
  const handler = serve.mock.calls[0][0];
  expect(handler(new Request("https://example.invalid")).status).toBe(401);
  expect(
    handler(new Request("https://example.invalid", { headers: { authorization: "Bearer dummy" } }))
      .status,
  ).toBe(410);
  expect(fetch).not.toHaveBeenCalled();
});

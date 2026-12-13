import { createHmac, randomUUID } from "node:crypto";
import { afterEach, expect, it, vi } from "vitest";
import { verifyWebhook } from "../paddle.server";
import { grantFor } from "../billing";

afterEach(() => {
  vi.unstubAllEnvs();
});

it("verifies local Paddle deliveries, rejects stale and altered bodies, and preserves replay keys", async () => {
  const secret = randomUUID();
  vi.stubEnv("PAYMENTS_SANDBOX_WEBHOOK_SECRET", secret);
  vi.stubEnv("PADDLE_SANDBOX_API_KEY", "fixture");
  vi.stubEnv("LOVABLE_API_KEY", "fixture");
  const ts = Math.floor(Date.now() / 1000);
  const body = JSON.stringify({
    event_id: "evt_fixture",
    event_type: "transaction.completed",
    occurred_at: new Date().toISOString(),
    notification_id: "ntf_fixture",
    data: { id: "txn_fixture", items: [], payments: [] },
  });
  const delivery = (stamp: number, payload = body) => {
    const signature = createHmac("sha256", secret)
      .update(stamp + ":" + body)
      .digest("hex");
    return verifyWebhook(
      new Request("https://example.invalid/", {
        method: "POST",
        headers: { "paddle-signature": "ts=" + stamp + ";h1=" + signature },
        body: payload,
      }),
      "sandbox",
    );
  };
  const keys = [];
  for (let i = 0; i < 2; i++) {
    const event = await delivery(ts);
    expect(event.eventId).toBe("evt_fixture");
    keys.push(
      grantFor("sandbox", { id: (event.data as { id: string }).id }, ["credits_50_once"]).key,
    );
  }
  expect(keys).toEqual(["paddle:sandbox:txn_fixture", "paddle:sandbox:txn_fixture"]);
  await expect(delivery(ts - 60)).rejects.toThrow();
  await expect(delivery(ts, body + " ")).rejects.toThrow();
});

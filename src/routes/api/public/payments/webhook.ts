import { createFileRoute } from "@tanstack/react-router";
import { creditsForItems, grantFor } from "@/lib/billing";

type Env = "sandbox" | "live";

async function admin() {
  return (await import("@/integrations/supabase/client.server")).supabaseAdmin;
}

async function handle(req: Request, env: Env) {
  const { verifyWebhook, EventName } = await import("@/lib/paddle.server");
  const event = await verifyWebhook(req, env);
  if (
    !(
      [
        EventName.SubscriptionCreated,
        EventName.SubscriptionUpdated,
        EventName.SubscriptionCanceled,
        EventName.TransactionPaymentFailed,
        EventName.TransactionCompleted,
      ] as string[]
    ).includes(event.eventType)
  )
    return;
  const db = await admin();
  const d = event.data as unknown as {
    id: string;
    status: string;
    customerId: string;
    subscriptionId?: string | null;
    customData?: { userId?: string; teamId?: string } | null;
    items?: Array<{
      price?: { importMeta?: { externalId?: string } };
      product?: { importMeta?: { externalId?: string } };
      quantity?: number;
    }>;
    currentBillingPeriod?: { startsAt?: string; endsAt?: string };
    billingPeriod?: { startsAt?: string; endsAt?: string };
    scheduledChange?: { action?: string };
  };
  if (
    !("id" in d) ||
    !d.id ||
    !event.eventId ||
    !event.occurredAt ||
    !Number.isFinite(Date.parse(event.occurredAt))
  )
    throw Error("INVALID_EVENT");
  switch (event.eventType) {
    case EventName.SubscriptionCreated: {
      const userId = d.customData?.userId;
      const item = d.items?.[0];
      const priceId = item?.price?.importMeta?.externalId,
        productId = item?.product?.importMeta?.externalId;
      if (!userId || !priceId || !productId) return;
      await db
        .from("subscriptions")
        .upsert(
          {
            user_id: userId,
            paddle_subscription_id: d.id,
            paddle_customer_id: d.customerId,
            product_id: productId,
            price_id: priceId,
            status: d.status,
            current_period_start: d.currentBillingPeriod?.startsAt,
            current_period_end: d.currentBillingPeriod?.endsAt,
            environment: env,
            updated_at: event.occurredAt,
          },
          { onConflict: "paddle_subscription_id", ignoreDuplicates: true },
        )
        .throwOnError();
      return;
    }
    case EventName.SubscriptionUpdated:
      if (
        !(
          await db
            .from("subscriptions")
            .update({
              status: d.status,
              current_period_start: d.currentBillingPeriod?.startsAt,
              current_period_end: d.currentBillingPeriod?.endsAt,
              cancel_at_period_end: d.scheduledChange?.action === "cancel",
              updated_at: event.occurredAt,
            })
            .eq("paddle_subscription_id", d.id)
            .eq("environment", env)
            .select("id")
            .throwOnError()
        ).data.length
      )
        throw Error("SUBSCRIPTION_MISSING");
      return;
    case EventName.TransactionPaymentFailed: {
      const { error } = await db
        .from("abuse_flags")
        .insert({ kind: "payment_failed", detail: `${env}:${event.eventId}` });
      if (error && error.code !== "23505") throw error;
      return;
    }
    case EventName.SubscriptionCanceled:
      if (
        !(
          await db
            .from("subscriptions")
            .update({ status: "canceled", updated_at: event.occurredAt })
            .eq("paddle_subscription_id", d.id)
            .eq("environment", env)
            .select("id")
            .throwOnError()
        ).data.length
      )
        throw Error("SUBSCRIPTION_MISSING");
      return;
    case EventName.TransactionCompleted: {
      const userId = d.customData?.userId;
      if (!userId) return;
      const items = (d.items ?? []).map((i) => ({
        priceId: i.price?.importMeta?.externalId,
        quantity: i.quantity,
      }));
      if (
        items.some(
          ({ quantity }) => quantity != null && (!Number.isSafeInteger(quantity) || quantity < 1),
        )
      )
        throw Error("INVALID_QUANTITY");
      const credits = creditsForItems(items);
      if (!Number.isSafeInteger(credits)) throw Error("INVALID_AMOUNT");
      if (credits <= 0) return;
      const g = grantFor(
        env,
        {
          id: d.id,
          subscriptionId: d.subscriptionId,
          periodStart: d.billingPeriod?.startsAt,
          periodEnd: d.billingPeriod?.endsAt,
        },
        items.map((i) => i.priceId ?? ""),
      );
      const key = g.key;
      const teamId = d.customData?.teamId;
      if (teamId) {
        if (
          (
            await db.rpc("org_purchase", {
              _team: teamId,
              _actor: userId,
              _amount: credits,
              _key: key,
            })
          ).error
        )
          throw new Error("CREDIT_GRANT_FAILED");
      } else if (
        (
          await db.rpc("grant_credits_src", {
            _user: userId,
            _amount: credits,
            _reason: "purchase",
            _note: `${env === "sandbox" ? "test" : "live"} ${g.source === "subscription" ? "plan credits" : "purchase"}`,
            _key: key,
            _source: g.source,
            _expires: g.expiresAt as string,
          })
        ).error
      )
        throw new Error("CREDIT_GRANT_FAILED");
      return;
    }
  }
}

export const Route = createFileRoute("/api/public/payments/webhook")({
  staticData: { sitemap: false },
  server: {
    handlers: {
      POST: async ({ request }) => {
        const env = (
          new URL(request.url).searchParams.get("env") === "live" ? "live" : "sandbox"
        ) as Env;
        try {
          await handle(request, env);
          return Response.json({ received: true });
        } catch {
          console.error("Payment webhook failed");
          return new Response("Webhook error", { status: 500 });
        }
      },
    },
  },
});

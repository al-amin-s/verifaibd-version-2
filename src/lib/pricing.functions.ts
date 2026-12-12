import { createServerFn } from "@tanstack/react-start";
import { requireSupabaseAuth } from "@/integrations/supabase/auth-middleware";

/** Public: pricing rules are not secret and power the pre-upload estimate. */
export const getPricingRules = createServerFn({ method: "GET" }).handler(async () => {
  const { getPricing } = await import("@/lib/pricing.server");
  return getPricing();
});

export const getWallet = createServerFn({ method: "GET" })
  .middleware([requireSupabaseAuth])
  .handler(async ({ context }) => {
    const { supabaseAdmin } = await import("@/integrations/supabase/client.server");
    const { isUnlimited } = await import("@/lib/credits.server");
    if (await isUnlimited(context.userId)) return { balance: 999999, unlimited: true };
    const { data, error } = await supabaseAdmin.rpc("credit_balance", { _user: context.userId });
    if (error) throw new Error("CREDIT_READ_FAILED");
    return { unlimited: false, balance: Math.max(0, (data as number) ?? 0) };
  });

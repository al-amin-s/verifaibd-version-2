export function checkBrowserEnv(env: Record<string, string>) {
  for (const [name, raw] of Object.entries(env)) {
    if (!name.startsWith("VITE_")) continue;
    const value = raw.trim();
    let privileged = /sb_secret_|postgres(?:ql)?:\/\//i.test(value);
    if (value.startsWith("eyJ")) {
      try {
        const claims = JSON.parse(atob(value.split(".")[1].replace(/-/g, "+").replace(/_/g, "/")));
        privileged ||= claims.role === "service_role";
      } catch {
        if (name === "VITE_SUPABASE_PUBLISHABLE_KEY") privileged = true;
      }
    }
    if (
      privileged ||
      /SERVICE_ROLE|SECRET|DATABASE_URL|DB_PASSWORD|SIGNING_SEED|SUPABASE_ACCESS_TOKEN/i.test(name)
    )
      throw Error("Privileged configuration cannot be bundled for browsers");
  }
}

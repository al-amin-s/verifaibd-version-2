// Retired. No callers in the application. Zero provider calls for every identity.
Deno.serve(
  (request) =>
    new Response(null, {
      status: request.headers.has("authorization") ? 410 : 401,
      headers: { "Cache-Control": "no-store" },
    }),
);

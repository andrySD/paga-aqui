import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "jsr:@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

function jsonResponse(
  body: Record<string, unknown>,
  status: number,
): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (req.method !== "POST") {
    return jsonResponse({ code: "method_not_allowed" }, 405);
  }

  const authHeader = req.headers.get("Authorization");
  if (!authHeader) {
    return jsonResponse({ code: "unauthorized" }, 401);
  }

  const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
  const anonKey = Deno.env.get("SUPABASE_ANON_KEY") ?? "";
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";

  const userClient = createClient(supabaseUrl, anonKey, {
    global: { headers: { Authorization: authHeader } },
  });

  const {
    data: { user },
    error: userError,
  } = await userClient.auth.getUser();
  if (userError || !user) {
    return jsonResponse({ code: "unauthorized" }, 401);
  }

  let hidePlaces = false;
  try {
    const body = await req.json();
    hidePlaces = body?.hide_places === true;
  } catch {
    hidePlaces = false;
  }

  const admin = createClient(supabaseUrl, serviceRoleKey);

  let placesHidden = false;
  if (hidePlaces) {
    const { error: hideError } = await admin
      .from("places")
      .update({ is_hidden: true })
      .eq("created_by", user.id);
    if (hideError) {
      console.error("delete-account hide failed", hideError);
      return jsonResponse({ code: "hide_places_failed" }, 500);
    }
    placesHidden = true;
  }

  const { error: deleteError } = await admin.auth.admin.deleteUser(user.id);
  if (deleteError) {
    console.error("delete-account auth delete failed", deleteError);
    return jsonResponse(
      { code: "delete_account_failed", places_hidden: placesHidden },
      500,
    );
  }

  return jsonResponse({ ok: true }, 200);
});

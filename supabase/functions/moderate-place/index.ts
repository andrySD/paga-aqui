import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "jsr:@supabase/supabase-js@2";
import { tallyContentBlockedReject } from "./ban_on_reject.ts";
import { runModerationCascade } from "./cascade.ts";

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

type PlaceAction = "insert" | "update";

type RequestBody = {
  action?: PlaceAction;
  title?: unknown;
  description?: unknown;
  lat?: unknown;
  lng?: unknown;
  types?: unknown;
  id?: unknown;
};

function isValidTypes(types: unknown): types is string[] {
  return (
    Array.isArray(types) &&
    types.every((t) => typeof t === "string")
  );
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
  // Edge Function secrets (Dashboard / `supabase secrets set`) are injected here.
  const openaiApiKey = Deno.env.get("OPENAI_API_KEY") ?? "";
  const geminiApiKey = Deno.env.get("GEMINI_API_KEY") ?? "";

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

  const admin = createClient(supabaseUrl, serviceRoleKey);

  const { data: moderationRow } = await admin
    .from("user_moderation")
    .select("banned_at")
    .eq("user_id", user.id)
    .maybeSingle();
  if (moderationRow?.banned_at) {
    console.log(
      JSON.stringify({
        event: "moderate-place user_banned",
        user_id: user.id,
        user_email: user.email ?? null,
        reason: "already_banned",
      }),
    );
    return jsonResponse({ code: "user_banned" }, 403);
  }

  let body: RequestBody;
  try {
    body = await req.json() as RequestBody;
  } catch {
    return jsonResponse({ code: "validation_error", reasons: ["other"] }, 400);
  }

  const action = body.action;
  if (action !== "insert" && action !== "update") {
    return jsonResponse({ code: "validation_error", reasons: ["other"] }, 400);
  }

  const lat = typeof body.lat === "number" ? body.lat : Number(body.lat);
  const lng = typeof body.lng === "number" ? body.lng : Number(body.lng);
  if (!Number.isFinite(lat) || !Number.isFinite(lng)) {
    return jsonResponse({ code: "validation_error", reasons: ["other"] }, 400);
  }

  const types = body.types === undefined || body.types === null
    ? []
    : body.types;
  if (!isValidTypes(types)) {
    return jsonResponse({ code: "validation_error", reasons: ["other"] }, 400);
  }

  if (action === "update") {
    if (typeof body.id !== "string" || !body.id) {
      return jsonResponse({ code: "validation_error", reasons: ["other"] }, 400);
    }
  }

  const cascade = await runModerationCascade(body.title, body.description, {
    openaiApiKey,
    geminiApiKey,
  });

  if (cascade.decision === "reject") {
    let banned = false;
    let rejectCount: number | null = null;
    if (cascade.code === "content_blocked") {
      const tally = await tallyContentBlockedReject(admin, user.id);
      rejectCount = tally.rejectCount;
      if (tally.kind === "banned") {
        banned = true;
      }
    }

    console.log(
      JSON.stringify({
        event: banned ? "moderate-place user_banned" : "moderate-place reject",
        user_id: user.id,
        user_email: user.email ?? null,
        action,
        code: banned ? "user_banned" : cascade.code,
        reasons: cascade.reasons,
        fields: cascade.fields,
        source: cascade.source,
        httpStatus: banned ? 403 : cascade.httpStatus,
        reject_count: rejectCount,
        title: cascade.title,
        description: cascade.description,
        place_id: action === "update" ? body.id : null,
      }),
    );

    if (banned) {
      return jsonResponse({ code: "user_banned" }, 403);
    }

    return jsonResponse(
      {
        code: cascade.code,
        reasons: cascade.reasons,
        fields: cascade.fields,
      },
      cascade.httpStatus,
    );
  }

  console.log(
    JSON.stringify({
      event: "moderate-place allow",
      user_id: user.id,
      user_email: user.email ?? null,
      action,
      needs_review: cascade.needsReview,
      title: cascade.title,
      description: cascade.description,
      place_id: action === "update" ? body.id : null,
    }),
  );

  if (action === "insert") {
    const { data, error } = await admin
      .from("places")
      .insert({
        title: cascade.title,
        description: cascade.description,
        lat,
        lng,
        created_by: user.id,
        is_hidden: false,
        needs_review: cascade.needsReview,
        types,
      })
      .select()
      .single();
    if (error || !data) {
      console.error("moderate-place insert failed", error);
      return jsonResponse({ code: "write_failed" }, 500);
    }
    return jsonResponse({ place: data }, 200);
  }

  const placeId = body.id as string;
  const { data: existing, error: existingError } = await admin
    .from("places")
    .select("id, created_by")
    .eq("id", placeId)
    .maybeSingle();

  if (existingError) {
    console.error("moderate-place ownership check failed", existingError);
    return jsonResponse({ code: "write_failed" }, 500);
  }
  if (!existing || existing.created_by !== user.id) {
    return jsonResponse({ code: "forbidden" }, 403);
  }

  const { data, error } = await admin
    .from("places")
    .update({
      title: cascade.title,
      description: cascade.description,
      lat,
      lng,
      types,
      needs_review: cascade.needsReview,
    })
    .eq("id", placeId)
    .eq("created_by", user.id)
    .select()
    .single();

  if (error || !data) {
    console.error("moderate-place update failed", error);
    return jsonResponse({ code: "write_failed" }, 500);
  }
  return jsonResponse({ place: data }, 200);
});

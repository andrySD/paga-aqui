/** Outcome of tallying a content_blocked reject toward a ban. */
export type BanTallyResult =
  | { kind: "under_threshold"; rejectCount: number }
  | { kind: "banned"; rejectCount: number; justBanned: boolean };

/** Minimal admin surface used for ban tally / hide / Auth ban. */
// deno-lint-ignore no-explicit-any
export type BanAdminClient = any;

type RpcRow = {
  reject_count?: number;
  just_banned?: boolean;
  is_banned?: boolean;
};

/**
 * Increment content_blocked tally. When count exceeds 5, hide places and
 * permanently ban the Auth user (GoTrue ban_duration ~100 years).
 */
export async function tallyContentBlockedReject(
  admin: BanAdminClient,
  userId: string,
): Promise<BanTallyResult> {
  const { data, error } = await admin.rpc(
    "increment_content_reject_and_maybe_ban",
    { p_user_id: userId },
  );
  if (error) {
    console.error("moderate-place ban tally rpc failed", error);
    // Fail-soft on tally: treat as under threshold so user still gets
    // content_blocked (not a silent allow).
    return { kind: "under_threshold", rejectCount: 0 };
  }

  const row = normalizeRpcRow(data);
  const rejectCount = row.reject_count ?? 0;
  const isBanned = row.is_banned === true;
  const justBanned = row.just_banned === true;

  if (!isBanned) {
    return { kind: "under_threshold", rejectCount };
  }

  if (justBanned) {
    const { error: hideError } = await admin
      .from("places")
      .update({ is_hidden: true })
      .eq("created_by", userId);
    if (hideError) {
      console.error("moderate-place ban hide places failed", hideError);
    }

    const { error: banError } = await admin.auth.admin.updateUserById(userId, {
      // GoTrue permanent-ish ban (~100 years).
      ban_duration: "876000h",
    });
    if (banError) {
      console.error("moderate-place auth ban failed", banError);
    }
  }

  return { kind: "banned", rejectCount, justBanned };
}

function normalizeRpcRow(data: unknown): RpcRow {
  if (Array.isArray(data) && data.length > 0) {
    return (data[0] ?? {}) as RpcRow;
  }
  if (data && typeof data === "object") {
    return data as RpcRow;
  }
  return {};
}

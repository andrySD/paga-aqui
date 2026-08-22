import { assertEquals } from "https://deno.land/std@0.224.0/assert/mod.ts";
import { tallyContentBlockedReject } from "./ban_on_reject.ts";

type RpcResult = {
  reject_count: number;
  just_banned: boolean;
  is_banned: boolean;
};

function makeAdmin(opts: {
  rpcRow: RpcResult | RpcResult[];
  rpcError?: { message: string };
}) {
  let hideCalls = 0;
  let banCalls = 0;
  const admin = {
    hideCalls: () => hideCalls,
    banCalls: () => banCalls,
    rpc: (_fn: string, _args: Record<string, unknown>) => {
      if (opts.rpcError) {
        return Promise.resolve({ data: null, error: opts.rpcError });
      }
      return Promise.resolve({ data: opts.rpcRow, error: null });
    },
    from: (_table: string) => ({
      update: (_values: Record<string, unknown>) => ({
        eq: (_column: string, _value: string) => {
          hideCalls++;
          return Promise.resolve({ error: null });
        },
      }),
    }),
    auth: {
      admin: {
        updateUserById: (
          _id: string,
          _attrs: { ban_duration: string },
        ) => {
          banCalls++;
          return Promise.resolve({ error: null });
        },
      },
    },
  };
  return admin;
}

Deno.test("tally: under threshold does not hide or ban", async () => {
  const admin = makeAdmin({
    rpcRow: { reject_count: 5, just_banned: false, is_banned: false },
  });
  const result = await tallyContentBlockedReject(admin, "user-1");
  assertEquals(result, { kind: "under_threshold", rejectCount: 5 });
  assertEquals(admin.hideCalls(), 0);
  assertEquals(admin.banCalls(), 0);
});

Deno.test("tally: 6th reject just_banned hides places and bans Auth", async () => {
  const admin = makeAdmin({
    rpcRow: { reject_count: 6, just_banned: true, is_banned: true },
  });
  const result = await tallyContentBlockedReject(admin, "user-1");
  assertEquals(result, {
    kind: "banned",
    rejectCount: 6,
    justBanned: true,
  });
  assertEquals(admin.hideCalls(), 1);
  assertEquals(admin.banCalls(), 1);
});

Deno.test("tally: already banned skips hide/ban side effects", async () => {
  const admin = makeAdmin({
    rpcRow: { reject_count: 6, just_banned: false, is_banned: true },
  });
  const result = await tallyContentBlockedReject(admin, "user-1");
  assertEquals(result, {
    kind: "banned",
    rejectCount: 6,
    justBanned: false,
  });
  assertEquals(admin.hideCalls(), 0);
  assertEquals(admin.banCalls(), 0);
});

Deno.test("tally: rpc array row shape works", async () => {
  const admin = makeAdmin({
    rpcRow: [{ reject_count: 3, just_banned: false, is_banned: false }],
  });
  const result = await tallyContentBlockedReject(admin, "user-1");
  assertEquals(result.kind, "under_threshold");
  if (result.kind === "under_threshold") {
    assertEquals(result.rejectCount, 3);
  }
});

Deno.test("tally: rpc failure fails soft to under_threshold", async () => {
  const admin = makeAdmin({
    rpcRow: { reject_count: 0, just_banned: false, is_banned: false },
    rpcError: { message: "db down" },
  });
  const result = await tallyContentBlockedReject(admin, "user-1");
  assertEquals(result, { kind: "under_threshold", rejectCount: 0 });
  assertEquals(admin.hideCalls(), 0);
  assertEquals(admin.banCalls(), 0);
});

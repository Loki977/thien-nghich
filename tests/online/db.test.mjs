import { spawnSync } from "node:child_process";
import { test } from "node:test";
import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { readFileSync } from "node:fs";
import {
  openPool,
  execute,
  login,
  createCharacter,
  resolveBoss,
  finishRaid,
} from "../../services/economy/src/store.ts";
test("PostgreSQL T11 T14 T15 sessions, shop and recovery", async () => {
  assert.equal(process.env.PGHOST, "127.0.0.1");
  assert.equal(process.env.PGUSER, "tn_test");
  const schema = "tn_test_" + randomUUID().replaceAll("-", "");
  let db = openPool(schema);
  const query = (sql, params) => db.query(sql, params).then((r) => r.rows);
  try {
    await query("CREATE SCHEMA " + schema);
    await query(
      readFileSync(new URL("../../services/economy/migrations/001.sql", import.meta.url), "utf8"),
    );
    const users = [];
    for (const id of Array.from({ length: 10 }, (_, i) => String(i + 1))) {
      await createCharacter(db, "1", id, id);
      users.push(await login(db, "1", id, id));
    }
    const [seller, ...buyers] = users;
    await query("UPDATE wallets SET free=1000 WHERE actor<>1");
    await query("UPDATE wallets SET locked=100 WHERE actor=1");
    await query(
      'UPDATE characters SET state=state || \'{"realm":8,"stock":{"forge":1}}\' WHERE actor=1',
    );
    await query(
      "INSERT INTO items(server,uid,owner,template,status,level,failures) VALUES (1,92,1,'blade','BAG',14,14),(1,93,1,'coat','ESCROW',0,0)",
    );
    await query("INSERT INTO listings VALUES(1,93,1,1000,'OPEN')");
    const forge = { op: "Enhance", request: randomUUID(), revision: "0", uid: "92", target: 15 };
    const run = (session, cmd) => execute(db, session, cmd, { sandboxMarket: true });
    const pair = await Promise.all([run(seller, forge), run(seller, forge)]);
    assert.deepEqual(pair[0], pair[1]);
    assert.equal(pair[0].level, 15);
    await assert.rejects(run(seller, { ...forge, target: 14 }), /REQUEST_REUSED/);
    assert.equal((await query("SELECT locked FROM wallets WHERE actor=1"))[0].locked, "25");
    const buy = { op: "BuyListing", uid: "93", revision: "0", request: randomUUID() };
    const race = await Promise.all(buyers.map((b) => run(b, { ...buy, request: randomUUID() })));
    assert.equal(race.filter((x) => x.ok).length, 1);
    assert.equal((await query("SELECT free FROM wallets WHERE actor=1"))[0].free, "940");
    assert.equal((await query("SELECT sum(free) AS balance FROM wallets"))[0].balance, "8940");
    assert.equal(
      (await query("SELECT owner FROM items WHERE uid=93"))[0].owner,
      buyers[race.findIndex((x) => x.ok)].actor,
    );
    await query("UPDATE characters SET capacity=1 WHERE actor=1");
    for (const bot of buyers) {
      const hit = { op: "Kill", event: "spawn:34", target: 1, request: randomUUID() };
      await run(bot, hit);
      await run(bot, { ...hit, request: randomUUID() });
    }
    assert.equal((await query("SELECT count(*) FROM ledger WHERE reason='Kill'"))[0].count, "9");
    const gift = {
      op: "GrantItem",
      event: "trial:1",
      uid: "94",
      template: "blade",
      request: randomUUID(),
    };
    // Terminate the worker immediately after COMMIT without returning a result.
    const worker = spawnSync(
      process.execPath,
      [
        "--input-type=module",
        "-e",
        `
   import {execute,openPool} from "./services/economy/src/store.ts";
   const {session,gift,schema}=JSON.parse(process.env.TN_CRASH_TEST);
   const db=openPool(schema);
   await execute(db,session,gift);
   process.exit(73);
  `,
      ],
      {
        windowsHide: true,
        timeout: 10000,
        env: { ...process.env, TN_CRASH_TEST: JSON.stringify({ session: seller, gift, schema }) },
      },
    );
    assert.equal(worker.status, 73, String(worker.stderr));
    await db.end();
    db = openPool(schema);
    assert.equal((await run(seller, gift)).status, "MAIL");
    await run(seller, { ...gift, request: randomUUID() });
    await run(seller, { op: "Defeat", event: "death:1", request: randomUUID() });
    await run(seller, { op: "TransferZone", target: 2, event: "zone:2", request: randomUUID() });
    assert.equal(
      (await query("SELECT state->>'zone' AS zone FROM characters WHERE actor=1"))[0].zone,
      "2",
    );
    assert.deepEqual(await query("SELECT uid FROM mailbox"), [{ uid: "94" }]);
    assert.equal((await query("SELECT count(*) FROM reward_grants"))[0].count, "1");
    const fresh = await login(db, "1", "1", "1");
    await assert.rejects(run(seller, forge), /LEASE/);
    const shop = { op: "BuyMissing", key: "ore", target: 1, request: randomUUID(), revision: "4" };
    assert.equal((await run(fresh, shop)).error, "INSUFFICIENT_FUNDS");
    assert.equal((await run(fresh, { ...shop, key: "pills", request: randomUUID() })).ok, true);
    assert.equal((await query("SELECT locked FROM wallets WHERE actor=1"))[0].locked, "10");
    assert.equal(
      (await query("SELECT sum(delta) AS sum FROM ledger WHERE currency='free'"))[0].sum,
      "-60",
    );
    const trainee = buyers[0];
    let version;
    for (const key of ["root", "breathe"]) {
      version = (await run(trainee, { op: "Story", event: "q:" + key, key, request: randomUUID() }))
        .revision;
    }
    const enter = await run(trainee, { op: "Cultivate", revision: version, request: randomUUID() });
    assert.equal(enter.guide.quest, "1.2");
    await run(trainee, { op: "Logout", event: "leave1", request: randomUUID() });
    await query(
      "UPDATE characters SET state=jsonb_set(state,'{settled}',to_jsonb(floor(extract(epoch from now()))::bigint-120)) WHERE actor=2",
    );
    const reconnected = await login(db, "1", "2", "2");
    const settled = await run(reconnected, { op: "ClaimOffline", request: randomUUID() });
    assert.equal(settled.energy, 12); // 10 from one kill, 2 from absence
    assert.equal(
      (await run(reconnected, { op: "ClaimOffline", request: randomUUID() })).error,
      "INVALID_STATE",
    );
    const participants = users.map((s) => ({
      id: s.actor,
      instance: "world",
      active: 11,
      last: 1,
      distance: 15,
      level: 10,
      damage: 10,
      healing: 0,
      blocked: 0,
      control: 0,
    }));
    const raid = {
      server: "1",
      spawn: "s1:world:2026-12-22T08",
      instance: "world",
      duration: 100,
      members: participants,
    };
    const rolls = await Promise.all([
      resolveBoss(db, raid),
      resolveBoss(db, { ...raid, members: participants.slice().reverse() }),
    ]);
    assert.deepEqual(rolls[0], rolls[1]);
    assert.equal(rolls[0].eligible.length, 10);
    assert.equal((await query("SELECT count(*) FROM encounters"))[0].count, "1");
    assert.equal((await query("SELECT count(*) FROM boss_grants"))[0].count, "10");
    await query(
      'UPDATE characters SET state=state || \'{"quest":"3.8","stage":11,"realm":6,"objective":0}\' WHERE actor=1',
    );
    const encounter = randomUUID().replaceAll("-", "");
    const outcomes = await Promise.all([
      finishRaid(db, "1", encounter, ["1"]),
      finishRaid(db, "1", encounter, ["1"]),
    ]);
    assert.deepEqual(outcomes[0], outcomes[1]);
    assert.equal(outcomes[0]["1"].shards, 0); // same daily slot as the preceding boss
    assert.equal(outcomes[0]["1"].guide.quest, "3.9");
    assert.deepEqual(await finishRaid(db, "1", randomUUID().replaceAll("-", ""), ["1"]), {});
    await query("UPDATE wallets SET locked=150 WHERE actor=1");
    await query("UPDATE characters SET capacity=3 WHERE actor=1");
    await query("INSERT INTO items(server,uid,owner,template,status) VALUES(1,95,1,'blade','BAG')");
    const transfer = {
      op: "TransferForge",
      uid: "92",
      destination: "95",
      request: randomUUID(),
      revision: outcomes[0]["1"].revision,
    };
    const moved = await run(fresh, transfer);
    assert.deepEqual(await run(fresh, transfer), moved);
    assert.equal(moved.fee, 150);
    assert.deepEqual(
      (await query("SELECT level FROM items WHERE uid IN (92,95) ORDER BY uid")).map((x) => x.level),
      [0, 15],
    );
    const claim = await run(fresh, {
      op: "ClaimMail",
      request: randomUUID(),
      uid: "94",
      revision: moved.revision,
    });
    assert.equal(claim.ok, true);
    assert.equal((await query("SELECT count(*) FROM mailbox"))[0].count, "0");
    console.log("10 bots, 9 buyers, 1 owner, 9 kill grants");
  } finally {
    try {
      await query("DROP SCHEMA IF EXISTS " + schema + " CASCADE");
    } finally {
      await db.end();
    }
  }
});

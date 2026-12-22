import { createSocket } from "node:dgram";
import { spawn } from "node:child_process";
import { randomUUID } from "node:crypto";
import { readFileSync } from "node:fs";
import assert from "node:assert/strict";
import { openPool, createCharacter } from "../../services/economy/src/store.ts";
import { gateway } from "../../services/economy/src/gateway.ts";
assert.equal(process.env.PGHOST, "127.0.0.1");
assert.equal(process.env.PGUSER, "tn_test");
const schema = "tn_test_" + randomUUID().replaceAll("-", "");
const db = openPool(schema),
  secret = randomUUID(),
  tickets = new Map();
const server = gateway(db, secret, tickets);
const mode = process.argv[2];
const play = ["visual", "play"].includes(mode);
const count = play ? Number(process.argv[3] ?? 1) : 10;
assert.ok(Number.isInteger(count) && (!play || (count >= 1 && count <= 3)));
let region;
const sockets = new Map(),
  proxy = createSocket("udp4");
let packets = 0,
  lost = 0,
  closing = false;
function delay(socket, data, port) {
  if (++packets % 50 === 0) {
    lost++;
    return;
  }
  setTimeout(() => {
    if (!closing) socket.send(data, port, "127.0.0.1");
  }, 50);
}
try {
  await db.query("CREATE SCHEMA " + schema);
  await db.query(
    readFileSync(new URL("../../services/economy/migrations/001.sql", import.meta.url), "utf8"),
  );
  for (let i = 1; i <= count; i++) {
    const actor = String(i);
    await createCharacter(db, "1", actor, actor);
    tickets.set(randomUUID(), { server: "1", account: actor, actor });
  }
  await db.query(
    `UPDATE characters SET state=state || jsonb_build_object('quest','3.8','stage',11,'level',19,'sp_level',19,'realm',6,'path',CASE WHEN actor%2=1 THEN 'immortal' ELSE 'divine' END)`,
  );
  await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
  const env = {
    ...process.env,
    TN_KEY: secret,
    TN_PORT: String(server.address().port),
    TN_TICKETS: [...tickets.keys()].join(","),
  };
  env.TN_REJOIN = randomUUID();
  tickets.set(env.TN_REJOIN, { server: "1", account: "1", actor: "1" });
  delete env.PGPASSWORD;
  const args = ["--headless", "--path", ".", "--script"];
  const serverEnv = { ...env, TN_REGION_PORT: "0" };
  delete serverEnv.TN_TICKETS;
  delete serverEnv.TN_REJOIN;
  region = spawn(process.env.GODOT_EXE, [...args, "online/server/main.gd"], {
    env: serverEnv,
    windowsHide: true,
    timeout: mode === "play" ? 0 : 380000,
  });
  let serverLog = "";
  const port = await new Promise((resolve, reject) => {
    region.on("error", reject);
    region.on("exit", () => reject(Error(serverLog)));
    region.stderr.on("data", (data) => (serverLog += data));
    region.stdout.on("data", (data) => {
      serverLog += data;
      const match = serverLog.match(/TN_REGION_PORT=(\d+)/);
      if (match) resolve(Number(match[1]));
    });
  });
  if (play) {
    await Promise.all(
      env.TN_TICKETS.split(",").map(async (ticket, index) => {
        const clientEnv = {
          ...env,
          TN_REGION_PORT: String(port),
          TN_TICKET: ticket,
          TN_SIZE: String(count),
          TN_TEAM: "ThanhVan",
          TN_INDEX: String(index),
        };
        for (const key of ["TN_TICKETS", "TN_REJOIN", "TN_PORT", "TN_KEY"]) delete clientEnv[key];
        const client = spawn(
          env.GODOT_EXE,
          ["--path", ".", "--script", "online/client/main.gd", "--", "test", "offline", mode],
          { env: clientEnv, windowsHide: true, timeout: mode === "visual" ? 45000 : 0 },
        );
        let log = "";
        for (const channel of [client.stdout, client.stderr])
          channel.on("data", (data) => {
            if (log.length < 3000) log += data;
          });
        const exit = await new Promise((resolve, reject) => {
          client.on("error", reject);
          client.on("close", resolve);
        });
        console.log(log);
        assert.equal(exit, 0);
        assert.doesNotMatch(log, /SCRIPT ERROR/);
      }),
    );
  } else {
    proxy.on("message", (data, client) => {
      if (!sockets.has(client.port)) {
        const socket = createSocket("udp4");
        socket.on("message", (reply) => delay(proxy, reply, client.port));
        socket.bind(0, "127.0.0.1");
        sockets.set(client.port, socket);
      }
      delay(sockets.get(client.port), data, port);
    });
    await new Promise((resolve) => proxy.bind(0, "127.0.0.1", resolve));
    env.TN_PROXY_PORT = String(proxy.address().port);
    delete env.TN_KEY;
    const game = spawn(
      process.env.GODOT_EXE,
      ["--headless", "--path", ".", "--script", "tests/online/net.gd"],
      { env, timeout: 360000, windowsHide: true },
    );
    let log = "";
    for (const stream of [game.stdout, game.stderr]) stream.on("data", (data) => (log += data));
    const exit = await new Promise((resolve, reject) => {
      game.on("close", resolve);
      game.on("error", reject);
    });
    assert.equal(exit, 0, log.slice(0, 1200) + serverLog.slice(0, 1200));
    assert.doesNotMatch(log, /ERROR|SCRIPT ERROR/);
    assert.equal((await db.query("SELECT count(*) FROM sessions")).rows[0].count, "10");
    assert.equal(
      (
        await db.query(
          "SELECT count(*) FROM command_receipts WHERE result->>'error'='INSUFFICIENT_FUNDS'",
        )
      ).rows[0].count,
      "10",
    );
    assert.equal(
      (
        await db.query(
          "SELECT count(*) FROM characters WHERE state->>'quest'='3.9' AND state->'stock'->>'shards20'='5' AND revision=1",
        )
      ).rows[0].count,
      "10",
    );
    assert.equal((await db.query("SELECT count(*) FROM encounters")).rows[0].count, "4");
    assert.equal((await db.query("SELECT count(*) FROM boss_grants")).rows[0].count, "10");
    assert.doesNotMatch(serverLog, /ERROR|SCRIPT ERROR/);
    assert.ok(lost > 0);
    console.log(log.trim(), { packets, lost });
  }
} finally {
  closing = true;
  region?.kill();
  for (const socket of sockets.values()) socket.close();
  if (!play) proxy.close();
  server.close();
  try {
    await db.query("DROP SCHEMA IF EXISTS " + schema + " CASCADE");
  } finally {
    await db.end();
  }
}

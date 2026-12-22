import assert from "node:assert/strict";
import { test } from "node:test";
import * as r from "../../services/economy/src/rules.ts";
const make = (fields) => Object.assign(r.profile(), fields);
const gate = () =>
  make({
    level: 10,
    realm: 5,
    step: 13,
    sp_level: 10,
    energy: 330,
    stage: 8,
    quest: "1.9",
    fox: 2,
    stock: { foundation: 1 },
  });
test("T01 CSV", () =>
  assert.deepEqual([1, 10, 50, 99, 100].map(r.need), [100, 22387, 2949177, 146846622, 0]));
test("T02 gate, loss, retry and replay", () => {
  const p = gate();
  r.gain(p, "a", 40000000000n, 0);
  assert.deepEqual([p.xp, p.mastery, p.autoStopped], [33580, 447, true]);
  r.begin(p, "a");
  r.finish(p, "a", false, 0);
  assert.equal(p.stock.foundation, 1);
  r.begin(p, "b");
  r.finish(p, "b", true, 0);
  assert.throws(() => r.finish(p, "b", true, 0));
  assert.deepEqual(
    [p.realm, p.level, p.xp, p.stock.foundation, p.energy, p.quest],
    [6, 11, 11193, 0, 0, "2.1"],
  );
});
test("T03 sentinel", () => {
  const p = make({ level: 99, realm: 14, sp_level: 99, carry: 12 });
  for (let i = 0; i < 2; i++) r.gain(p, "end", 999999999999999n, 0, 100);
  assert.deepEqual([p.level, p.points, p.xp, p.carry], [100, 1, 0, 0]);
});
test("T04 delta", () =>
  assert.deepEqual(
    [-15, -14, -2, 0, 1, 5, 6, 15, 16].map(r.delta),
    [0, 10, 100, 100, 110, 120, 100, 20, 5],
  ));
test("T07 buff freeze and integer carry", () => {
  const p = make({ level: 20, realm: 6, buffs: { 150: 1200 }, stock: { xp30: 1 } });
  r.usePill(p, "xp30");
  r.tick(p, 900, false);
  r.tick(p, 1800, true);
  assert.equal(r.bonus(p, 0), 150);
  assert.equal(p.buffs[150], 1200);
  assert.equal(r.bonus(p, 500), 400);
  assert.equal(r.award(1000000000n, 3, 5, 0, 265, 0), 1457500000n);
});
test("T09 fatigue", () => {
  assert.deepEqual(r.fatigue(14399), [100, 100, 100]);
  assert.deepEqual(r.fatigue(14400), [80, 80, 85]);
  assert.equal(
    Array.from({ length: 24 }, (_, i) => r.fatigue(i * 3600)[0]).reduce((a, b) => a + b),
    1200,
  );
});
test("T10 offline", () => {
  const p = make({ level: 50, realm: 9, settled: 0 });
  r.offline(p, 28800, 50);
  assert.deepEqual([p.xp, p.carry, p.energy, p.locked, p.stock], [433702, 500000, 300, 96, {}]);
});
test("T11 forge guarantee", () => {
  const p = make({ realm: 8, stock: { forge: 1 }, locked: 75 }),
    item = { uid: "92", level: 14, failures: 14 };
  for (let i = 0; i < 2; i++) assert.equal(r.enhance(p, item, "one", 15, 9999).level, 15);
  assert.deepEqual([p.locked, p.stock.forge, item.failures], [0, 0, 0]);
  assert.throws(() => r.enhance(p, item, "one", 14, 1));
});
test("T12 ppm", () => {
  assert.deepEqual(
    [0, 1, 2].map((v) => r.roll(2, v)),
    [true, true, false],
  );
  assert.ok(!r.roll(0, 0) && r.roll(1000000, 999999));
});
test("T16 reserved", () => {
  const p = make({ quest: "1.6", stock: { pills: 1, forge: 1 }, free: 100, realm: 6 });
  assert.throws(() => r.sell(p, "pills", 1));
  assert.throws(() => r.buyMissing(p, "ore", 2));
  assert.throws(() => r.enhance(p, { uid: "3", level: 0, failures: 0 }, "a", 1, 0));
  assert.deepEqual([p.stock.pills, p.stock.forge, p.free], [1, 1, 100]);
});
test("T19 release before realm", () => {
  const p = make({ realm: 6, level: 20, step: 6, xp: r.need(20), energy: 640, quest: "3.9" });
  assert.throws(() => r.begin(p, "x"), /CAP/);
  assert.throws(() => r.begin(p, "x", 30), /GATE/);
  assert.equal(p.energy, 640);
});

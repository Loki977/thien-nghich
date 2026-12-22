import { test } from "node:test";
import assert from "node:assert/strict";
import { eligible, split, encounter, seal, marked } from "../../services/economy/src/party.ts";
const member = (i) => ({
  id: String(i),
  instance: "field",
  distance: 30,
  level: 10,
  last: 60,
  damage: 100,
  healing: 0,
  blocked: 0,
  control: 0,
});
test("T05 and T06", () => {
  const party = [
    member(1),
    member(2),
    { ...member(3), damage: 0, healing: 4 },
    { ...member(4), level: 50, distance: 30.01 },
    { ...member(5), last: 61 },
  ];
  assert.deepEqual(
    split(party, "field", 10, () => 1000000n).map((a) => a.micro),
    [600000n, 600000n, 600000n],
  );
  assert.ok(eligible({ ...member(1), dead: 10 }, "field"));
  assert.ok(!eligible({ ...member(1), dead: 10.01 }, "field"));
  assert.ok(!eligible({ ...member(1), robot: true }, "field"));
});
test("T13 immutable list of 50 recipients", () => {
  const players = Array.from({ length: 50 }, (_, i) => ({ ...member(i + 1), active: 10 }));
  const fight = encounter("s1:field:08", players, 10000);
  assert.equal(fight.eligible.length, 50);
  players[0].id = "swapped";
  assert.equal(fight.eligible[0], "1");
  assert.equal(fight.hp, 10000);
});
test("3.8 two ordered seals, solo NPC and target rotation", () => {
  const fight = encounter(
    "raid",
    [member(1), { ...member(2), robot: true }, { ...member(3), robot: true }],
    2000,
    true,
  );
  assert.equal(fight.hp, 2000);
  assert.equal(fight.eligible.length, 1);
  assert.equal(seal(fight, 2, "2", 3000, 0.6), false);
  assert.equal(seal(fight, 1, "1", 3000, 0.6), false);
  assert.equal(seal(fight, 1, "2", 2999, 0.6), false);
  assert.equal(seal(fight, 1, "2", 1, 0.6), true);
  assert.equal(seal(fight, 2, "3", 3000, 0.6), true);
  assert.equal(fight.veins, 2);
  fight.elapsed = 20000;
  assert.equal(marked(fight), "2");
});

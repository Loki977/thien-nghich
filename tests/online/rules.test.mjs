import assert from "node:assert/strict";
import { test } from "node:test";
import * as r from "../../services/economy/src/rules.ts";
test("T08 reset and replay", () => {
  const p = r.profile(),
    start = Date.parse("2026-12-22T03:00:00+07:00") / 1000;
  p.settled = start;
  r.offline(p, start + 14400);
  r.offline(p, start + 14400);
  assert.deepEqual(
    Object.values(p.days).map((d) => d.free),
    [7200, 7200],
  );
  assert.equal(p.energy, 240);
});
test("one event one grant", () => {
  const p = r.profile();
  r.gain(p, "kill", 100000000n, 0);
  r.gain(p, "kill", 100000000n, 0);
  assert.equal(p.pending, 100000000n);
});

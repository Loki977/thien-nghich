import { test } from "node:test";
import assert from "node:assert/strict";
import { profile, cultivate, begin, finish, need } from "../../services/economy/src/rules.ts";
import { story, guide, changePath, hunt, craft, meditate } from "../../services/economy/src/story.ts";

test("1.0 through 3.9, including pet command and first trial", () => {
  const p = profile();
  let seq = 0;
  const send = (actions) => actions.split(" ").forEach((a) => story(p, String(++seq), a, 0));
  send("root breathe");
  cultivate(p, 0);
  send("pouch equip dodge sow harvest brew deliver fox fox garden ore ore herb herb herb");
  assert.equal(p.quest, "1.9");
  assert.equal(p.locked, 300);
  for (let i = 0; i < 30; i++) hunt(p, "mob" + i, p.level, true, 0);
  hunt(p, "mob0", p.level, true, 0);
  assert.equal(p.guided, 30);
  assert.equal(p.stock.cores, 30);
  assert.equal(p.locked, 330);
  for (let i = 0; i < 4; i++) send("gather");
  meditate(p, 300);
  while (p.step < 13) cultivate(p, 0);
  assert.equal(p.energy, 330);
  assert.equal(guide(p).action, "craft");
  craft(p, 0);
  while (seq < 1000 && (p.level < 10 || p.xp < need(10))) hunt(p, "normal" + seq++, p.level, false, 0);
  assert.equal(guide(p).action, "trial");
  begin(p, "1");
  finish(p, "1", true, 0);
  send("exam tablet array immortal scroll");
  assert.equal(p.quest, "2.6");
  changePath(p, "divine");
  assert.throws(() => changePath(p, "immortal"));
  send(
    "pet shadow return echo farm sect fly lyra ride wolf wolf wolf wolf skill elder herb herb brew2 peach cache enemy enemy enemy enemy enemy crew raid boss24 elder",
  );
  assert.equal(p.quest, "done");
  assert.equal(p.stage, 11);
  while (seq < 3000 && p.level < 20) hunt(p, "field" + seq++, p.level, false, 0);
  assert.equal(p.level, 20);
  assert.equal(p.points, 19);
  assert.equal(p.sp_level, 20);
});
test("F3 example", () => {
  const p = Object.assign(profile(), {
    quest: "1.9",
    realm: 5,
    step: 13,
    level: 10,
    xp: need(10),
    energy: 270,
    stock: { flowers: 3, cores: 6, ore: 2 },
  });
  assert.match(guide(p).text, /2 Yêu Đan/);
  hunt(p, "a", 10, false, 0);
  hunt(p, "b", 10, false, 0);
  assert.match(guide(p).text, /40 giây/);
});

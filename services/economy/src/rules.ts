// Internal domain rules only. Event IDs, time, outcomes and builds come from the server.
import { readFileSync } from "node:fs";
const read = (name: string) =>
  readFileSync(new URL("../../../data/" + name, import.meta.url), "utf8").trim();
const cfg = JSON.parse(read("online/v1/config.json"));
const cultivation = JSON.parse(read("cultivation.json"));
const levels = read("online/v1/levels.csv")
  .split(/\r?\n/)
  .slice(1)
  .map((line) => line.split(",").map(Number));
function check(ok: unknown, code = "OUT_OF_RANGE"): asserts ok {
  if (!ok) throw Error(code);
}
const uint = (v: number) => Number.isSafeInteger(v) && v >= 0;
type Table = number[][];
function lookup(rows: Table, n: number) {
  const row = rows.findLast((row) => row[0] <= n);
  check(row);
  return row.slice(1);
}
for (const rows of [cfg.delta_min_pct, cfg.gap_min_pct, cfg.fatigue_min_hour_xp_coin_drop] as Table[]) {
  check(
    rows.length > 0 &&
      rows.every(
        ([k, ...v], i) =>
          Number.isInteger(k) && (!i || k > rows[i - 1][0]) && v.every((x) => uint(x) && x <= 120),
      ),
  );
}
check(
  levels.length === 100 &&
    levels.every(
      ([l, x, total, m], i) =>
        l === i + 1 &&
        uint(x) &&
        uint(m) &&
        total === (i ? levels[i - 1][2] + levels[i - 1][1] : 0) &&
        (l === 100 ? x === 0 && m === 0 : x > 0 && m > 0),
    ),
);
check(
  cfg.enhance_rates.length === 15 &&
    cfg.enhance_guarantee.length === 15 &&
    cfg.enhance_rates.every((x: number) => uint(x) && x <= 100) &&
    cfg.enhance_guarantee.every((x: number) => uint(x) && x > 0),
);
check(
  cfg.party_total_pct.length === 5 &&
    cfg.delta_min_pct.length === 12 &&
    cfg.gap_min_pct.length === 5 &&
    cfg.fatigue_min_hour_xp_coin_drop.length === 5,
);
check(cfg.release_cap === 20 && cfg.realm_ids.join() === "5,6,7,8,9,10,11,12,13,14");
export function need(l: number) {
  check(uint(l) && l >= 1 && l <= 100);
  return levels[l - 1][1];
}
export const delta = (d: number) => lookup(cfg.delta_min_pct, d)[0];
export const fatigue = (seconds: number) => lookup(cfg.fatigue_min_hour_xp_coin_drop, seconds / 3600);
export function award(base: bigint, d: number, n: number, gap: number, b: number, seconds: number) {
  check(base >= 0n && uint(n) && n >= 1 && n <= cfg.party_max && uint(b) && uint(gap));
  const factors = [
    delta(d),
    cfg.party_total_pct[n - 1],
    lookup(cfg.gap_min_pct, gap)[0],
    Math.min(cfg.bonus_cap_pct, b),
    fatigue(seconds)[0],
  ];
  return factors.reduce((v, x) => v * BigInt(x), base) / (BigInt(n) * 100n ** 5n);
}
type Counts = Record<string, number>;
type Day = { free: number; reserve: number; offline: number; limit?: number; used: number };
type Forge = { uid: string; level: number; failures: number };
export function profile() {
  return {
    version: cfg.version,
    level: 1,
    realm: 1,
    step: 1,
    xp: 0,
    carry: 0,
    pending: 0n,
    points: 0,
    sp_level: 1,
    zone: 0,
    respawn: false,
    energy: 0,
    mp: 100,
    maxMp: 100,
    mastery: 0,
    autoStopped: false,
    stage: 0,
    fox: 0,
    quest: "1.0",
    path: "",
    changed: false,
    locked: 0,
    free: 0,
    stock: {} as Counts,
    buffs: {} as Counts,
    held: {} as Counts,
    days: {} as Record<string, Day>,
    events: new Set<string>(),
    receipts: new Map<string, Forge & { target: number }>(),
    settled: null as number | null,
    qiCarry: 0,
    coinCarry: 0,
    trial: "",
    guided: 0,
    objective: 0,
    actions: new Set<string>(),
    pin: "",
  };
}
export type Hero = ReturnType<typeof profile>;
// 05:00 UTC+7 is 22:00 UTC on the previous date.
const dayKey = (utc: number) => Math.floor((utc + 7200) / 86400);
function day(p: Hero, key: number): Day {
  return (p.days[key] ??= { free: 0, reserve: 0, offline: 0, used: 0 });
}
const micro = 1000000n;
export function gain(p: Hero, id: string, amount: bigint, utc: number, cap = cfg.release_cap) {
  check(id && amount >= 0n && uint(utc) && uint(cap) && p.level <= cap && cap <= 100);
  if (p.events.has(id)) return;
  p.events.add(id);
  if (p.realm === 1) {
    p.pending += amount;
    return;
  }
  let value = BigInt(p.xp) * micro + BigInt(p.carry) + amount + p.pending;
  p.pending = 0n;
  while (p.level < 100) {
    const cost = need(p.level),
      units = BigInt(cost) * micro;
    if (value < units) break;
    if (p.level === cap || p.level === (p.realm - 4) * 10) {
      const max = BigInt(Math.floor(cost * 1.5)) * micro;
      const daily = day(p, dayKey(utc));
      daily.limit ??= Math.floor(cost / 50);
      if (value >= max) {
        const extra = (value - max) / (10n * micro),
          room = BigInt(daily.limit - daily.used);
        const add = Number(extra < room ? extra : room);
        daily.used += add;
        p.mastery += add;
        p.autoStopped = true;
        value = max;
      }
      break;
    }
    value -= units;
    p.level++;
    if (p.level > p.sp_level) {
      p.points++;
      p.sp_level = p.level;
    }
  }
  if (p.level === 100) value = 0n;
  p.xp = Number(value / micro);
  p.carry = Number(value % micro);
}
export function cost(p: Hero) {
  const [base, inc] = cultivation.training[p.realm - 1];
  return base + (p.step - 1) * inc;
}
export function cultivate(p: Hero, utc: number) {
  check(!p.trial && p.step < (p.realm === 5 ? 13 : 6), "GATE_MISSING");
  if (p.realm === 1) {
    check(p.quest === "1.1" && p.objective === 1 && p.energy >= cost(p));
    p.energy -= cost(p);
    p.realm = 5;
    gain(p, "enter", 0n, utc);
    p.quest = "1.2";
    p.objective = 0;
  } else {
    check(p.energy >= cost(p));
    p.energy -= cost(p);
    p.step++;
  }
}
export function begin(p: Hero, id: string, cap = cfg.release_cap) {
  check(p.level < cap, "CAP_REACHED");
  const first =
    p.realm === 5 &&
    p.step === 13 &&
    p.stage >= 8 &&
    p.fox >= 2 &&
    p.quest === "1.9" &&
    available(p, "foundation") >= 1;
  const second = p.realm === 6 && p.step === 6 && p.quest === "done";
  check(
    id &&
      !p.trial &&
      !p.events.has("trial:" + id) &&
      (first || second) &&
      p.mp === p.maxMp &&
      p.level === (p.realm - 4) * 10 &&
      p.xp >= need(p.level) &&
      p.energy >= cost(p),
    "GATE_MISSING",
  );
  if (first) p.held.foundation = 1;
  p.trial = id;
  return cultivation.trials.find((row: unknown[]) => row[0] === p.realm + 1);
}
export function finish(p: Hero, id: string, won: boolean, utc: number, cap = cfg.release_cap) {
  check(id && p.trial === id, "INVALID_STATE");
  p.trial = "";
  delete p.held.foundation;
  if (!won) {
    p.events.add("trial:" + id);
    return;
  }
  p.energy -= cost(p);
  if (p.realm === 5) {
    p.stock.foundation--;
    p.quest = "2.1";
    p.objective = 0;
  }
  p.realm++;
  p.step = 1;
  p.autoStopped = false;
  gain(p, "trial:" + id, 0n, utc, cap);
}
const pills: Record<string, number> = {
  xp12: 3600,
  xp15: 3600,
  xp20: 3600,
  xp25: 1800,
  xp30: 1800,
  xp40: 900,
};
export function usePill(p: Hero, key: string) {
  check(p.level >= 20 && Object.hasOwn(pills, key) && available(p, key) > 0);
  const pct = Number(key.slice(2)) * 10,
    total = (p.buffs[pct] ?? 0) + pills[key];
  check(total <= 21600);
  p.stock[key]--;
  p.buffs[pct] = total;
}
const strongest = (p: Hero) => Math.max(100, ...Object.keys(p.buffs).map(Number));
export const bonus = (p: Hero, extra: number) => Math.min(cfg.bonus_cap_pct, strongest(p) + extra);
export function tick(p: Hero, seconds: number, online: boolean) {
  check(uint(seconds));
  while (online && seconds > 0) {
    const key = strongest(p);
    if (key === 100) break;
    const used = Math.min(seconds, p.buffs[key]);
    seconds -= used;
    p.buffs[key] -= used;
    if (!p.buffs[key]) delete p.buffs[key];
  }
}
export function offline(p: Hero, end: number, cap = cfg.release_cap, pct = 25, rootPct = 100) {
  check(uint(end) && [25, 35, 45].includes(pct) && uint(rootPct));
  if (p.settled === null) {
    p.settled = end;
    return;
  }
  if (end < p.settled) {
    console.warn("Offline clock moved backwards");
    return;
  }
  const level = p.level,
    rate = BigInt(levels[level - 1][3]) * 600n;
  let t = Math.max(p.settled, end - 72 * 3600);
  while (t < end) {
    const key = dayKey(t),
      d = day(p, key),
      stop = Math.min(end, (key + 1) * 86400 - 7200);
    const free = Math.min(stop - t, cfg.free_qi_seconds - d.free);
    d.free += free;
    d.reserve += Math.min(stop - t - free, cfg.reserve_qi_seconds - d.reserve);
    p.qiCarry += free * rootPct;
    p.energy += Math.floor(p.qiCarry / 6000);
    p.qiCarry %= 6000;
    if (level >= 20) {
      const seconds = Math.min(stop - t, cfg.offline_exp_seconds - d.offline);
      d.offline += seconds;
      gain(p, "offline:" + t, (rate * BigInt(seconds * pct)) / 360000n, t, cap);
      p.coinCarry += seconds * 12;
      p.locked += Math.floor(p.coinCarry / 3600);
      p.coinCarry %= 3600;
    }
    p.settled = stop;
    t = stop;
  }
}
export function available(p: Hero, key: string) {
  const story = ({ "1.4": "seeds", "1.5": "flowers", "1.6": "pills" } as Record<string, string>)[
    p.quest
  ];
  return Math.max(0, (p.stock[key] ?? 0) - (p.held[key] ?? 0) - Number(key === story));
}
export function sell(p: Hero, key: string, count: number) {
  const prices: Counts = { seeds: 2, pills: 2, flowers: 4, ore: 9, cores: 6 };
  check(Object.hasOwn(prices, key) && uint(count) && count > 0 && available(p, key) >= count);
  p.stock[key] -= count;
  p.locked += prices[key] * count;
}
export function buyMissing(p: Hero, key: string, target: number) {
  const prices: Counts = { seeds: 8, pills: 15, flowers: 24, ore: 46, cores: 35 };
  check(Object.hasOwn(prices, key) && uint(target));
  const n = Math.max(0, target - available(p, key)),
    fee = n * prices[key];
  check(p.locked >= fee, "INSUFFICIENT_FUNDS");
  p.locked -= fee;
  p.stock[key] = (p.stock[key] ?? 0) + n;
}
export function enhance(p: Hero, item: Forge, id: string, target: number, draw: number) {
  const old = p.receipts.get(id);
  if (old) {
    check(old.uid === item.uid && old.target === target, "REQUEST_REUSED");
    return old;
  }
  const fee = 5 * target;
  check(
    id &&
      target === item.level + 1 &&
      target <= Math.min(15, (p.realm - 5) * 5) &&
      uint(draw) &&
      draw < 10000,
  );
  check(available(p, "forge") >= 1 && p.locked >= fee, "INSUFFICIENT_FUNDS");
  p.stock.forge--;
  p.locked -= fee;
  if (
    ++item.failures >= cfg.enhance_guarantee[target - 1] ||
    draw < 100 * cfg.enhance_rates[target - 1]
  ) {
    item.level++;
    item.failures = 0;
  }
  const result = { ...item, target };
  p.receipts.set(id, result);
  return result;
}
export function roll(ppm: number, draw: number) {
  check(uint(ppm) && ppm <= 1000000 && uint(draw) && draw < 1000000);
  return draw < ppm;
}
export const mob = (level: number) => BigInt(levels[level - 1][3]);

import { award } from "./rules.ts";

export type Member = {
  id: string;
  instance: string;
  distance: number;
  level: number;
  last: number;
  damage: number;
  healing: number;
  blocked: number;
  control: number;
  buff?: boolean;
  robot?: boolean;
  dead?: number;
  active?: number;
  bonus?: number;
  hunted?: number;
};
export function eligible(m: Member, instance: string) {
  return (
    !m.robot &&
    m.instance === instance &&
    m.distance >= 0 &&
    m.distance <= 30 &&
    m.last >= 0 &&
    m.last <= 60 &&
    (m.dead ?? 0) <= 10 &&
    (m.damage > 0 || m.healing > 0 || m.blocked > 0 || m.control > 0 || m.buff === true)
  );
}
export function split(
  members: Member[],
  instance: string,
  level: number,
  base: (recipientLevel: number) => bigint,
) {
  if (members.length > 5 || new Set(members.map((m) => m.id)).size !== members.length)
    throw Error("PARTY");
  const party = members.filter((m) => eligible(m, instance));
  const top = Math.max(...party.map((m) => m.level));
  return party.map((m) => ({
    id: m.id,
    micro: award(
      base(m.level),
      level - m.level,
      party.length,
      top - m.level,
      m.bonus ?? 100,
      m.hunted ?? 0,
    ),
  }));
}
export function encounter(id: string, members: Member[], hp: number, privateRaid = false) {
  const crew = members.filter((m) => !m.robot);
  if (
    !crew.length ||
    new Set(members.map((m) => m.id)).size !== members.length ||
    (privateRaid && crew.length > 3)
  )
    throw Error("PARTY");
  return {
    id,
    crew: members.map((m) => m.id),
    eligible: crew.map((m) => m.id),
    hp: privateRaid ? Math.round((hp * (100 + 65 * (crew.length - 1))) / 100) : hp,
    veins: 0,
    holder: "",
    held: 0,
    elapsed: 0,
  };
}
type Raid = ReturnType<typeof encounter>;
export function marked(f: Raid) {
  return f.crew[Math.floor(f.elapsed / 20000) % f.crew.length];
}
// One resolved holder (or empty string) per simulation tick. Interrupt on leaving the seal.
export function seal(f: Raid, index: number, holder: string, ms: number, hpFraction: number) {
  if (!Number.isSafeInteger(ms) || ms < 0) throw Error("TIME");
  const target = marked(f);
  f.elapsed += ms;
  if (
    index !== f.veins + 1 ||
    index > 2 ||
    (index === 2 && hpFraction > 0.6) ||
    !f.crew.includes(holder) ||
    holder === target ||
    holder === marked(f)
  ) {
    f.held = 0;
    f.holder = "";
    return false;
  }
  if (f.holder !== holder) {
    f.holder = holder;
    f.held = 0;
  }
  f.held += ms;
  if (f.held < 3000) return false;
  f.veins++;
  f.held = 0;
  f.holder = "";
  return true;
}

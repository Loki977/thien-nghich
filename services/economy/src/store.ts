import { eligible, type Member } from "./party.ts";
import { roll } from "./rules.ts";
import pg from "pg";
import { randomInt, randomUUID } from "node:crypto";
import { profile, enhance, buyMissing, cultivate, begin, finish, offline, type Hero } from "./rules.ts";
import { guide, story, hunt, craft } from "./story.ts";
type DB = pg.Pool;
type Session = { server: string; actor: string; account: string; lease: string };
type Cmd = {
  op: string;
  request: string;
  revision?: string;
  uid?: string;
  destination?: string;
  target?: number;
  key?: string;
  event?: string;
  template?: string;
};
const integer = (v: unknown) =>
  typeof v === "string" && /^[1-9]\d{0,18}$/.test(v) && BigInt(v) <= 9223372036854775807n;
export function openPool(schema: string) {
  if (!/^[a-z][a-z0-9_]{0,55}$/.test(schema)) throw Error("SCHEMA");
  return new pg.Pool({ options: "-c search_path=" + schema, statement_timeout: 5000 });
}
async function transaction<T>(db: DB, work: (client: pg.PoolClient) => Promise<T>) {
  const c = await db.connect();
  try {
    await c.query("BEGIN");
    const result = await work(c);
    await c.query("COMMIT");
    return result;
  } catch (err) {
    await c.query("ROLLBACK");
    throw err;
  } finally {
    c.release();
  }
}
function pack(p: Hero) {
  const { locked, free, receipts, ...data } = p;
  return { ...data, events: [...p.events], actions: [...p.actions], pending: String(p.pending) };
}
function unpack(data: ReturnType<typeof pack>, locked: string): Hero {
  if (data.version !== profile().version || !Number.isSafeInteger(Number(locked)))
    throw Error("INVALID_STATE");
  return {
    ...data,
    events: new Set(data.events),
    actions: new Set(data.actions),
    receipts: new Map(),
    pending: BigInt(data.pending),
    locked: Number(locked),
    free: 0,
  };
}
export async function createCharacter(db: DB, server: string, account: string, actor: string) {
  if (![server, account, actor].every(integer)) throw Error("INVALID_ID");
  return transaction(db, async (c) => {
    await c.query("INSERT INTO characters(server,account,actor,state) VALUES($1,$2,$3,$4)", [
      server,
      account,
      actor,
      pack(profile()),
    ]);
    await c.query("INSERT INTO wallets(server,actor) VALUES($1,$2)", [server, actor]);
  });
}
// Only called after the gateway has authenticated the account.
export async function login(db: DB, server: string, account: string, actor: string) {
  const lease = randomUUID();
  await db.query(
    `INSERT INTO sessions(server,account,actor,lease) VALUES($1,$2,$3,$4)
  ON CONFLICT(server,account) DO UPDATE SET actor=excluded.actor,lease=excluded.lease,last_seen=now()`,
    [server, account, actor, lease],
  );
  return { server, account, actor, lease };
}
const fields: Record<string, string[]> = {
  ClaimMail: ["revision", "uid"],
  TransferForge: ["revision", "uid", "destination"],
  Enhance: ["revision", "uid", "target"],
  BuyMissing: ["revision", "key", "target"],
  BuyListing: ["revision", "uid"],
  GrantItem: ["event", "uid", "template"],
  Story: ["event", "key"],
  Kill: ["event", "target"],
  Craft: ["revision"],
  Cultivate: ["revision"],
  BeginTrial: ["revision"],
  TrialWon: ["event"],
  TrialLost: ["event"],
  Logout: ["event"],
  ClaimOffline: [],
  Defeat: ["event"],
  TransferZone: ["event", "target"],
};
// Trusted service entry. GrantItem, Story and Kill are region-only, never client commands.
export async function execute(db: DB, s: Session, cmd: Cmd, { sandboxMarket = false } = {}) {
  const { server, actor } = s,
    { op, request, uid, target, key, event } = cmd;
  const keys = fields[op];
  if (typeof request !== "string" || !/^[a-f0-9]{8}-(?:[a-f0-9]{4}-){3}[a-f0-9]{12}$/i.test(request))
    throw Error("INVALID_COMMAND");
  if (
    !Array.isArray(keys) ||
    Object.keys(cmd).sort().join() !== ["op", "request", ...keys].sort().join() ||
    (keys.includes("destination") && (!integer(cmd.destination) || cmd.destination === uid)) ||
    (keys.includes("uid") && !integer(uid)) ||
    (keys.includes("target") &&
      (!Number.isSafeInteger(target) || Number(target) < (op === "TransferZone" ? 0 : 1))) ||
    (keys.includes("event") && (!event || typeof event !== "string")) ||
    (keys.includes("key") && typeof key !== "string") ||
    (op === "BuyListing" && !sandboxMarket)
  )
    throw Error("INVALID_COMMAND");
  return transaction(db, async (c) => {
    const q = async (sql: string, values: unknown[]) => (await c.query(sql, values)).rows;
    const [session] = await q(
      "SELECT actor FROM sessions WHERE server=$1 AND account=$2 AND actor=$3 AND lease=$4 FOR UPDATE",
      [server, s.account, actor, s.lease],
    );
    if (!session) throw Error("LEASE");
    const ids = [server, actor, request];
    const created = await q(
      "INSERT INTO command_receipts(server,actor,request,payload) VALUES($1,$2,$3,$4) ON CONFLICT DO NOTHING RETURNING request",
      [...ids, cmd],
    );
    if (!created.length) {
      const [old] = await q(
        "SELECT result,payload=$4::jsonb AS same FROM command_receipts WHERE server=$1 AND actor=$2 AND request=$3",
        [...ids, cmd],
      );
      if (!old.same) throw Error("REQUEST_REUSED");
      return old.result;
    }
    async function receipt(result: object) {
      await q("UPDATE command_receipts SET result=$4 WHERE server=$1 AND actor=$2 AND request=$3", [
        ...ids,
        result,
      ]);
      return result;
    }
    const reject = (error: string) => receipt({ ok: false, error });
    const [listing] =
      op === "BuyListing"
        ? await q("SELECT * FROM listings WHERE server=$1 AND uid=$2 FOR UPDATE", [server, uid])
        : [];
    if (op === "BuyListing" && (listing?.status !== "OPEN" || listing.seller === actor))
      return reject("ITEM_LOCKED");
    const owners = listing ? [actor, listing.seller] : [actor];
    const chars = await q(
      "SELECT * FROM characters WHERE server=$1 AND actor=ANY($2) ORDER BY actor FOR UPDATE",
      [server, owners],
    );
    const hero = chars.find((row) => row.actor === actor)!;
    if (keys.includes("revision") && cmd.revision !== hero.revision)
      return receipt({
        ok: false,
        error: "STALE_REVISION",
        revision: hero.revision,
        guide: guide(hero.state),
      });
    const wallets = await q(
      "SELECT * FROM wallets WHERE server=$1 AND actor=ANY($2) ORDER BY actor FOR UPDATE",
      [server, owners],
    );
    const wallet = wallets.find((row) => row.actor === actor)!;
    const p = unpack(hero.state, wallet.locked);
    if (event && op !== "GrantItem") {
      const [old] = await q(
        "SELECT 1 FROM resolved_events WHERE server=$1 AND actor=$2 AND kind=$3 AND event=$4",
        [server, actor, op, event],
      );
      if (old) return reject("ALREADY_GRANTED");
    }
    let line = 0;
    async function pay(owner: string, currency: "locked" | "free", delta: bigint) {
      const [row] = await q(
        `UPDATE wallets SET ${currency}=${currency}+$3 WHERE server=$1 AND actor=$2 RETURNING ${currency} AS balance`,
        [server, owner, delta],
      );
      await q(
        "INSERT INTO ledger(server,issuer,request,line,actor,currency,delta,reason,balance_after) VALUES($1,$2,$3,$4,$5,$6,$7,$8,$9)",
        [...ids, ++line, owner, currency, delta, op, row.balance],
      );
    }
    async function destination() {
      const [row] = await q(
        "SELECT count(*) AS n FROM items WHERE server=$1 AND owner=$2 AND status='BAG'",
        [server, actor],
      );
      return Number(row.n) >= hero.capacity ? "MAIL" : "BAG";
    }
    let details: Record<string, unknown> = {};
    const utc = Math.floor(Date.now() / 1000);
    if (p.settled !== null && op !== "ClaimOffline") return reject("SETTLE_FIRST");
    try {
      if (op === "ClaimMail") {
        if ((await destination()) !== "BAG") return reject("BAG_FULL");
        const [item] = await q(
          "UPDATE items SET status='BAG' WHERE server=$1 AND uid=$2 AND owner=$3 AND status='MAIL' RETURNING uid",
          [server, uid, actor],
        );
        if (!item) return reject("ITEM_LOCKED");
        const [mail] = await q("DELETE FROM mailbox WHERE server=$1 AND uid=$2 RETURNING uid", [
          server,
          uid,
        ]);
        if (!mail) throw Error("MAIL_INVARIANT");
        details = { uid, status: "BAG" };
      } else if (op === "TransferForge") {
        const items = await q(
          "SELECT * FROM items WHERE server=$1 AND owner=$2 AND uid=ANY($3) AND status='BAG' ORDER BY uid FOR UPDATE",
          [server, actor, [uid, cmd.destination]],
        );
        const src = items.find((x) => x.uid === uid),
          dest = items.find((x) => x.uid === cmd.destination);
        if (!src || !dest || src.template !== dest.template || dest.level || dest.failures || !src.level)
          return reject("ITEM_LOCKED");
        const fee = 10 * src.level;
        if (p.locked < fee) return reject("INSUFFICIENT_FUNDS");
        p.locked -= fee;
        await q(
          "UPDATE items SET level=CASE WHEN uid=$2 THEN 0 ELSE $4::int END,failures=CASE WHEN uid=$2 THEN 0 ELSE $5::int END,bound=true WHERE server=$1 AND uid IN ($2,$3)",
          [server, uid, cmd.destination, src.level, src.failures],
        );
        details = { fee, level: src.level, failures: src.failures };
      } else if (op === "Enhance") {
        const [item] = await q(
          "SELECT * FROM items WHERE server=$1 AND uid=$2 AND owner=$3 AND status='BAG' FOR UPDATE",
          [server, uid, actor],
        );
        if (!item) return reject("ITEM_LOCKED");
        const result = enhance(
          p,
          { level: item.level, uid: item.uid, failures: item.failures },
          request,
          target!,
          randomInt(10000),
        );
        await q("UPDATE items SET level=$3,failures=$4,bound=true WHERE server=$1 AND uid=$2", [
          server,
          uid,
          result.level,
          result.failures,
        ]);
        details = result;
      } else if (op === "BuyMissing") buyMissing(p, key!, target!);
      else if (op === "Craft") craft(p, utc);
      else if (op === "Story") story(p, event!, key!, utc);
      else if (op === "Cultivate") cultivate(p, utc);
      else if (op === "BeginTrial") {
        const trial = randomUUID();
        details = { trial, parameters: begin(p, trial) };
      } else if (op === "TrialWon" || op === "TrialLost") finish(p, event!, op === "TrialWon", utc);
      else if (op === "Logout") {
        p.settled = utc;
        await q("DELETE FROM sessions WHERE server=$1 AND account=$2 AND lease=$3", [
          server,
          s.account,
          s.lease,
        ]);
      } else if (op === "ClaimOffline") {
        if (p.settled === null) return reject("INVALID_STATE");
        offline(p, utc);
        p.settled = null;
        details = { energy: p.energy };
      } else if (op === "Defeat") {
        p.respawn = true;
        p.autoStopped = true;
      } else if (op === "TransferZone") {
        p.zone = target!;
        p.respawn = false;
      } else if (op === "Kill") hunt(p, event!, target!, false, utc);
      else {
        if (listing) {
          const [item] = await q("SELECT * FROM items WHERE server=$1 AND uid=$2 FOR UPDATE", [
            server,
            uid,
          ]);
          if (item.status !== "ESCROW" || item.owner !== listing.seller || item.bound || item.level)
            return reject("ITEM_LOCKED");
          const price = BigInt(listing.price);
          if (price > BigInt(wallet.free)) return reject("INSUFFICIENT_FUNDS");
          await pay(actor, "free", -price);
          await pay(listing.seller, "free", price - (price * 6n + 99n) / 100n);
          await q("UPDATE listings SET status='SOLD' WHERE server=$1 AND uid=$2", [server, uid]);
        } else {
          const grant = await q(
            "INSERT INTO reward_grants VALUES($1,$2,$3,'item',$4) ON CONFLICT DO NOTHING RETURNING uid",
            [server, actor, event, uid],
          );
          if (!grant.length) return reject("ALREADY_GRANTED");
        }
        const status = await destination();
        if (listing)
          await q("UPDATE items SET owner=$3,status=$4,bound=true WHERE server=$1 AND uid=$2", [
            server,
            uid,
            actor,
            status,
          ]);
        else
          await q(
            "INSERT INTO items(server,uid,owner,status,template,bound) VALUES($1,$2,$3,$4,$5,true)",
            [server, uid, actor, status, cmd.template],
          );
        if (status === "MAIL") await q("INSERT INTO mailbox VALUES($1,$2)", [server, uid]);
        details = { uid, status };
      }
    } catch (err) {
      if (
        err instanceof Error &&
        [
          "INSUFFICIENT_FUNDS",
          "OUT_OF_RANGE",
          "MISSING",
          "MISSING_PILL",
          "INVALID_EVENT",
          "CAP_REACHED",
          "GATE_MISSING",
          "INVALID_STATE",
        ].includes(err.message)
      )
        return reject(err.message);
      throw err;
    }
    if (event && op !== "GrantItem") {
      await q("INSERT INTO resolved_events VALUES($1,$2,$3,$4)", [server, actor, op, event]);
      p.events.delete(op.toLowerCase() + ":" + event);
    }
    const diff = BigInt(p.locked) - BigInt(wallet.locked);
    if (diff) await pay(actor, "locked", diff);
    const [row] = await q(
      "UPDATE characters SET state=$3,revision=revision+1 WHERE server=$1 AND actor=$2 RETURNING revision",
      [server, actor, pack(p)],
    );
    const result = { ok: true, ...details, revision: row.revision, guide: guide(p) };
    await q("INSERT INTO outbox(server,actor,revision,result) VALUES($1,$2,$3,$4)", [
      server,
      actor,
      row.revision,
      result,
    ]);
    return receipt(result);
  });
}
// One world spawn key for all channels. Personal shard entitlements are bound to the hero.
export async function resolveBoss(
  db: DB,
  raid: { server: string; spawn: string; instance: string; duration: number; members: Member[] },
) {
  const { server, spawn, instance, duration, members } = raid;
  if (!spawn || !instance || duration <= 0 || !Number.isFinite(duration)) throw Error("ENCOUNTER");
  const snapshot = [
    ...new Set(
      members
        .filter((m) => eligible(m, instance) && (m.active ?? 0) >= (duration < 10 ? duration / 2 : 10))
        .map((m) => m.id),
    ),
  ];
  if (!snapshot.length || !snapshot.every(integer)) throw Error("PARTICIPANTS");
  return transaction(db, async (c) => {
    const inserted = await c.query(
      "INSERT INTO encounters(server,spawn,snapshot) VALUES($1,$2,$3) ON CONFLICT DO NOTHING RETURNING spawn",
      [server, spawn, JSON.stringify(snapshot)],
    );
    if (!inserted.rowCount) {
      const row = (
        await c.query("SELECT snapshot,rolls FROM encounters WHERE server=$1 AND spawn=$2", [
          server,
          spawn,
        ])
      ).rows[0];
      return { eligible: row.snapshot, rolls: row.rolls };
    }
    // Tier 5 remains disabled until the client supports five affixes.
    const rolls = [0, 0, 1000000, 500000, 100000].flatMap((ppm, tier) =>
      roll(ppm, randomInt(1000000)) ? [tier] : [],
    );
    await c.query("UPDATE encounters SET rolls=$3 WHERE server=$1 AND spawn=$2", [
      server,
      spawn,
      JSON.stringify(rolls),
    ]);
    await c.query(
      `INSERT INTO boss_grants(server,spawn,actor,day_key,shards)
   SELECT $1,$2,id,((now() AT TIME ZONE 'Asia/Ho_Chi_Minh')-interval '5 hours')::date,5
   FROM unnest($3::bigint[]) AS id ORDER BY id ON CONFLICT DO NOTHING`,
      [server, spawn, snapshot],
    );
    return { eligible: snapshot, rolls };
  });
}

// A story victory and all its grants commit before the region announces success.
export async function finishRaid(db: DB, server: string, id: string, actors: string[]) {
  if (
    !/^[a-f0-9]{32}$/.test(id) ||
    !integer(server) ||
    actors.length > 3 ||
    actors.some((a) => !integer(a)) ||
    new Set(actors).size !== actors.length
  )
    throw Error("ENCOUNTER");
  const spawn = "story:3.8:" + id;
  return transaction(db, async (c) => {
    const created = await c.query(
      "INSERT INTO encounters(server,spawn,snapshot) VALUES($1,$2,$3) ON CONFLICT DO NOTHING RETURNING spawn",
      [server, spawn, JSON.stringify(actors)],
    );
    if (!created.rowCount) {
      const { rows } = await c.query(
        "SELECT snapshot,rolls FROM encounters WHERE server=$1 AND spawn=$2",
        [server, spawn],
      );
      if (JSON.stringify(rows[0].snapshot) !== JSON.stringify(actors)) throw Error("ENCOUNTER");
      return rows[0].rolls;
    }
    const chars = await c.query(
      "SELECT actor,state FROM characters WHERE server=$1 AND actor=ANY($2) ORDER BY actor FOR UPDATE",
      [server, actors],
    );
    if (chars.rowCount !== actors.length) throw Error("ENCOUNTER");
    const grants: Record<string, unknown> = {};
    for (const { actor, state } of chars.rows) {
      if (state.quest !== "3.8" || state.realm < 6 || state.stage < 11) continue;
      const p = unpack(state, "0");
      const utc = Math.floor(Date.now() / 1000);
      if (p.objective === 0) story(p, spawn + ":crew", "crew", utc);
      story(p, spawn, "raid", utc);
      if (p.quest !== "3.9") throw Error("ENCOUNTER");
      const shards = await c.query(
        "INSERT INTO boss_grants(server,spawn,actor,day_key,shards) VALUES($1,$2,$3,((now() AT TIME ZONE 'Asia/Ho_Chi_Minh')-interval '5 hours')::date,5) ON CONFLICT DO NOTHING RETURNING shards",
        [server, spawn, actor],
      );
      const amount = shards.rows[0]?.shards ?? 0;
      if (amount) p.stock.shards20 = (p.stock.shards20 ?? 0) + amount;
      const saved = await c.query(
        "UPDATE characters SET state=$3,revision=revision+1 WHERE server=$1 AND actor=$2 RETURNING revision",
        [server, actor, { ...pack(p), crew: 2, veins: 1 }],
      );
      const revision = saved.rows[0].revision;
      grants[actor] = { revision, guide: guide(p), shards: amount };
      await c.query("INSERT INTO outbox(server,actor,revision,result) VALUES($1,$2,$3,$4)", [
        server,
        actor,
        revision,
        grants[actor],
      ]);
    }
    await c.query("UPDATE encounters SET rolls=$3 WHERE server=$1 AND spawn=$2", [
      server,
      spawn,
      JSON.stringify(grants),
    ]);
    return grants;
  });
}

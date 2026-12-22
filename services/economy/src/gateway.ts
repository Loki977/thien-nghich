import { randomUUID } from "node:crypto";
import { createServer } from "node:http";
import { finishRaid, execute, login, type openPool } from "./store.ts";
import { guide } from "./story.ts";
import { profile } from "./rules.ts";

type Identity = { server: string; account: string; actor: string };
// Region-only interface. Provision short-lived, single-use tickets after authentication.
export function gateway(
  db: ReturnType<typeof openPool>,
  secret: string,
  tickets: Map<string, Identity>,
) {
  if (secret.length < 32) throw Error("REGION_SECRET");
  const peers = new Map<string, Awaited<ReturnType<typeof login>>>();
  return createServer(async (req, res) => {
    res.setHeader("Content-Type", "application/json");
    if (req.method !== "POST" || req.headers.authorization !== "Bearer " + secret) {
      res.writeHead(403).end();
      return;
    }
    try {
      let body = "";
      req.setEncoding("utf8");
      for await (const part of req) {
        body += part;
        if (body.length > 4096) throw Error("SIZE");
      }
      const { peer, ticket, cmd, raid } = JSON.parse(body);
      if (req.url === "/raid") {
        const grants = await finishRaid(db, raid.server, raid.id, raid.actors);
        res.end(JSON.stringify({ ok: true, grants }));
        return;
      }
      if (typeof peer !== "string" || !peer) throw Error("PEER");
      if (req.url === "/close") {
        const current = peers.get(peer);
        peers.delete(peer);
        if (current)
          await execute(db, current, { op: "Logout", event: current.lease, request: randomUUID() });
        res.end("{}");
        return;
      }
      if (req.url === "/enter") {
        const identity = tickets.get(ticket);
        if (!identity || peers.has(peer)) throw Error("TICKET");
        tickets.delete(ticket);
        const { server, account, actor } = identity;
        const session = await login(db, server, account, actor);
        const { rows } = await db.query(
          "SELECT state,revision FROM characters WHERE server=$1 AND actor=$2",
          [server, actor],
        );
        peers.set(peer, session);
        const p = Object.assign(profile(), rows[0].state);
        const player = {
          actor,
          server,
          account,
          path: p.path,
          eligible: p.quest === "3.8" && p.stage >= 11 && p.realm >= 6,
        };
        if (p.settled !== null) {
          res.end(
            JSON.stringify({
              ...(await execute(db, session, { op: "ClaimOffline", request: randomUUID() })),
              player,
            }),
          );
          return;
        }
        res.end(JSON.stringify({ ok: true, player, revision: rows[0].revision, guide: guide(p) }));
        return;
      }
      const session = peers.get(peer);
      if (
        req.url !== "/intent" ||
        !session ||
        ![
          "TransferForge",
          "ClaimMail",
          "Enhance",
          "BuyMissing",
          "Craft",
          "Cultivate",
          "BeginTrial",
        ].includes(cmd?.op)
      )
        throw Error("INTENT");
      res.end(JSON.stringify(await execute(db, session, cmd)));
    } catch (error) {
      const code = error instanceof Error ? error.message : "";
      const known = ["TICKET", "PEER", "SIZE", "LEASE", "INTENT", "INVALID_COMMAND", "REQUEST_REUSED"];
      res.end(JSON.stringify({ ok: false, error: known.includes(code) ? code : "SERVER_BUSY" }));
    }
  });
}

-- One server namespace per shard. Keep progression and stack counts in a locked character row.
CREATE TABLE characters (
 server bigint NOT NULL, actor bigint NOT NULL, account bigint NOT NULL,
 revision bigint NOT NULL DEFAULT 0, state jsonb NOT NULL, capacity int NOT NULL DEFAULT 40 CHECK(capacity>0),
 PRIMARY KEY(server,actor), UNIQUE(server,account,actor)
);
CREATE TABLE sessions (
 server bigint NOT NULL, account bigint NOT NULL, actor bigint NOT NULL, lease uuid NOT NULL,
 last_seen timestamptz NOT NULL DEFAULT now(), PRIMARY KEY(server,account),
 FOREIGN KEY(server,account,actor) REFERENCES characters(server,account,actor)
);
CREATE TABLE wallets (
 server bigint NOT NULL,actor bigint NOT NULL,locked bigint NOT NULL DEFAULT 0 CHECK(locked>=0),
 free bigint NOT NULL DEFAULT 0 CHECK(free>=0),PRIMARY KEY(server,actor),
 FOREIGN KEY(server,actor) REFERENCES characters
);
CREATE TABLE items (
 server bigint NOT NULL,uid bigint NOT NULL,owner bigint NOT NULL,template text NOT NULL,
 status text NOT NULL CHECK(status IN ('BAG','MAIL','ESCROW')),bound boolean NOT NULL DEFAULT false,
 level int NOT NULL DEFAULT 0 CHECK(level BETWEEN 0 AND 15),failures int NOT NULL DEFAULT 0 CHECK(failures BETWEEN 0 AND 14),
 PRIMARY KEY(server,uid), FOREIGN KEY(server,owner) REFERENCES characters
);
CREATE INDEX item_owner ON items(server,owner,status);
CREATE TABLE listings (
 server bigint NOT NULL,uid bigint NOT NULL,seller bigint NOT NULL,price bigint NOT NULL CHECK(price>=10),
 status text NOT NULL CHECK(status IN ('OPEN','SOLD','CANCELLED','EXPIRED')),
 PRIMARY KEY(server,uid), FOREIGN KEY(server,uid) REFERENCES items, FOREIGN KEY(server,seller) REFERENCES characters
);
CREATE TABLE mailbox (
 server bigint NOT NULL,uid bigint NOT NULL,PRIMARY KEY(server,uid),FOREIGN KEY(server,uid) REFERENCES items
);
CREATE TABLE command_receipts (
 server bigint NOT NULL, actor bigint NOT NULL, request uuid NOT NULL, payload jsonb NOT NULL,
 result jsonb, committed_at timestamptz NOT NULL DEFAULT now(),PRIMARY KEY(server,actor,request)
);
CREATE TABLE reward_grants (
 server bigint NOT NULL, actor bigint NOT NULL, event text NOT NULL, slot text NOT NULL,uid bigint NOT NULL,
 PRIMARY KEY(server,actor,event,slot), FOREIGN KEY(server,uid) REFERENCES items DEFERRABLE INITIALLY DEFERRED
);
CREATE TABLE ledger (
 server bigint NOT NULL, issuer bigint NOT NULL, request uuid NOT NULL, line int NOT NULL,
 actor bigint NOT NULL, currency text NOT NULL CHECK(currency IN ('locked','free')),delta bigint NOT NULL,
 reason text NOT NULL,balance_after bigint NOT NULL CHECK(balance_after>=0),created_at timestamptz NOT NULL DEFAULT now(),
 PRIMARY KEY(server,issuer,request,line), FOREIGN KEY(server,actor) REFERENCES wallets
);
CREATE TABLE outbox (
 server bigint NOT NULL,actor bigint NOT NULL,revision bigint NOT NULL,result jsonb NOT NULL,
 created_at timestamptz NOT NULL DEFAULT now(),PRIMARY KEY(server,actor,revision)
);
CREATE TABLE resolved_events (
 server bigint NOT NULL, actor bigint NOT NULL, kind text NOT NULL, event text NOT NULL,
 PRIMARY KEY(server,actor,kind,event), FOREIGN KEY(server,actor) REFERENCES characters
);

CREATE TABLE encounters (
 server bigint NOT NULL,spawn text NOT NULL,snapshot jsonb NOT NULL,
 rolls jsonb,created_at timestamptz NOT NULL DEFAULT now(),PRIMARY KEY(server,spawn)
);
CREATE TABLE boss_grants (
 server bigint NOT NULL,spawn text NOT NULL,actor bigint NOT NULL,day_key date NOT NULL,
 shards int NOT NULL CHECK(shards=5),PRIMARY KEY(server,spawn,actor),
 UNIQUE(server,actor,day_key),FOREIGN KEY(server,spawn) REFERENCES encounters,
 FOREIGN KEY(server,actor) REFERENCES characters
);

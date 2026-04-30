-- AETHERIA · 02 · Tables (DDL)
-- Idempotent (CREATE TABLE IF NOT EXISTS).  Mirrors prisma/schema.prisma.
\connect aetheria
SET client_min_messages = WARNING;

-- ─────────────────── 2.1 Identity ───────────────────
CREATE TABLE IF NOT EXISTS users (
  id                BIGSERIAL PRIMARY KEY,
  email             CITEXT NOT NULL UNIQUE,
  password_hash     TEXT,
  oauth_provider    TEXT,
  oauth_subject     TEXT,
  email_verified_at TIMESTAMPTZ,
  status            TEXT NOT NULL DEFAULT 'active'
                    CHECK (status IN ('active','banned','suspended')),
  created_at        TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at        TIMESTAMPTZ NOT NULL DEFAULT now(),
  last_login_at     TIMESTAMPTZ,
  deleted_at        TIMESTAMPTZ,
  UNIQUE (oauth_provider, oauth_subject)
);

CREATE TABLE IF NOT EXISTS profiles (
  user_id        BIGINT PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  display_name   CITEXT NOT NULL UNIQUE,
  avatar_url     TEXT,
  country        CHAR(2),
  language       VARCHAR(16),
  account_level  INT NOT NULL DEFAULT 1 CHECK (account_level BETWEEN 1 AND 200),
  account_xp     INT NOT NULL DEFAULT 0 CHECK (account_xp >= 0),
  preferences    JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at     TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ─────────────────── 2.2 Characters & Skills ───────────────────
CREATE TABLE IF NOT EXISTS characters (
  id                  BIGSERIAL PRIMARY KEY,
  codename            VARCHAR(32) NOT NULL UNIQUE,
  name                VARCHAR(64) NOT NULL,
  class               VARCHAR(32) NOT NULL,
  role                VARCHAR(32) NOT NULL CHECK (role IN ('tank','dps','support','hybrid')),
  base_stats          JSONB NOT NULL,
  art_url             TEXT,
  lore                TEXT,
  unlock_requirement  JSONB,
  version             INT NOT NULL DEFAULT 1,
  created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at          TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS skills (
  id           BIGSERIAL PRIMARY KEY,
  character_id BIGINT NOT NULL REFERENCES characters(id) ON DELETE CASCADE,
  name         VARCHAR(64) NOT NULL,
  type         VARCHAR(16) NOT NULL CHECK (type IN ('active','passive')),
  ap_cost      INT NOT NULL DEFAULT 0 CHECK (ap_cost >= 0),
  cooldown     INT NOT NULL DEFAULT 0 CHECK (cooldown >= 0),
  effect       JSONB NOT NULL,
  icon_url     TEXT,
  created_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS character_skills (
  character_id BIGINT NOT NULL REFERENCES characters(id) ON DELETE CASCADE,
  skill_id     BIGINT NOT NULL REFERENCES skills(id)     ON DELETE CASCADE,
  slot         INT NOT NULL CHECK (slot BETWEEN 1 AND 6),
  PRIMARY KEY (character_id, slot),
  UNIQUE (character_id, skill_id)
);

CREATE TABLE IF NOT EXISTS user_characters (
  id                BIGSERIAL PRIMARY KEY,
  user_id           BIGINT NOT NULL REFERENCES users(id)       ON DELETE CASCADE,
  character_id      BIGINT NOT NULL REFERENCES characters(id),
  ascension         INT NOT NULL DEFAULT 0 CHECK (ascension BETWEEN 0 AND 6),
  xp                INT NOT NULL DEFAULT 0 CHECK (xp >= 0),
  equipped_skin_id  BIGINT,
  unlocked_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (user_id, character_id)
);

CREATE TABLE IF NOT EXISTS user_skills (
  user_id     BIGINT NOT NULL REFERENCES users(id)  ON DELETE CASCADE,
  skill_id    BIGINT NOT NULL REFERENCES skills(id),
  level       INT NOT NULL DEFAULT 1 CHECK (level BETWEEN 1 AND 10),
  unlocked_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, skill_id)
);

-- ─────────────────── 2.3 World ───────────────────
CREATE TABLE IF NOT EXISTS realms (
  id          BIGSERIAL PRIMARY KEY,
  name        VARCHAR(64) NOT NULL UNIQUE,
  theme       VARCHAR(64) NOT NULL,
  color_hex   VARCHAR(9)  NOT NULL,
  order_index INT NOT NULL UNIQUE,
  description TEXT
);

CREATE TABLE IF NOT EXISTS levels (
  id                 BIGSERIAL PRIMARY KEY,
  realm_id           BIGINT NOT NULL REFERENCES realms(id),
  level_number       INT NOT NULL UNIQUE CHECK (level_number BETWEEN 1 AND 100),
  name               VARCHAR(96) NOT NULL,
  type               VARCHAR(16) NOT NULL
                     CHECK (type IN ('story','combat','puzzle','treasure','boss','hidden','rift')),
  map                JSONB NOT NULL,
  encounter          JSONB NOT NULL,
  rewards            JSONB NOT NULL,
  difficulty         INT NOT NULL DEFAULT 1 CHECK (difficulty BETWEEN 1 AND 10),
  min_account_level  INT NOT NULL DEFAULT 1,
  discovery_secrets  JSONB,
  version            INT NOT NULL DEFAULT 1,
  created_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at         TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ─────────────────── 2.4 Items / Inventory ───────────────────
CREATE TABLE IF NOT EXISTS items (
  id         BIGSERIAL PRIMARY KEY,
  codename   VARCHAR(48) NOT NULL UNIQUE,
  name       VARCHAR(96) NOT NULL,
  tier       VARCHAR(16) NOT NULL
             CHECK (tier IN ('common','rare','epic','mythic','aetherforged')),
  type       VARCHAR(16) NOT NULL
             CHECK (type IN ('weapon','armor','relic','consumable','material','currency','skin')),
  effect     JSONB NOT NULL,
  icon_url   TEXT,
  max_stack  INT NOT NULL DEFAULT 1 CHECK (max_stack >= 1),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS inventory (
  id                            BIGSERIAL PRIMARY KEY,
  user_id                       BIGINT NOT NULL REFERENCES users(id)            ON DELETE CASCADE,
  item_id                       BIGINT NOT NULL REFERENCES items(id),
  quantity                      INT NOT NULL DEFAULT 1 CHECK (quantity > 0),
  equipped_to_user_character_id BIGINT REFERENCES user_characters(id) ON DELETE SET NULL,
  acquired_at                   TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (user_id, item_id, equipped_to_user_character_id)
);

-- ─────────────────── 2.5 Runs / SaveStates ───────────────────
-- runs is partitioned monthly by started_at to keep hot indexes small.
CREATE TABLE IF NOT EXISTS runs (
  id          BIGSERIAL,
  user_id     BIGINT NOT NULL REFERENCES users(id)  ON DELETE CASCADE,
  level_id    BIGINT NOT NULL REFERENCES levels(id),
  status      TEXT NOT NULL DEFAULT 'in_progress'
              CHECK (status IN ('in_progress','completed','failed','abandoned')),
  started_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
  ended_at    TIMESTAMPTZ,
  score       INT NOT NULL DEFAULT 0,
  stars       INT NOT NULL DEFAULT 0 CHECK (stars BETWEEN 0 AND 3),
  action_log  JSONB NOT NULL DEFAULT '[]'::jsonb,
  snapshot    JSONB NOT NULL DEFAULT '{}'::jsonb,
  PRIMARY KEY (id, started_at)
) PARTITION BY RANGE (started_at);

CREATE TABLE IF NOT EXISTS save_states (
  id             BIGSERIAL PRIMARY KEY,
  user_id        BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  slot           INT NOT NULL CHECK (slot BETWEEN 0 AND 3),
  payload        JSONB NOT NULL,
  schema_version INT NOT NULL DEFAULT 1,
  updated_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (user_id, slot)
);

-- ─────────────────── 2.6 Quests / Battle Pass ───────────────────
CREATE TABLE IF NOT EXISTS quests (
  id           BIGSERIAL PRIMARY KEY,
  codename     VARCHAR(64) NOT NULL UNIQUE,
  type         VARCHAR(16) NOT NULL
               CHECK (type IN ('daily','weekly','seasonal','story')),
  title        VARCHAR(128) NOT NULL,
  description  TEXT,
  requirements JSONB NOT NULL,
  rewards      JSONB NOT NULL,
  active_from  TIMESTAMPTZ,
  active_to    TIMESTAMPTZ
);

CREATE TABLE IF NOT EXISTS user_quests (
  user_id    BIGINT NOT NULL REFERENCES users(id)  ON DELETE CASCADE,
  quest_id   BIGINT NOT NULL REFERENCES quests(id),
  progress   JSONB NOT NULL DEFAULT '{}'::jsonb,
  status     TEXT NOT NULL DEFAULT 'active'
             CHECK (status IN ('active','completed','claimed')),
  started_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  claimed_at TIMESTAMPTZ,
  PRIMARY KEY (user_id, quest_id)
);

CREATE TABLE IF NOT EXISTS battle_pass_seasons (
  id        BIGSERIAL PRIMARY KEY,
  name      VARCHAR(96) NOT NULL,
  starts_at TIMESTAMPTZ NOT NULL,
  ends_at   TIMESTAMPTZ NOT NULL,
  tracks    JSONB NOT NULL,
  CHECK (ends_at > starts_at)
);

CREATE TABLE IF NOT EXISTS battle_pass_progress (
  user_id    BIGINT NOT NULL REFERENCES users(id)            ON DELETE CASCADE,
  season_id  BIGINT NOT NULL REFERENCES battle_pass_seasons(id),
  tier       INT NOT NULL DEFAULT 0  CHECK (tier >= 0),
  premium    BOOLEAN NOT NULL DEFAULT FALSE,
  xp         INT NOT NULL DEFAULT 0  CHECK (xp >= 0),
  PRIMARY KEY (user_id, season_id)
);

-- ─────────────────── 2.7 Social ───────────────────
CREATE TABLE IF NOT EXISTS guilds (
  id            BIGSERIAL PRIMARY KEY,
  name          VARCHAR(64) NOT NULL UNIQUE,
  tag           VARCHAR(4)  NOT NULL UNIQUE,
  description   TEXT,
  leader_user_id BIGINT NOT NULL REFERENCES users(id),
  level         INT NOT NULL DEFAULT 1,
  xp            INT NOT NULL DEFAULT 0,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS guild_members (
  guild_id     BIGINT NOT NULL REFERENCES guilds(id) ON DELETE CASCADE,
  user_id      BIGINT NOT NULL REFERENCES users(id)  ON DELETE CASCADE,
  role         TEXT NOT NULL DEFAULT 'member'
               CHECK (role IN ('leader','officer','member')),
  joined_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  contribution INT NOT NULL DEFAULT 0,
  PRIMARY KEY (guild_id, user_id)
);

CREATE TABLE IF NOT EXISTS friendships (
  -- canonical ordering: user_id < friend_id, enforced by trigger 05_triggers.sql
  user_id    BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  friend_id  BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  status     TEXT NOT NULL DEFAULT 'pending'
             CHECK (status IN ('pending','accepted','blocked')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, friend_id),
  CHECK (user_id < friend_id)
);

CREATE TABLE IF NOT EXISTS chat_messages (
  id           BIGSERIAL,
  channel_type TEXT NOT NULL CHECK (channel_type IN ('global','guild','party','whisper')),
  channel_id   BIGINT,
  sender_id    BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  content      TEXT NOT NULL,
  created_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
  flagged      BOOLEAN NOT NULL DEFAULT FALSE,
  PRIMARY KEY (id, created_at)
) PARTITION BY RANGE (created_at);

-- ─────────────────── 2.8 PvP & Ranking ───────────────────
CREATE TABLE IF NOT EXISTS pvp_matches (
  id             BIGSERIAL PRIMARY KEY,
  mode           VARCHAR(8) NOT NULL CHECK (mode IN ('1v1','3v3','raid')),
  status         TEXT NOT NULL DEFAULT 'matchmaking'
                 CHECK (status IN ('matchmaking','running','finished','aborted')),
  started_at     TIMESTAMPTZ,
  ended_at       TIMESTAMPTZ,
  winner_user_id BIGINT REFERENCES users(id),
  region         TEXT NOT NULL DEFAULT 'ap-southeast',
  server_seed    BYTEA NOT NULL
);

CREATE TABLE IF NOT EXISTS pvp_match_players (
  id         BIGSERIAL PRIMARY KEY,
  match_id   BIGINT NOT NULL REFERENCES pvp_matches(id) ON DELETE CASCADE,
  user_id    BIGINT NOT NULL REFERENCES users(id)       ON DELETE CASCADE,
  lineup     JSONB NOT NULL,
  score      INT NOT NULL DEFAULT 0,
  mmr_before INT NOT NULL DEFAULT 0,
  mmr_after  INT NOT NULL DEFAULT 0,
  result     TEXT CHECK (result IN ('win','loss','draw')),
  UNIQUE (match_id, user_id)
);

CREATE TABLE IF NOT EXISTS mmr (
  user_id      BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  mode         VARCHAR(8) NOT NULL CHECK (mode IN ('1v1','3v3','raid')),
  mmr          INT NOT NULL DEFAULT 1000,
  peak_mmr     INT NOT NULL DEFAULT 1000,
  season_games INT NOT NULL DEFAULT 0,
  season_wins  INT NOT NULL DEFAULT 0,
  updated_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, mode)
);

CREATE TABLE IF NOT EXISTS leaderboards (
  id          BIGSERIAL PRIMARY KEY,
  mode        VARCHAR(8) NOT NULL,
  season_id   BIGINT NOT NULL REFERENCES battle_pass_seasons(id),
  user_id     BIGINT NOT NULL REFERENCES users(id),
  rank        INT NOT NULL,
  score       INT NOT NULL,
  captured_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (mode, season_id, user_id)
);

-- ─────────────────── 2.9 Marketplace ───────────────────
CREATE TABLE IF NOT EXISTS shop_items (
  id             BIGSERIAL PRIMARY KEY,
  item_id        BIGINT NOT NULL REFERENCES items(id),
  currency_type  VARCHAR(8) NOT NULL CHECK (currency_type IN ('gold','aether')),
  price          INT NOT NULL CHECK (price > 0),
  available_from TIMESTAMPTZ,
  available_to   TIMESTAMPTZ,
  stock          INT
);

CREATE TABLE IF NOT EXISTS transactions (
  id            BIGSERIAL PRIMARY KEY,
  user_id       BIGINT NOT NULL REFERENCES users(id)      ON DELETE CASCADE,
  shop_item_id  BIGINT NOT NULL REFERENCES shop_items(id),
  currency_type VARCHAR(8) NOT NULL,
  amount        INT NOT NULL CHECK (amount > 0),
  status        TEXT NOT NULL DEFAULT 'pending'
                CHECK (status IN ('pending','completed','refunded','failed')),
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ─────────────────── 2.10 System ───────────────────
CREATE TABLE IF NOT EXISTS audit_log (
  id            BIGSERIAL,
  actor_user_id BIGINT REFERENCES users(id) ON DELETE SET NULL,
  action        VARCHAR(64) NOT NULL,
  target_type   VARCHAR(48),
  target_id     VARCHAR(64),
  payload       JSONB NOT NULL DEFAULT '{}'::jsonb,
  ip            INET,
  user_agent    TEXT,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (id, created_at)
) PARTITION BY RANGE (created_at);

CREATE TABLE IF NOT EXISTS feature_flags (
  key        VARCHAR(96) PRIMARY KEY,
  value      JSONB NOT NULL,
  updated_by BIGINT REFERENCES users(id),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

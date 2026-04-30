# AETHERIA — Step 3 · Database Schema & Bootstrap Scripts

**Status**: ✅ done (Step 3 / 7).
**Verified**: scripts run cleanly against PostgreSQL 16 — see *§5 Verification* below.

This document is the hand-off note from Step 3 to Step 4 (coding). The deliverables themselves
live under [`db/`](../db/), and this doc is just the overview + how-to.

---

## 1. Inputs consumed
- `docs/02_DATABASE_DESIGN.md` (logical model)
- `docs/02_TECH_STACK.md` (Prisma 5 + Postgres 16 + Redis 7 confirmed)
- `docs/02_FUNCTION_LIST.md` (CRUD surface mapped to tables)

## 2. Deliverables

| Path                                       | Purpose                                              |
|--------------------------------------------|------------------------------------------------------|
| `db/prisma/schema.prisma`                  | Canonical Prisma schema (used by app)                |
| `db/sql/00_init_db.sql`                    | DB + 3 roles (`aetheria_app/_readonly/_migrator`)    |
| `db/sql/01_extensions.sql`                 | citext, pgcrypto, pg_trgm, btree_gin                 |
| `db/sql/02_schema.sql`                     | All tables (idempotent CREATE TABLE IF NOT EXISTS)   |
| `db/sql/03_indexes.sql`                    | B-tree, BRIN, GIN/jsonb_path_ops, trigram            |
| `db/sql/04_partitions.sql`                 | Monthly partitions for runs / chat_messages / audit_log + helper fn |
| `db/sql/05_triggers.sql`                   | updated_at touchers, friendship canonicalizer, single-leader guard |
| `db/sql/10_seed_realms.sql`                | 6 realms + Aether Rift                               |
| `db/sql/11_seed_characters.sql`            | 8 starter heroes (canonical lore from §5 guideline)  |
| `db/sql/12_seed_skills.sql`                | 48 skills + slotting (4 active + 2 passive each)     |
| `db/sql/13_seed_items.sql`                 | 23 items + 10 shop entries (gold + aether)           |
| `db/sql/14_seed_levels.sql`                | 10 hand-designed + 90 procedural = **100 levels**    |
| `db/sql/15_seed_quests.sql`                | 4 character-unlock + 3 daily + 2 weekly + 1 seasonal |
| `db/sql/16_seed_battle_pass.sql`           | Season 1 + 5 feature flags                           |
| `db/sql/99_drop_all.sql`                   | dev-only nuke                                        |
| `db/seed/seed.ts`                          | Prisma `db seed` partial seeder (realms + characters)|
| `db/run_all.sh`                            | one-shot bootstrap runner                            |
| `db/README.md`                             | how to run / reset / migrate                         |

## 3. Design highlights

### 3.1 Why both Prisma schema and raw SQL?
Prisma owns the application data model (typed access from Next.js / API). Raw SQL owns three
things Prisma cannot express directly:

1. **Partitioning** — `runs`, `chat_messages`, `audit_log` are `PARTITION BY RANGE (started_at|created_at)`.
2. **BRIN + GIN indexes** — `BRIN(created_at)`, `GIN (... jsonb_path_ops)`, `GIN (content gin_trgm_ops)`.
3. **Triggers** — `updated_at` touch, friendship canonical order, single-leader guard, monthly partition helper.

In the dev workflow, Prisma generates the **base** migration, and the raw SQL is appended via
`prisma migrate dev --create-only` then `prisma migrate deploy`.

### 3.2 Idempotency
Every DDL file uses `IF NOT EXISTS`. Every seed insert uses `ON CONFLICT … DO NOTHING`.
`bash db/run_all.sh` is safe to re-run.

### 3.3 Levels: 10 + 90 strategy
Per Step-1 lore (`docs/01_GAME_GUIDELINE.md`), the game has 100 levels split across 6 realms +
Aether Rift. The schema is **data-driven**, so we do not hard-code level logic — designers upsert
each row by `level_number`. Seed `14_*` ships:

* **10 fully designed** signature levels (1, 8, 16, 17, 32, 50, 64, 80, 96, 100): rich `map`,
  `encounter` (waves, AI, boss phases, time limits), `rewards`, `discovery_secrets`.
* **90 procedural** levels generated via `generate_series(1,100)` and a CASE template that picks
  realm / type from level number — sufficient for the framework to be exercised end-to-end during
  Step 4 coding.

### 3.4 Roles & least-privilege
| Role                | Purpose                          |
|---------------------|----------------------------------|
| `aetheria_app`      | runtime DML (SELECT/INSERT/UPDATE/DELETE) |
| `aetheria_readonly` | reporting / BI                   |
| `aetheria_migrator` | DDL (Prisma owner)               |

The app runs as `aetheria_app` only. Migrations use the migrator role from CI/CD, never from
production app pods.

### 3.5 Hot-path performance
| Query                                                 | Index                                              |
|-------------------------------------------------------|----------------------------------------------------|
| Inventory list per user                               | `inventory_user_idx`                               |
| Active quests per user                                | `user_quests_user_status_idx`                      |
| In-progress runs per user                             | `runs_user_status_idx`                             |
| Leaderboard read                                      | Redis ZSET (primary) → `leaderboard_mode_season_rank_idx` (snapshot) |
| Chat history (channel, recent)                        | `chat_msg_channel_time_idx` + monthly partition    |
| Audit lookups (actor / action)                        | `audit_actor_time_idx`, `audit_action_time_idx`    |
| Level reward filter                                   | `levels_rewards_gin` (jsonb_path_ops)              |

## 4. How to run

See [`db/README.md`](../db/README.md) for the complete walk-through.

```bash
# Postgres 16 already running locally with superuser known
export PG_SUPER='postgres://postgres:postgres@localhost:5432/postgres'
export PG_AETH='postgres://aetheria_migrator:CHANGE_ME_mig@localhost:5432/aetheria'
bash db/run_all.sh
```

Then app uses `DATABASE_URL=postgres://aetheria_app:CHANGE_ME_app@localhost:5432/aetheria`.

## 5. Verification (rerun in CI)

```sql
-- 7 realms, with levels 1..100 evenly split (16 per realm 1-6, 4 in Aether Rift):
SELECT realm.name, COUNT(l.id), MIN(l.level_number), MAX(l.level_number)
  FROM realms realm LEFT JOIN levels l ON l.realm_id=realm.id
  GROUP BY realm.name, realm.order_index ORDER BY realm.order_index;
-- ► Verdant Reach 16/1/16, Ember Wastes 16/17/32, …, Aether Rift 4/97/100

-- 48 skill slots filled
SELECT COUNT(*) FROM character_skills; -- ► 48

-- Partitions auto-created for the current + 2 future months
SELECT relname FROM pg_class
 WHERE relname ~ '^(runs|chat_messages|audit_log)_(default|y\d{4}m\d{2})$'
 ORDER BY relname;
```

All three checks pass on the local validation run (see commit history).

## 6. Hand-off to Step 4 (coding)

Step 4 will:
1. Author **`Step4_SCHEDULE.md`** (Step 4.1) — splitting frontend/backend/realtime/raid/PvP into
   ≤ 1-day chunks so memory does not blow up.
2. Use `db/prisma/schema.prisma` + `prisma generate` to produce the typed client.
3. Wire each function in `docs/02_FUNCTION_LIST.md` to a tRPC procedure or socket event.
4. Save / load logic uses `save_states` (slot 0 = autosave, 1–3 manual).
5. Anti-cheat replay uses `runs.action_log` (lockstep tick log) — already documented in flows.

# Aetheria · Database

This folder is **the single source of truth for the Aetheria PostgreSQL schema** (`db_name = aetheria`).

## Layout

```
db/
├── prisma/schema.prisma        canonical Prisma schema (generated client = @prisma/client)
├── sql/
│   ├── 00_init_db.sql          DB + roles (run as superuser ONCE)
│   ├── 01_extensions.sql       citext, pgcrypto, pg_trgm, btree_gin
│   ├── 02_schema.sql           tables (CREATE TABLE IF NOT EXISTS)
│   ├── 03_indexes.sql          indexes (BRIN + B-tree + GIN)
│   ├── 04_partitions.sql       monthly partitions (runs / chat / audit)
│   ├── 05_triggers.sql         updated_at + friendship canonical + single-leader guards
│   ├── 10_seed_realms.sql      6 realms + Aether Rift
│   ├── 11_seed_characters.sql  8 starter characters
│   ├── 12_seed_skills.sql      48 skills + character_skills slotting
│   ├── 13_seed_items.sql       items, currencies, shop entries
│   ├── 14_seed_levels.sql      10 hand-designed + 90 procedural = 100 levels
│   ├── 15_seed_quests.sql      character-unlock + daily/weekly/seasonal samples
│   ├── 16_seed_battle_pass.sql Season 1 + feature flags
│   └── 99_drop_all.sql         dev-only nuke
├── seed/seed.ts                Prisma-based partial seeder (realms + characters)
├── run_all.sh                  one-shot bootstrap runner
└── README.md                   you are here
```

## Bootstrap a fresh local Postgres

```bash
# 0. start a postgres 16 server somehow (docker, brew, scoop…)
docker run --name aetheria-pg -e POSTGRES_PASSWORD=postgres -p 5432:5432 -d postgres:16

# 1. set DSNs
export PG_SUPER='postgres://postgres:postgres@localhost:5432/postgres'
export PG_AETH='postgres://aetheria_migrator:CHANGE_ME_mig@localhost:5432/aetheria'

# 2. run the bundle (creates DB + roles, applies schema, seeds reference data)
bash db/run_all.sh
```

After that the app uses:
```
DATABASE_URL=postgres://aetheria_app:CHANGE_ME_app@localhost:5432/aetheria
```

## Prisma flow (recommended for development)

```bash
cd db/prisma
npx prisma generate                            # generate client
npx prisma migrate dev --name init             # creates a migration from schema.prisma
npx prisma db seed                             # runs db/seed/seed.ts (realms + characters only)
```

Then run the rest of the seed files via `psql` (skills, items, levels, quests, battle pass) — they
are kept in raw SQL because the procedural-100-levels and 48-skills payload is too verbose for
a typescript seeder.

## Re-run safety

* All DDL files are idempotent (`IF NOT EXISTS`).
* All seed `INSERT`s use `ON CONFLICT DO NOTHING`.
* Re-running `bash db/run_all.sh` against an existing DB is safe.

## Resetting in dev

```bash
psql "$PG_AETH" -f db/sql/99_drop_all.sql
bash db/run_all.sh
```

## Why both Prisma schema and raw SQL?

* **Prisma schema** is what the application code uses (type-safe queries).
* **Raw SQL** captures things Prisma cannot model directly: BRIN indexes, partitioning, triggers,
  partial indexes, `gin_trgm_ops`. These are applied as **manual migration steps** that we add to the
  Prisma migration history via `prisma migrate dev --create-only` + paste, or via `prisma db execute`.

## Roles

| Role                 | Privileges                          | Used by         |
|----------------------|-------------------------------------|-----------------|
| `aetheria_app`       | SELECT/INSERT/UPDATE/DELETE on all  | Next.js / API   |
| `aetheria_readonly`  | SELECT only                         | Reporting / BI  |
| `aetheria_migrator`  | Owner (DDL)                         | Prisma migrate  |

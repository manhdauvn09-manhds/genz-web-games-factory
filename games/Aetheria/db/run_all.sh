#!/usr/bin/env bash
# AETHERIA · DB bootstrap (dev / staging)
# Usage:
#   PG_SUPER=postgres://postgres:pass@localhost:5432/postgres \
#   PG_AETH=postgres://aetheria_migrator:CHANGE_ME_mig@localhost:5432/aetheria \
#   ./run_all.sh
#
# Order matters: 00 must run as superuser, the rest as `aetheria_migrator`.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SQL="$HERE/sql"

PG_SUPER="${PG_SUPER:?set PG_SUPER (postgres superuser DSN) before running}"
PG_AETH="${PG_AETH:?set PG_AETH (aetheria_migrator DSN) before running}"

echo ">> 00 init db + roles  (as superuser)"
psql "$PG_SUPER" -v ON_ERROR_STOP=1 -f "$SQL/00_init_db.sql"

for f in 01_extensions.sql 02_schema.sql 03_indexes.sql 04_partitions.sql 05_triggers.sql \
         10_seed_realms.sql 11_seed_characters.sql 12_seed_skills.sql 13_seed_items.sql \
         14_seed_levels.sql 15_seed_quests.sql 16_seed_battle_pass.sql; do
  echo ">> $f"
  psql "$PG_AETH" -v ON_ERROR_STOP=1 -f "$SQL/$f"
done
echo ">> done"

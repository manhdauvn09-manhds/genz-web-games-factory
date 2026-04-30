# AETHERIA — Master Schedule & Status
*Updated continuously. Each step writes its progress here.*

## Legend
- ⬜ pending · 🟨 in progress · ✅ done · ⚠️ blocked

## Top-Level Plan
| # | Step                                       | Status | %  | Notes                                            |
|---|--------------------------------------------|--------|----|--------------------------------------------------|
| 1 | Game scenario + guideline (md+pdf)         | ✅     | 100| name=Aetheria, guideline + lore done             |
| 2 | Architecture / Tech-stack / DB design      | ✅     | 100| 5 docs (arch, stack, db, fn, flows) + 5 PDFs     |
| 3 | Database schema + scripts                  | ✅     | 100| Prisma + SQL DDL/seed; verified on PG 16.13      |
| 4 | Coding (sub-schedule below)                | 🟨     | 0  | NEXT: write Step 4.1 sub-schedule then implement |
| 5 | Code review                                | ⬜     | 0  |                                                  |
| 6 | Unit + Integration tests                   | ⬜     | 0  |                                                  |
| 7 | Quality gate                               | ⬜     | 0  |                                                  |

## Step 1 — sub tasks
| # | Task                                | Status | Output                                |
|---|-------------------------------------|--------|---------------------------------------|
| 1.1 | Pick game name (<10 chars)        | ✅     | `Aetheria`                            |
| 1.2 | Write guideline MD                | ✅     | `docs/01_GAME_GUIDELINE.md`           |
| 1.3 | Generate PDF                      | ✅     | `docs/01_GAME_GUIDELINE.pdf`          |
| 1.4 | Create memory + schedule + buglist scaffolding | ✅ | `memory/`, `schedule/`, `buglist/`  |

## Step 2 — sub tasks
| # | Task                                | Status | Output                                |
|---|-------------------------------------|--------|---------------------------------------|
| 2.1 | Architecture (layers, modules, deploy) | ✅ | `docs/02_ARCHITECTURE.md/.pdf`        |
| 2.2 | Tech stack with rationale         | ✅     | `docs/02_TECH_STACK.md/.pdf`          |
| 2.3 | Database design (logical + indexing) | ✅  | `docs/02_DATABASE_DESIGN.md/.pdf`     |
| 2.4 | Function / module list            | ✅     | `docs/02_FUNCTION_LIST.md/.pdf`       |
| 2.5 | Flows: auth/save/combat/levelup/MMR/quest/raid/shop/anti-cheat/state-machine | ✅ | `docs/02_FLOWS.md/.pdf` |

## Step 3 — sub tasks
| #   | Task                                                  | Status | Output                                |
|-----|-------------------------------------------------------|--------|---------------------------------------|
| 3.1 | Author `prisma/schema.prisma`                         | ✅     | `db/prisma/schema.prisma`             |
| 3.2 | DDL split (init/extensions/schema/indexes/parts/triggers) | ✅ | `db/sql/00_*..05_*.sql`               |
| 3.3 | Seed: realms, characters, skills, items, levels, quests, BP | ✅ | `db/sql/10_*..16_*.sql`               |
| 3.4 | Runner script + Prisma seed + README                  | ✅     | `db/run_all.sh`, `db/seed/seed.ts`, `db/README.md` |
| 3.5 | Local PG bootstrap & verification                     | ✅     | 7 realms / 100 levels / 48 skills / partitions ok |
| 3.6 | Step-3 hand-off doc + PDF                             | ✅     | `docs/03_DB_SCHEMA.md` + `.pdf`       |

## Step 4 — sub-schedule (Step 4.1 ✅ done)
Authored in [`docs/04_CODING_SCHEDULE.md`](../docs/04_CODING_SCHEDULE.md).
Detail-design log lives in [`docs/04_DETAIL_DESIGN.md`](../docs/04_DETAIL_DESIGN.md) (append-only).

| # | Chunk                                              | Status | Doc / commit                  |
|---|----------------------------------------------------|--------|-------------------------------|
| 4.1 | Coding sub-schedule (this file's plan)           | ✅     | `docs/04_CODING_SCHEDULE.md`  |
| 4.A1 | Monorepo skeleton (pnpm + turbo)                | ⬜     |                               |
| 4.A2 | Tooling: ESLint, Prettier, vitest, playwright   | ⬜     |                               |
| 4.A3 | Next.js 15 app shell + design tokens            | ⬜     |                               |
| 4.A4 | Backend skeleton (tRPC + Fastify + Prisma)      | ⬜     |                               |
| 4.B1..4.K3 | (see 04_CODING_SCHEDULE.md for the full 27 chunks) | ⬜ |                          |

## Bug counters (rolling)
- Review:     0
- UT:         0
- IT:         0
- QualityGate: 0

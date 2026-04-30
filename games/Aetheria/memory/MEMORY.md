# AETHERIA - PROJECT MEMORY

> **Purpose**: Persistent memory file. If a session pauses/resumes, READ THIS FIRST.
> **Always update** this file at the end of every step or sub-task.

---

## Project Identity
- **Game name**: `Aetheria` (8 chars)
- **Genre**: Online Strategy + Exploration + Combat (Fantasy)
- **Target platform**: Web (browser) — desktop & mobile responsive
- **Output root (Linux)**: `/home/user/genz-web-games-factory/games/Aetheria/`
- **Output root (Windows mirror)**: `E:\SourceCode\GAMES\Aetheria\`
- **Git branch (latest)**: `claude/optimistic-fermat-0Ee59` (Step 3 onward)
- **Previous branches**: `claude/optimistic-fermat-Widt8` (Step 1), `claude/optimistic-fermat-Widt8` (Step 2)

## Folder Layout
```
games/Aetheria/
├── docs/        # design docs (md + pdf)
├── schedule/    # work breakdown, status, %
├── buglist/     # BugList.md (all bugs found)
├── memory/      # MEMORY.md (this file) + per-step notes
├── db/          # schema, migrations, seed scripts
├── src/         # source code (frontend + backend)
└── tests/       # unit + integration tests
```

## Step Status
| Step | Title                                          | Status      | %   |
|------|------------------------------------------------|-------------|-----|
| 1    | Game scenario + guideline (md+pdf)             | DONE        | 100 |
| 2    | Architecture, tech stack, DB design, flows     | DONE        | 100 |
| 3    | DB schema + scripts                            | DONE        | 100 |
| 4    | Coding (sub-schedule + phased)                 | IN PROGRESS | 4   |
|      | └─ 4.1 sub-schedule authored                   | DONE        | 100 |
|      | └─ 4.A1..K3 (27 chunks)                        | NEXT        | 0   |
| 5    | Code review (maintainability/security/logic)   | PENDING     | 0   |
| 6    | Unit + Integration tests (C0=100%, C1>90%)     | PENDING     | 0   |
| 7    | Quality gate report (security + SEO)           | PENDING     | 0   |

## Tomorrow's First Actions (must read on resume)
1. **Repo pivot still open** — USER wants Aetheria in `https://github.com/manhdauvn09-manhds/Aetheria.git`,
   but every session so far has only had MCP scoped to `manhdauvn09-manhds/genz-web-games-factory`.
   Steps 1–3 commits sit on branches under that repo (current: `claude/optimistic-fermat-0Ee59`).
   On the move, either move the entire `games/Aetheria/` subtree to the root of a new repo, or
   keep it as a games sub-folder. Keep both options open.
2. **Step 4.1 — coding sub-schedule.** Slice the build into chunks small enough that each fits a
   session window without context blow-out. Suggested slices (see `docs/02_FUNCTION_LIST.md` and
   `docs/02_FLOWS.md`):
   - 4.A monorepo + tooling skeleton (Next.js 15, tRPC, Prisma, ESLint, vitest, playwright)
   - 4.B auth (email + OAuth), session, rate-limit
   - 4.C profile + save_states + autosave socket
   - 4.D world: realms / levels listing + level detail loader
   - 4.E combat engine (turn manager, hex grid, AP, statuses)
   - 4.F inventory + items + shop (gold + aether)
   - 4.G quests + battle pass + leaderboards (Redis ZSET wiring)
   - 4.H social: guilds, friendships, chat (Socket.IO + partitioned table)
   - 4.I PvP matchmaking + MMR + replay/anti-cheat
   - 4.J menu UX polish: start / continue / save-anywhere; SEO basics
3. Each chunk = small md doc under `docs/04/<chunk>.md` + folder-structure md + buglist updates.

## Key Decisions
- Use TypeScript end-to-end (Next.js 15 + Node + tRPC) — to be confirmed in Step 2.
- 100 levels = data-driven (level definitions in DB / JSON), not 100 hand-coded files.
- 5–10 sample levels fully implemented; framework supports adding the rest.
- PDF generation: ReportLab (Python) on this Linux env. MD is canonical source.

## Resume Checklist (next session)
1. Read this file.
2. Read `schedule/SCHEDULE.md` for current sub-task progress.
3. Read latest `docs/*.md` and `buglist/BugList.md`.
4. Continue from the next PENDING step.

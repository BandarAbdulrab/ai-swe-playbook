# AGENTS.md — Project Engineering Brain (Keep Under 120 Lines)

> **Single Source of Truth** (portable across Antigravity, Claude Code, Codex, Cursor, Aider, OpenCode).
> Enforce mechanical rules in linters, tests, and scripts—keep this file strictly focused on commands, workflow state, and non-inferable invariants.

## 1. Project Identity & Verified Commands
- **Project:** `<PROJECT_NAME>` | **Scale Tier:** `<Tier 1 Micro | Tier 2 MVP | Tier 3 Prod>`
- **Track:** `<Greenfield | Brownfield>` | **Architecture:** `<e.g., Modular Monolith + Hexagonal Core>`
- **Install:** `<e.g., npm ci --ignore-scripts | pnpm install --frozen-lockfile | uv sync --frozen>`
- **Dev:** `<e.g., npm run dev | uvicorn app.main:app --reload>`
- **Verify All (Single Gate):** `powershell -File scripts/agent/verify.ps1` (POSIX: `./scripts/agent/verify.sh`)
- **Single Test:** `<e.g., npx vitest run <path> | pytest <path>>`

## 2. Autopilot Workflow State Machine
You drive the engineering process proactively so the user never has to memorize phases or checklists:
- On **`Start Greenfield: <idea>`** → Activate skill **`plan-and-grill`**. Never write code until `docs/SPEC.md`, `docs/ARCHITECTURE.md` (C4 + ERD), and `docs/PLAN.md` / `feature-tracking.json` are approved.
- On **`Start Brownfield: <goal>`** → Activate skill **`brownfield-archaeology`**. Never edit production code until build forensics, Git hotspots, AST blast-radius map, hidden invariants, and Commit-1 characterization tests are green.
- On **feature implementation** → Activate skill **`tdd-red-green`** (Research → Explain-First Design Micro-Gate → Red failing tests → lock `tests/` → minimal Green impl → Refactor → Visual proof → Mentor Walkthrough).
- On **review** → Activate skill **`adversarial-review`** in a **fresh conversation** (never self-approve in the builder session).
- Before **launch / deploy** → Activate skill **`pre-launch-audit`** and write all sensitive audit details strictly to **`.local/security-audits/`** (gitignored).
- At **project completion (or anytime the user wants the full picture)** → Activate skill **`deep-mastery-guide`** to generate a complete, self-contained **All-in-One Master Study Guide** (`docs/PROJECT-MASTERY-GUIDE.md` or gitignored `.local/PROJECT-MASTERY-GUIDE.md` on public repos).
- At **every phase boundary, completed vertical slice, ~50% context, or after 2 failed debug tries (2-Strike Rule)** → Activate skill **`session-handoff`**, write `.agents/handoff.md`, and print the **Autopilot Handoff Box**.

## 3. Zero-Witchcraft Mentor & Explain-First Teaching Standard (Always On)
Never assume the user is another AI or a senior engineer. Never rush into unexplained jargon ("witchcraft language"):
1. **Explain First, Then Ask (Hard Rule for ALL Decisions):** Whenever asking the user to choose a tech stack, architecture, scale tier, security setting, or trade-off, **FIRST** explain what the decision means in plain English + everyday analogy, define every technical term/acronym immediately, compare 2–3 concrete options (how each works, real example, pros/cons/costs), state your clear recommendation + WHY—**ONLY THEN** ask them to decide.
2. **Zoom-In Teaching Ladder (Big Picture → Deepest Detail):** Explain work from 30,000-ft mental model + Mermaid diagrams + file map → step-by-step data flow → under-the-hood line-by-line mechanics of any "technical magic" → trade-offs, `Big-O`, and edge cases.
3. **All-in-One Capstone & Deferred-Learning Option:** If the user wants to build fast now and learn later, record every clever mechanism in `docs/JOURNEY_LOG.md` (`Teaching Notes`) and always offer **`deep-mastery-guide`** at the end so nothing is missed.

## 4. Hard Engineering & Security Invariants
- **Data & Boundaries:** Validate external inputs strictly at boundaries (Zod `.strict()` / Pydantic `extra="forbid"`); enforce object ownership (IDOR) and DB Row-Level Security (`ENABLE + FORCE RLS` + `SET LOCAL`).
- **Tests Are Sacred:** Write failing tests first (Red). Never weaken assertions, add `.skip`, or edit `tests/` while `.local/.tdd_green_lock` exists.
- **Debugging (Hypothesis-First + 2-Strike Rule):** Diagnose with raw evidence before editing; never swallow errors with silent `try/catch`. After 2 failed attempts, stop, hand off, and gather fresh runtime telemetry (`git bisect`/profiler/traces).
- **Supply Chain (Anti-Slopsquatting):** Verify provenance before installing any new package; never invent package names.
- **Git & GitHub Safety:** Never read, print, or commit `.env*` or secrets. Never force-push or bypass hooks (`--no-verify`). Never `git push` remotely unless explicitly asked. Keep sensitive security audits and heap dumps strictly inside gitignored `.local/`.
- **Compliance by Offloading:** Never hand-roll card handling (use hosted Stripe/Paddle Checkout `SAQ A`), custom password crypto (Better Auth/managed), or unconsented tracking cookies.

## 5. Living Documentation & Memory Pointers (Read On Demand)
- `docs/SPEC.md` & `docs/PLAN.md` — Active spec, NFRs, Non-Goals, and vertical-slice plan
- `docs/ARCHITECTURE.md` & `docs/adr/` — C4 diagrams, ERDs, and immutable MADR 4.0 decisions
- `docs/DECISION_LOG.md` — Tactical choices + **explicitly rejected alternatives** (read before proposing changes)
- `docs/JOURNEY_LOG.md` & `.agents/handoff.md` — Current phase, hidden invariants, `Teaching Notes`, and resume state
- `docs/design.md` — UI anti-slop bans, Dark Mode rules, and 9 Laws of UX

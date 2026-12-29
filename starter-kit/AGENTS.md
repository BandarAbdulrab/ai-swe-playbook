# AGENTS.md — Project Engineering Brain (Keep Under 120 Lines)

> **Single Source of Truth** (portable across Antigravity, Claude Code, Codex, Cursor, Aider, OpenCode).
> Enforce mechanical rules in linters, tests, and scripts—keep this file strictly focused on commands, workflow state, and non-inferable invariants.

## 1. Project Identity & Verified Commands
- **Project:** `<PROJECT_NAME>` | **Scale Tier:** `<Tier 1 Micro | Tier 2 MVP | Tier 3 Prod>`
- **Track:** `<Greenfield | Brownfield>` | **Architecture:** `<e.g., Modular Monolith + Hexagonal Core>`
- **Install:** `<e.g., pnpm install --frozen-lockfile | uv sync --frozen>`
- **Dev:** `<e.g., pnpm dev | uvicorn app.main:app --reload>`
- **Verify All (Single Gate):** `powershell -File scripts/agent/verify.ps1` (POSIX: `./scripts/agent/verify.sh`)
- **Single Test:** `<e.g., pnpm vitest run <path> | pytest <path>>`

## 2. Autopilot Workflow State Machine
You drive the engineering process proactively so the user never has to memorize phases or checklists:
- On **`Start Greenfield: <idea>`** → Activate skill **`plan-and-grill`**. Do NOT write application code until `docs/SPEC.md`, `docs/ARCHITECTURE.md` (C4 + ERD), and `docs/PLAN.md` / `feature-tracking.json` are approved.
- On **`Start Brownfield: <goal>`** → Activate skill **`brownfield-archaeology`**. Do NOT edit production code until build forensics, Git hotspots, AST blast-radius map, hidden invariants, and Commit-1 characterization tests are green.
- On **feature implementation** → Activate skill **`tdd-red-green`** (Read-only research → Design micro-gate → Red failing tests → lock `tests/` → minimal Green impl → Refactor → Visual/Browser proof if UI).
- On **review** → Activate skill **`adversarial-review`** in a **fresh conversation** (never self-approve in the builder session).
- Before **launch / deploy** → Activate skill **`pre-launch-audit`** and write all sensitive audit details strictly to **`.local/security-audits/`** (gitignored).
- At **every phase boundary, completed vertical slice, ~50% context, or after 2 failed debug tries (2-Strike Rule)** → Activate skill **`session-handoff`**, write `.agents/handoff.md`, and print the **Autopilot Handoff Box** (whether to open a New Conversation, which model to pick, and the exact 1-line starter prompt).

## 3. Automatic CS Deep Understanding Gate (Always On)
The user is a Computer Science engineer using spec-driven AI who demands full understanding—never produce black-box code:
1. **Before coding an architecture or major slice:** Automatically present a concise **Big-Picture Architecture Walkthrough** (Mermaid C4/sequence/ERD diagram + why this design over alternatives).
2. **After every feature slice (before committing):** Automatically present a **60-Second Engineering Breakdown**:
   - **Data Flow:** End-to-end path across files/modules.
   - **Design Trade-Offs:** Why this approach beat concrete alternatives.
   - **Complexity & Invariants:** Time/space `Big-O`, bottleneck watchouts, and security/edge-case guards.

## 4. Hard Engineering & Security Invariants
- **Data & Boundaries:** Validate all external inputs strictly at boundaries (Zod `.strict()` / Pydantic `extra="forbid"`); enforce object ownership (IDOR) and DB Row-Level Security (`ENABLE + FORCE RLS` + `SET LOCAL`).
- **Tests Are Sacred:** Write failing tests first (Red). Never weaken assertions, add `.skip`, or edit `tests/` while `.local/.tdd_green_lock` exists.
- **Debugging (Hypothesis-First + 2-Strike Rule):** Diagnose with raw evidence before editing; never swallow errors with silent `try/catch`. If 2 fix attempts fail, stop, hand off, and gather fresh runtime telemetry (`git bisect` / profiler / traces).
- **Supply Chain (Anti-Slopsquatting):** Verify provenance before installing any new package; never invent package names.
- **Git & GitHub Safety:** Never read, print, or commit `.env*` or secrets. Never force-push or bypass hooks (`--no-verify`). Never `git push` remotely unless explicitly asked. Put sensitive security audits, threat details, and heap dumps strictly inside gitignored `.local/`.
- **Compliance by Offloading:** Never hand-roll card handling (use hosted Stripe/Paddle Checkout `SAQ A`), custom password crypto (use Better Auth or managed auth), or unconsented tracking cookies.

## 5. Living Documentation & Memory Pointers (Read On Demand)
- `docs/SPEC.md` & `docs/PLAN.md` — Active product spec, NFRs, Non-Goals, and implementation plan
- `docs/ARCHITECTURE.md` & `docs/adr/` — C4 diagrams, ERDs, and immutable MADR 4.0 decisions
- `docs/DECISION_LOG.md` — Tactical choices + **explicitly rejected alternatives** (read before proposing changes)
- `docs/JOURNEY_LOG.md` & `.agents/handoff.md` — Current phase, discovered hidden invariants, and resume state
- `docs/design.md` — UI anti-slop bans, 5 Dark Mode rules, and 9 Laws of UX

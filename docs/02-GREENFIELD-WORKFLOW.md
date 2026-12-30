# 02 — Track A: Greenfield Workflow (Absolute Beginning → Absolute End)

Your complete end-to-end blueprint for building software from an empty folder to a secure, tested, monitored production system—using **spec-driven AI from line 1** while maintaining **100% human architectural ownership and deep CS understanding**.

```mermaid
flowchart TD
    S0["Step 0: Bootstrap Repo\ninit-project.ps1 + git init"] --> S1["Step 1: Brainstorm, Scope & Spec\n(Neon High) plan-and-grill + 6-Q PRD + Data-First + C4/ERD"]
    S1 --> S1B["Step 1B (Tier 2-3): Goldfish Spec Attack\n(Fresh Chat · Neon High) Stress-test SPEC.md blind spots"]
    S1B --> S2["Step 2: Walking Skeleton & Harness\n(Fresh Chat · Neon High) 1 thin E2E slice + Linters + Hooks + CI"]
    S2 --> S3["Step 3: Iterative Vertical Slices\n(Fresh Chat per Slice · Neon High / Orchestrator)\nMicro-Gate -> Red TDD -> Bounded Green -> UI Anti-Slop -> CS Walkthrough"]
    S3 -->|"More slices?"| S3
    S3 -->|"Feature complete"| S4["Step 4: Clean-Slate Adversarial Review\n(Fresh Chat · Carbon / Neon Extra) adversarial-review"]
    S4 --> S5["Step 5: Pre-Launch 4-Pillar Audit\n(Fresh Chat · Neon High) pre-launch-audit -> .local/security-audits/"]
    S5 --> S6["Step 6: Zero-Downtime Deploy & Ops\nCI/CD -> Cloudflare/Neon -> OTel + Sentry + Uptime + Runbook"]
```

---

## Step 0 — Bootstrap the Repository (2 Minutes)

1. Create a folder for your new project and initialize Git:
   ```powershell
   mkdir C:\projects\my-app
   cd C:\projects\my-app
   git init
   ```
2. Stamp the Starter Kit into the folder:
   ```powershell
   C:\Users\Bandar_Abdulrab\.gemini\antigravity\scratch\ai-swe-playbook\init-project.ps1 -Target "C:\projects\my-app" -Mode greenfield
   ```
3. Open `C:\projects\my-app` as your active workspace in **Antigravity App** (and optionally in VS Code).
4. Set your initial model to **`Gemini 4 Neon (High)`**.

---

## Step 1 — Brainstorm, Research, Scope & Specify (Session 1 · `Neon High`)

**Your Kickoff Message:** `"Start Greenfield: <describe your idea>"` (triggers the `plan-and-grill` skill).

### What Happens Automatically
1. **The AI refuses to write code first** and runs **Explain-First Discovery Rounds** (`plan-and-grill`)—teaching you every concept, acronym, analogy, and side-by-side option trade-off *before* asking you to choose (defeating both blind interrogation and LLM Framing Bias):
   - Expected **scale / concurrent users** & **budget** (default: \$0 serverless free tier)
   - Target **users & 1 core pain**
   - **V1 NOW** (3–5 core actions max) vs. **V2 LATER** vs. **Explicit Non-Goals** (stops AI gold-plating!)
   - **Existing integrations** (payments, email, OAuth, external APIs)
   - **Scale Tier** (Tier 1 Micro / Tier 2 Indie MVP / Tier 3 Production)
2. **Data-First Design (`Entities → Relationships → Permissions/RLS`):** Locked *before* any UI screens are designed.
3. **Architecture & NFR Selection:** Defaults to a **Modular Monolith** (with Hexagonal Ports & Adapters for rich business logic) + **Compliance-by-Offloading** (hosted Stripe/Paddle checkout, Better Auth, cookie-free Umami analytics, Cloudflare edge).
4. **Automatic CS Architecture Walkthrough:** Generates `docs/SPEC.md`, `docs/ARCHITECTURE.md` (with Mermaid C4 Context, C4 Container, and ERD diagrams), `docs/adr/0001-*.md`, `docs/PLAN.md`, and `feature-tracking.json`—and explains the whole big picture and trade-offs to you.

### Step 1B — Optional "Elephant-Goldfish" Spec Stress Test (Tier 2–3 · Fresh Chat)
Inspired by Google's open-source **Elephant-Goldfish Model**:
- **Why:** Session 1 ("the Elephant") shares your blind spots because it remembers what you *meant*.
- **How:** Open a **New Conversation** (`Gemini 4 Neon High`) with zero chat history and ask it to read *only* `docs/SPEC.md` and `docs/PLAN.md`: *"Explain back what you think we're building, then attack every ambiguity, race condition, failure mode, and missing edge case."*
- Patch any holes in `docs/SPEC.md`, then commit: `git commit -m "docs: initial spec, architecture, and plan"`.

---

## Step 2 — Build the Walking Skeleton & Deterministic Harness (Session 2 · `Neon High`)

> **"Get Slower First" (Amazon 10x Teams Rule):** Investing Session 2 in deterministic guardrails makes Sessions 3..N dramatically faster and safer.

1. Open a **New Conversation** (`Gemini 4 Neon High`) using the Handoff Box prompt.
2. Have the AI implement **Iteration 0 (Walking Skeleton)**:
   - Scaffold the chosen stack with **strict typing** (`strict: true` in TS, `Pyright`/`ty` in Python, etc.).
   - Wire **1 thinnest vertical slice** end-to-end (e.g., `/healthz` + 1 DB migration + 1 tiny UI page + 1 passing unit test + 1 integration test).
   - Install **Rust-speed deterministic linters** (`Biome v2` or `Oxlint` for JS/TS; `Ruff` for Python; `golangci-lint` for Go; `Clippy` for Rust) + **Gitleaks** secret scanning.
   - Update `AGENTS.md` (<120 lines) with the exact verified build/lint/type/test commands and update `scripts/agent/verify.ps1` + `.github/workflows/ci.yml`.
   - Create `docs/design.md` if the app has a UI (explicitly banning AI visual slop!).
3. Run `scripts/agent/verify.ps1` → verify green → commit: `git commit -m "chore: walking skeleton and verification harness"`.

---

## Step 3 — Iterative Vertical Slices (Sessions 3..N · `Neon High` or `Orchestrator`)

Never build horizontally ("all DB tables Week 1, all APIs Week 2, all UI Week 3"). Deliver **one thin, testable user-value vertical slice per fresh conversation** (highest-risk slices like Auth & Core Domain first!).

### Inside Every Vertical Slice (The Inner Engineering Loop)

```mermaid
flowchart LR
    R["1. Read-Only Research\nMap existing helpers & call sites\n(Prevents +81% AI duplication)"] --> G["2. Design Micro-Gate\nStructs -> Interfaces -> TODOs\n(Human 1-min approval)"]
    G --> Red["3. RED TDD\nWrite failing tests FIRST\nVerify expected assertion failure"]
    Red --> Green["4. Bounded GREEN Loop\nLock tests/ via hook\nMax 3-5 repair retries + verify.ps1"]
    Green --> Ref["5. Refactor & Visual Proof\nDRY cleanup + UI Anti-Slop\n+ Browser screenshot/DOM check"]
    Ref --> CS["6. Auto CS Walkthrough\nData flow, Trade-offs, Big-O\n-> Git Commit + Handoff Box"]
```

#### A. Design Micro-Gate (Complex Slices — ThePrimeagen's Phase 1–4 Pattern)
For tricky domain logic, state machines, or schema changes:
1. Ask the AI to propose **Data Structures / Types → Interfaces / Signatures → Exact Files / TODOs** first.
2. For high-risk refactors, optionally run a **Trial Impl → Verify → Revert Deviation Audit** (exposing hidden coupling before finalizing code).
3. Approve in 1 minute before letting it write full implementation code.

#### B. Strict Red-Green-Refactor TDD (`tdd-red-green` Skill)
- **Why TDD Is Mandatory With AI:** Writing implementation first causes agents to write "cheating" mirror tests that pass their own bugs.
- **How We Stop Reward Hacking:**
  1. **Red:** Agent writes failing unit + integration tests covering **critical behaviors and edge cases** (not line-by-line vanity tests) and runs them to prove they fail for the *exact expected assertion reason*.
  2. **Lock `tests/`:** Create `.local/.tdd_green_lock` (our `guard-command.py` PreToolUse hook blocks any edit to `tests/` while locked, and rejects `.skip` / weakened assertions!).
  3. **Green:** Agent writes the minimal code in `src/` to pass `verify.ps1` inside a bounded loop (max **3–5 repair retries**).
  4. **Refactor:** Unlock, remove duplication, check **Property-Based Tests** (`fast-check` / `Hypothesis`) on parsers/money/state machines and **diff-scoped Mutation Testing** (`Stryker` / `mutmut`) on Tier-3 critical logic.

#### C. Agentic Loops & Circuit Breakers (How & When to Loop)
| Loop Mode | Mechanism | When to Use |
| :--- | :--- | :--- |
| **Bounded In-Session Stop-Hook Loop** | `.agents/hooks.json` `Stop` hook checks `verify.ps1`; if failing and `continuationActive == false`, injects failure output for auto-repair. | **Default** for tight 1-task compile/lint/test micro-loops (2–5 cycles max). |
| **Pure Outer Fresh-Context Loop (Ralph Pattern)** | External script/session resets to **0 context** after every single atomic task reading `feature-tracking.json` + `git log`. | Large well-specced backlogs of independent tasks (eliminates context rot completely). |
| **Hybrid Blueprint (`run_workflow`)** | Python script interleaving **0-token deterministic steps** with parallel bounded `agent()` calls + `with_budget(...)`. | Multi-file audits, parallel research, or structured multi-stage pipelines. |

**5 Mandatory Circuit Breakers:** (1) Hard iteration/retry cap (`3–5` inner, `10–20` outer), (2) Token/quota budget check, (3) Stagnation detection (identical error twice → **2-Strike Halt**), (4) Sub-second local lint pre-filter before slow E2E, (5) OS Terminal Sandbox / Git worktrees for parallel branches.

#### D. UI / Frontend Anti-Slop Pipeline (For User-Facing Apps)
AI defaults to generic purple gradients, `Inter` everywhere, blank spinners, and happy-path-only screens. Enforce these rules via `docs/design.md`:
1. **Ban Clichés Explicitly (`design.md`):** No generic purple gradients, gradient text, neon glows, fake testimonials, tiny ALL CAPS, or `<div onClick>` accessibility traps.
2. **Wireframe Flow First, Then Explore Variations:** Nail screen layout first; generate **3–10 distinct visual variations** grounded in real-world design references before picking one.
3. **5 Dark Mode Rules (Never Just Invert):** Soft dark base (`#121417`, never `#000000`); elevation via lighter surfaces (`#1C1F24` → `#262A31` → `#30353D`); softened off-white text (`#E6E8EB`); desaturated brand accents; verified `≥ 4.5:1` WCAG AA contrast.
4. **9 Laws of UX + High-Craft Details:** One primary CTA per screen (Hick's), thumb-friendly bottom actions (Fitts's), `<0.4s` immediate feedback with **skeleton loaders** & **optimistic UI** (Doherty), chunked forms (Miller's), tabular numbers for prices/tables, `⌘K` command menus where helpful, undo toasts, and purposeful micro-animations.
5. **10 Normal-User Edge Cases (Test Every Screen):** Empty states, 3G slow internet, offline banner + retry queue, double-clicking Pay/Submit (disable + **idempotency key**), 200-char overflow names, wrong input types, expired sessions, browser Back button mid-form, custom 404, and `375px` mobile viewport + cranked-up OS font size.
6. **Visual Proof:** Run Antigravity's **browser subagent** (or Playwright / Chrome DevTools MCP) against `localhost` to capture screenshots, inspect console/network errors, and verify real interactions—never trust an AI that hasn't seen the rendered UI.

#### E. Deep Zoom-In Mentor Walkthrough (or Deferred Teaching) + Session Handoff
Before committing the slice, the AI delivers a **Zero-Witchcraft Zoom-In Walkthrough** (Big Picture → Mermaid data flow → under-the-hood mechanics of every technical detail → trade-offs/`Big-O`)—or, if you're in **Deferred-Learning Mode**, records every clever trick in `docs/JOURNEY_LOG.md` (`Teaching Notes`) for the final all-in-one study book—then updates `feature-tracking.json`, `docs/DECISION_LOG.md`, and `.agents/handoff.md`, commits cleanly to Git, and prints your **Handoff Box**.

---

## Step 4 — Clean-Slate Adversarial Review (Fresh Session · `Carbon` or `Neon Extra`)

**Never let the builder session certify its own work.**
1. Open a **New Conversation** (zero prior excuses in context) using **Gemini 4 Carbon** or **Gemini 4 Neon (`Extra`)**.
2. Invoke the **`adversarial-review`** skill on `git diff` + `docs/SPEC.md`.
3. Pipeline executes:
   - **Pass 1 (0 Tokens):** `scripts/agent/verify.ps1` (lint, typecheck, tests, Gitleaks).
   - **Pass 2 (Adversarial Diff Audit):** Checks for **Spec Drift** (vs. `SPEC.md`), **DRY / Clone Duplication**, **Over-Abstraction / Bloat**, **Silent Error Swallowing**, **Boundary Violations**, **Big-O Traps (`O(n²)` loops / N+1 queries)**, and **Hallucinated/Unverified Dependencies (Slopsquatting)**.
   - **Pass 3 (Risk-Based Human Gate):** Mandatory human line-by-line focus on **Authentication, Database Schema/RLS, Billing/Payments, and Public API Contracts** + **Author Comprehension Gate**.
4. *(Optional between big milestones)* Run the **Pre-Feature Simplification Audit** (`docs/06-PROMPT-AND-TEMPLATE-LIBRARY.md`) to prune accumulated complexity before adding more features.

---

## Step 5 — Pre-Launch 4-Pillar Hardening Audit (Fresh Session · `Neon High`)

Invoke the **`pre-launch-audit`** skill. All detailed findings and test notes are written strictly into **`.local/security-audits/` (gitignored — NEVER pushed to GitHub!)**:
1. **Security (18-Point Gate):** Deny-by-default auth, object-ownership (IDOR) checks, Postgres `ENABLE + FORCE RLS` with `SET LOCAL`, `.env` in `.gitignore` + `Gitleaks` clean history, strict CORS/CSP/HSTS headers, rate limits + **5-layer AI cost caps**, frozen lockfiles (`--ignore-scripts`), `Opengrep` + `Trivy`, debug mode off, and **logged-out self-pentest**.
2. **Legal & Compliance:** Privacy Policy + ToS (AI non-reliance disclaimer), cookie-free analytics (Umami) or equal-button prior consent + `Sec-GPC: 1`, GDPR account deletion (UUID logs + erasure), COPPA `<13` gate (if consumer app), hosted Stripe/Paddle Checkout (`SAQ A`), WCAG 2.2 AA (`axe-core` + keyboard-only walkthrough), OSS license check (`Trivy`).
3. **Performance & Edge Cases:** `EXPLAIN (ANALYZE, BUFFERS)` on hot queries, `k6` / `Locust` 5-minute load smoke test on seeded data, Core Web Vitals (`LCP ≤ 2.5s`, `INP ≤ 200ms`, `CLS ≤ 0.1`), 10 normal-user edge cases.
4. **Outage Resilience:** Graceful fallback/error UI, automated DB backups, `/healthz` endpoint, independent status communication for Tier-3 apps.

---

## Step 6 — Deployment Phase / Shift to Production & Operations

1. **Automated CI/CD (`.github/workflows/ci.yml`):** Every PR runs `Gitleaks` → `install --frozen-lockfile` → `lint` → `typecheck` → `unit + integration tests` → `build` → `Trivy SCA/license scan`. Zero manual SSH deploy rituals.
2. **Safe Rollout Strategy:**
   - **Rolling / Blue-Green / Canary** paired with **Feature Flags** (decouple *deploying code* from *releasing features* so rollback is an instant flag flip).
   - **Zero-Downtime Database Migrations — Always Use Expand-Contract (4 Phases):**
     1. *Expand:* Add new nullable column / `CREATE INDEX CONCURRENTLY` with short `lock_timeout`.
     2. *Dual-Write & Backfill:* App writes old + new; throttled batch backfill migrates historical rows.
     3. *Cutover:* Feature-flag reads to new column; verify zero errors; stop writing old column.
     4. *Contract:* Drop old column only in a later deploy once rollback window passes.
     *(Never run `RENAME COLUMN` or `DROP COLUMN` in one live deploy!)*
3. **Post-Launch Ops & Discoverability:**
   - Wire **OpenTelemetry** → **Grafana Cloud Free** + **Sentry Free** (or **GlitchTip**) + **Uptime Kuma** + **Umami / PostHog**.
   - Fill in `docs/RUNBOOK.md` (Detect → Mitigate first → Resolve → Escalate) for Tier-3 services.
   - Web launch checks: remove any staging `<meta name="robots" content="noindex">`, verify `robots.txt`, submit XML sitemap to Google Search Console & Bing Webmaster Tools, test PageSpeed Insights.
   - Mobile launch reminders: Google Play requires **14-day closed beta (12 testers) + ~7-day production form review** + `.aab` bundle; Apple App Store requires **Sign in with Apple** (if offering Google Sign-In), **in-app Delete Account**, and clear upfront subscription price/cancel.
4. **Compound Your Harness (Hashimoto's Rule):** Every production bug or incident triggers a blameless postmortem whose output is a **new regression test, custom lint rule, or hook** so that failure class can never recur.

---

## Step 7 — All-in-One Project Mastery Study Book (`deep-mastery-guide` Skill)

Before closing out the project (in a fresh conversation, especially if you shipped fast during Slices 1..N):
- Invoke **`deep-mastery-guide`** to generate one complete, self-contained **All-in-One Master Study Guide** (`docs/PROJECT-MASTERY-GUIDE.md`, or gitignored `.local/PROJECT-MASTERY-GUIDE.md` on public repos) covering everything from the 30,000-ft big picture down to the smallest under-the-hood code/config/browser tricks, with Mermaid diagrams, complete file maps, analogies, an A–Z plain-English glossary, and interview Q&A.

# 03 — Track B: Brownfield Workflow (Existing Codebase Mastery)

Most real-world software engineering—internships, jobs, open-source contributions, and maintaining your own v1 apps—happens in **existing (brownfield) codebases**. This track gives you a repeatable, zero-regression system to **understand, improve, refactor, complete, continue, or change** any unfamiliar repository with AI.

```mermaid
flowchart TD
    B1["Stage 1: Build & Test Forensics\nVerify local build, env, & existing tests pass FIRST"] --> B2["Stage 2: Git & Architecture Archaeology\nHotspots (Churn x Complexity) + Temporal Coupling + git log -S"]
    B2 --> B3["Stage 3: AST Entry-Point & Blast-Radius Map\nripgrep + tree-sitter/LSP reverse callers + Explicit 'Do Not Touch' list"]
    B3 --> B4["Stage 4: Living Docs & Hidden Invariants\nGenerate C4/Sequence maps + Hidden Invariants Register + lean AGENTS.md"]
    B4 --> B5["Stage 5: Safety Net BEFORE Editing\nCommit 1 = Characterization / Golden-Master Tests (Green on untouched code)"]
    B5 --> B6["Stage 6: Safe Incremental Change\nStrangler Fig | Branch by Abstraction | Mikado Method | Expand-Contract"]
    B6 --> B7["Stage 7: Parity & Rollout\nAdversarial Diff Review + Scientist / Shadow Traffic + Feature Flags"]
```

---

## 1. The 4 Brownfield AI Failure Modes (Why Naive Prompting Breaks Legacy Code)

Before letting an AI edit a single line of an existing repository, know the four traps that break production brownfield systems:

1. **Intent Blindness (Chesterton's Fence Violation):** Strange-looking legacy conditionals often encode undocumented business quirks, partner bugs, or regulatory workarounds (*"Accounting's export crashes if `discount` is `null` on month-end"*). AI sees ugly code, assumes it's dead, and deletes it.
2. **The Aesthetic Trap:** LLMs love making code *look* clean. An agent can refactor a messy 300-line legacy function into pristine modern syntax while silently altering rounding precision, execution order, nullability, or a subtle side effect depended on by downstream callers.
3. **Poisoned Context:** When an AI reads surrounding legacy files, old anti-patterns act as few-shot examples—causing the agent to faithfully replicate deprecated patterns, insecure SQL, or duplicate helpers.
4. **The Comprehension Gap:** Merging AI-authored brownfield PRs without deep discovery lets you ship changes faster while your actual mental model of the codebase collapses—until a 2 AM production outage hits.

---

## 2. Step-by-Step Brownfield Onboarding & Archaeology (`brownfield-archaeology` Skill)

**Your Kickoff Message:** `"Start Brownfield: <repo goal — understand / fix / refactor / add feature X>"` (model: **`Gemini 4 Neon (High)`**).

### Stage 1 — Build & Test Forensics (Read-Only First)
- Inspect manifests (`package.json`, `pyproject.toml`, `go.mod`, `Cargo.toml`, `pubspec.yaml`, `Dockerfile`, `.github/workflows/`), entrypoints, and `.env.example`.
- **Hard Rule:** Prove you can **install, build, and run the existing test suite locally** before touching source code. Record the exact verified commands immediately in `AGENTS.md` (or `.local/notes.md` if you don't want to commit `AGENTS.md` to an upstream OSS repo).

### Stage 2 — Git & Architecture Archaeology (Mining Institutional Memory)
Mine Git history to understand *why* the code looks the way it does:
- **Hotspot Analysis (`Churn × Complexity`):** Find files edited most frequently over the last 6–12 months:
  ```bash
  git log --since="12 months ago" --format=format: --name-only | sort | uniq -c | sort -rn | head -20
  ```
- **Temporal Coupling:** Identify files that *always* change together in the same commits—exposing invisible logical dependencies (e.g., a backend enum + a hardcoded frontend string) that static imports miss.
- **Chesterton's Fence Check:** Before questioning any weird conditional or workaround, inspect its origin via `git log -p -S "<symbol>"` or `git blame`.

### Stage 3 — Entry-Point Tracing & AST Blast-Radius Mapping
- Catalog every inbound boundary: HTTP/GraphQL/gRPC routes, CLI commands, cron jobs, queue consumers, webhooks, and DB triggers.
- Trace **1 concrete end-to-end payload** through the target flow: `Request → Middleware/Auth → Service → DB/Cache/External API → Side Effects → Response`.
- Compute the **Blast Radius** using exact deterministic tools (`ripgrep`, `tree-sitter`/`ast-grep`, LSP references—never fuzzy vector search!):
  - Every direct & transitive caller of the target symbol/table/API.
  - Explicit **Allowed Files to Modify** list AND explicit **"Do Not Touch" section** (prevents drive-by reformatting and collateral damage).

### Stage 4 — Reverse Documentation, Hidden Invariants & Zero-Witchcraft Walkthrough
Have the AI synthesize verified archaeology (tagged with the exact Git commit SHA!) into:
- Concise **C4 Container** + **Sequence Diagram** of the target area.
- A **Hidden Invariants Register** in `docs/JOURNEY_LOG.md` (e.g., *"All money is integer cents; VAT rounds per line item; do NOT copy `legacy_v1/`, follow `services/v2/`"*).
- **Zero-Witchcraft Top-to-Bottom Walkthrough:** Before proposing edits or asking you to choose a refactoring strategy, the AI explains how the existing codebase actually works from 30,000 ft down to the smallest quirky detail (plain English, analogies, file map, and **Explain-First** pros/cons of Strangler Fig vs. Branch by Abstraction vs. Mikado). At the end of any major brownfield overhaul, run **`deep-mastery-guide`** for a complete All-in-One study book of the modernized codebase.

---

## 3. Safety Net First: Characterization & Golden-Master Testing

> **Michael Feathers' Legacy Code Dilemma:** *"To change legacy code safely, we need tests. To write tests, we often have to change the code."*

Break the deadlock with a **strict two-commit rule**:

1. **Locate Seams:** Find boundaries where you can run the legacy code in isolation without editing its core logic (HTTP test client, Testcontainers DB, dependency injection seam, or a tiny mechanical extract-and-override wrapper).
2. **Commit 1 — Characterization Tests (Pin Current Reality):**
   - Feed representative inputs (normal, boundary, null/empty, malformed, historical weird cases) into the untouched legacy unit/endpoint and assert its **exact current behavior** (warts and all!).
   - You are not asserting "this is ideal"—you are asserting **"alert me immediately if my refactor changes a single observable output or side effect."**
   - Verify Commit 1 passes 100% on the **unmodified** codebase.
3. **Golden-Master / Approval Tests (For Huge/Complex Outputs):**
   - For messy legacy reports, massive JSON responses, HTML/PDF generators, or pricing engines, run hundreds of anonymized fixtures, freeze the output snapshot as the **Golden Master**, and diff every refactor step against it.
   - Confirm test strength via **diff-scoped mutation testing** (`Stryker` / `mutmut`) so weak assertions don't give false confidence.

---

## 4. Technical Debt Triage: The Hotspot Matrix

Never refactor everything that looks ugly. Combine **Git Churn** with **Code Complexity** to spend effort only where ROI is real:

| | **Low Churn (Rarely Touched)** | **High Churn (Edited Constantly)** |
| :--- | :--- | :--- |
| **High Complexity** | **Dormant Debt — LEAVE ALONE.** Ugly, but stable. Refactoring yields ~0 ROI and high regression risk. | **CRITICAL HOTSPOT — PRIORITIZE.** Drives bugs, slow PRs, and AI confusion. Refactor *when in the path of upcoming work*. |
| **Low Complexity** | **Healthy Stable Code.** Do nothing. | **Active Clean Code.** Protect with strict linters & tests. |

> **Kent Beck's Golden Rule:** *"Make the change easy, then make the easy change."* **Never mix a structural refactor PR with a behavioral feature/bugfix PR.** Ship pure refactor (Commit 1, tests unchanged) → then tiny behavioral change (Commit 2).

---

## 5. Choosing the Right Incremental Modernization Pattern

**Big-bang rewrites almost always fail.** Use the right surgical pattern instead:

| Scenario | Best Pattern | How It Works |
| :--- | :--- | :--- |
| **Replacing a legacy app/service or switching stacks** | **Strangler Fig + Anti-Corruption Layer (ACL)** | Place a router/gateway in front of legacy → build 1 clean vertical slice in the new system → translate messy legacy shapes via an **ACL** so legacy debt doesn't leak in → shift traffic slice by slice → retire legacy when traffic hits 0%. |
| **Swapping an internal ORM, auth library, or core engine** | **Branch by Abstraction** | Wrap the legacy component behind a clean interface (Port) → migrate callers to the interface incrementally on `main` → build new implementation behind the same interface → rollout behind a feature flag → delete legacy. |
| **Deep tangled refactor that keeps breaking compilation across 10+ files** | **The Mikado Method** | State goal → make a quick naive attempt → write down every compiler/test breakage as prerequisite child nodes in a **Mikado Graph** → **`git checkout -- .` (revert immediately to green!)** → fix leaf nodes bottom-up with tiny green commits until the final goal becomes trivial. |
| **Changing a live production DB schema** | **Expand-Contract (Parallel Change)** | Add new column/table → dual-write + throttled backfill → feature-flag reads to new → stop old writes → drop legacy column in a later deploy. |
| **High-risk refactor of pricing / billing / auth logic** | **GitHub Scientist / Shadow Traffic** | Run **Control (legacy)** and return its result to users while running **Candidate (new)** in parallel (zero duplicate side effects!) → log functional & latency diffs across real traffic → cut over only at **100% explained parity**. |

---

## 6. The 8-Step Brownfield AI Guardrail Protocol

Every time you use AI to modify an existing codebase, follow these 8 controls (baked directly into `brownfield-archaeology` and `AGENTS.md`):

1. **Curate Scoped Context & Name Reference Patterns:** Tell the AI explicitly *"Follow the pattern in `src/v2/orders/`; do NOT imitate `src/legacy/`."*
2. **Read-Only Archaeology First:** Produce the Change-Level Discovery Brief (entry points, AST blast radius, Git history, hidden invariants) before editing a single line.
3. **Write a Change-Level Spec:** Don't spec the whole 10-year-old repo—write a tight 1-page spec for *this exact change* (inputs, outputs, preserved invariants, explicit Non-Goals, rollback plan).
4. **Lock Behavior With Characterization Tests First:** Commit 1 = tests passing on untouched code; Commit 2 = change.
5. **Enforce Deterministic Sensors:** Run existing test suite + types + linters + OpenAPI/contract diffs + `scripts/agent/verify.ps1`.
6. **Cap Diff Scope & Forbid Drive-By Cleanups:** Include an explicit **"Do Not Touch"** list so the agent doesn't reformat unrelated files, rename public JSON fields, or "clean up" load-bearing conditionals.
7. **Clean-Slate Invariant Diff Audit:** In a fresh session (`adversarial-review`), inspect the diff specifically for silent default changes, swallowed errors, nullability shifts, timezone/currency precision drift, and removed side effects.
8. **Progressive Rollout:** Ship high-blast-radius brownfield changes behind feature flags or shadow-traffic parity checks.

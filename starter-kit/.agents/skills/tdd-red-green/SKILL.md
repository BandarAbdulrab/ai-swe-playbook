---
name: tdd-red-green
description: >-
  Use this skill when implementing any vertical feature slice or bug fix. Enforces read-only
  research, explain-first gated design (Types -> Interfaces -> TODOs), strict Red-First TDD with
  locked tests during Green implementation, UI anti-slop & browser proof, and a deep Zero-Witchcraft
  Zoom-In Walkthrough (big picture down to smallest detail) before committing.
---

# TDD Red-Green-Refactor — Disciplined Slice Implementation & Mentor Skill

Execute one atomic vertical slice at a time inside deterministic guardrails—while making sure the user **deeply understands** every mechanism built (zero witchcraft language!).

## Steps

1. **Read-Only Research (Prevent Duplication):**
   - Search existing helpers, types, services, and conventions first (`ripgrep`/`glob`) so you reuse existing utilities.
   - Read `docs/DECISION_LOG.md` and `docs/JOURNEY_LOG.md` to honor prior decisions and hidden invariants.

2. **Explain-First Design Micro-Gate (Complex Slices):**
   For non-trivial logic, schema changes, or new modules, present these 3 items in **plain English** (defining any technical trick/pattern first with an analogy!) and get sign-off before editing:
   - **Data Structures / Types:** What shapes of data exist and *why* (e.g., why discriminated unions prevent impossible states).
   - **Interfaces / Signatures:** Exact public boundaries and *why* each function belongs there.
   - **File & TODO Map:** Exact files to create/edit and what each file's job is.

3. **RED Phase — Write Failing Tests First:**
   - Write unit tests (and real-DB/integration tests where appropriate) covering **critical behaviors and edge cases** (nulls, unauthorized access, duplicates/idempotency, error paths)—avoid vanity mirror tests.
   - Run the test command and **verify the new tests FAIL for the exact expected assertion reason** (not a syntax error).

4. **GREEN Phase — Lock Tests & Implement Minimal Code:**
   - Create `.local/.tdd_green_lock` (empty file) so `.agents/hooks.json` (`guard-command.py`) deterministically blocks edits to `tests/`.
   - Implement the **minimal, direct, boring, maintainable code** in `src/` to pass all tests.
   - Run `powershell -File scripts/agent/verify.ps1` (or `./scripts/agent/verify.sh`). Bound repair retries to **max 3–5 attempts**; if stuck on the same error twice (**2-Strike Rule**), stop and switch to Hypothesis-First debugging.
   - Remove `.local/.tdd_green_lock` once Green.

5. **REFACTOR Phase & UI / Visual Proof:**
   - Clean duplication while keeping `verify.ps1` 100% green.
   - For parsers/money/state machines (Tier 2–3), add **Property-Based Tests** (`fast-check` / `Hypothesis`).
   - **If UI changed:** Check `docs/design.md` (no AI visual slop, Dark Mode rules, 9 Laws of UX, 10 normal-user edge cases) and verify live `localhost` UI via browser screenshots + zero console/network errors.

6. **Deep Zoom-In Mentor Walkthrough (Mandatory Before Commit!):**
   Never assume the user is a senior engineer or another AI. Never rush into cryptic jargon!
   - **If the user is in Standard Learning Mode (default):** Deliver a structured top-to-bottom explanation before committing:
     1. **Big Picture & Analogy:** Where this slice fits in the whole program + plain-English mental model.
     2. **Visual Map & Data Flow:** Exact files touched + Mermaid sequence/flow diagram tracing a real input → output step-by-step.
     3. **Under the Hood ("No Witchcraft"):** Explain EVERY clever/technical detail, config option, browser quirk, or library mechanism used—with concrete examples and zero undefined acronyms.
     4. **Trade-Offs, Big-O & Edge Cases:** Why this beat alternatives, time/space `Big-O` with real numbers, and what failure/security bugs this prevents.
     5. **Quick Check:** Offer *"Want to zoom deeper into any file/line, or ready to commit & move to the next slice?"*
   - **If the user explicitly chose Deferred-Learning Mode** (*"build fast now, teach me all at once at the end"*): Give a crisp plain-English summary of what works now AND log every clever mechanism/invariant into `docs/JOURNEY_LOG.md` under **`Teaching Notes`** so `deep-mastery-guide` covers every single one in depth at the end!

7. **Commit & Handoff:**
   - After user confirmation, make a clean atomic Git commit (never push remotely unless asked), update `feature-tracking.json`, `docs/DECISION_LOG.md`, and run `session-handoff`.

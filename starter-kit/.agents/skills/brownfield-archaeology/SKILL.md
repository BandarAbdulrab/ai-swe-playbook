---
name: brownfield-archaeology
description: >-
  Use this skill when onboarding onto an existing codebase ("Start Brownfield:") to understand,
  fix, refactor, extend, or continue it safely. Enforces read-only archaeology, Git hotspot/history
  analysis, AST blast-radius mapping, Explain-First strategy choices, Zero-Witchcraft visual
  walkthroughs, and characterization tests BEFORE modifying production code.
---

# Brownfield Archaeology — Existing Codebase Mastery Skill

Never edit an unfamiliar or legacy codebase blindly—and never dump raw senior jargon on the user without teaching what the existing codebase is actually doing from top to bottom.

## Steps

1. **Stage 1 — Build & Test Forensics (Read-Only):**
   - Inspect root manifests (`package.json`, `pyproject.toml`, `go.mod`, `Cargo.toml`, `pubspec.yaml`, `Dockerfile`, `.github/workflows/`) and `.env.example`.
   - Run the existing build, linter, and test suite locally first. Record exact verified commands in `AGENTS.md` (or `.local/notes.md` for upstream OSS repos).

2. **Stage 2 — Git & Architecture Archaeology (Chesterton's Fence):**
   - Run churn analysis (`git log --since="12 months ago" --format=format: --name-only`) to locate high-churn **Hotspots** and files with **Temporal Coupling**.
   - Before criticizing or touching any unusual conditional/workaround, run `git log -p -S "<symbol>"` to reconstruct *why* it exists.

3. **Stage 3 — Entry-Point Tracing & Exact Blast-Radius Map:**
   - Use deterministic search (`ripgrep`, `glob`, LSP/AST references—never fuzzy guesses) to trace inbound entry points and compute forward + reverse callers of the target area.
   - Produce a concise **Change-Level Discovery Brief** specifying:
     - **Allowed Files to Modify**
     - **Explicit "Do Not Touch" List** (no drive-by reformatting or unrelated refactors!)
     - **Reference Pattern to Imitate** vs. **Deprecated Legacy Patterns to Avoid**

4. **Stage 4 — Living Docs, Hidden Invariants & Zero-Witchcraft Walkthrough:**
   - Update `docs/JOURNEY_LOG.md` with a **Hidden Invariants Register** (tagged with current Git commit SHA).
   - Automatically present a **Top-to-Bottom Visual Walkthrough** (plain-English analogy of the existing system, Mermaid C4 + Sequence diagram of the target flow, annotated file map, coupling/debt hotspots, and every non-obvious legacy "magic" mechanism demystified with examples) before proposing edits.

5. **Stage 5 — Safety Net First (Commit 1 Before Any Production Edit!):**
   - Explain **Characterization Tests** / **Golden-Master Tests** in plain English first if new to the user (*"like taking a photograph of every output the old machine produces right now so we instantly spot if our surgery accidentally changes anything"*).
   - Write and run tests pinning *current production behavior* and verify Commit 1 passes 100% on the **unmodified** codebase.

6. **Stage 6 — Explain-First Change Pattern Selection & Hand Off:**
   Before asking the user to approve the modernization strategy, **explain the relevant options in plain English with pros/cons and recommend the best fit**:
   - **Swap entire legacy stack/service:** Strangler Fig + Anti-Corruption Layer.
   - **Swap internal component/library:** Branch by Abstraction + Feature Flag.
   - **Deep tangled refactor:** Mikado Method (naive try → map breakages → `git checkout -- .` → solve leaves bottom-up).
   - **Live DB schema change:** Expand-Contract (never `RENAME`/`DROP` in one deploy).
   - **Never mix structural refactors with behavioral changes** in the same commit.
   - Transition to `tdd-red-green` (or `session-handoff` for a clean implementation chat).

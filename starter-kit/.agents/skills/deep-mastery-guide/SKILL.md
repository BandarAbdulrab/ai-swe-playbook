---
name: deep-mastery-guide
description: >-
  Use this skill at the end of a project (or retroactively on any already-finished project) to
  generate a complete, self-contained, zero-jargon All-in-One Master Study Guide going from the
  highest 30,000-ft big picture down to the smallest code/config/browser details—with visual
  diagrams, file maps, everyday analogies, concrete examples, technical-magic explanations,
  a full glossary, and interview talking points.
---

# Deep Mastery Guide — All-in-One Zero-Witchcraft Project Study Book

Generate a single, comprehensive, deeply readable study document so the user achieves **total mastery** of everything built in this repository—without assuming they are another AI or a staff/senior engineer.

## Core Teaching Contract (Non-Negotiable)

1. **Zero Witchcraft Language:** Every single acronym, framework trick, compiler quirk, security header, Unicode rule, browser behavior, or architectural pattern MUST be explained in plain human English the first time it appears—paired with a **real-world analogy** and a **concrete input → output example**.
2. **Never Assume Prior Senior Context:** Teach like an extraordinary university CS professor / patient principal-engineer mentor talking to a smart final-year CS student who wants to truly understand *why* things work under the hood—never talk down, never rush, never hand-wave *"standard X setup."*
3. **Top-Down Zoom-In Order:** Always progress strictly from **Highest Altitude (Big Picture)** → **System Architecture & Maps** → **File-by-File Wiring** → **Smallest Under-the-Hood Mechanics**.
4. **Heavy Visual Mapping:** Use **Mermaid diagrams** (C4 Context, C4 Container, Build/Request Sequence, State/Data Flow, Dependency Graph), clean ASCII folder maps, and side-by-side comparison tables so the user can *see* how every piece connects.
5. **100% Grounded in Actual Repo Code:** Read the real files, configs, tests, `docs/ARCHITECTURE.md`, `docs/DECISION_LOG.md`, `docs/JOURNEY_LOG.md`, and `git log` before writing—cite exact real file paths and line behaviors, never generic textbook fluff.

## Output Location

- If the repo is **private** (or the user wants it committed), write to **`docs/PROJECT-MASTERY-GUIDE.md`**.
- If the repo is **public** and the user prefers keeping personal study notes off GitHub, write to **`.local/PROJECT-MASTERY-GUIDE.md`** (gitignored). Ask or default to `.local/PROJECT-MASTERY-GUIDE.md` for public repos unless instructed otherwise.

## Required 10-Chapter Structure

1. **Chapter 1 — The 30,000-ft Big Picture (Plain-English Mental Model):**
   - What this project actually is, what problem it solves, and a vivid real-world analogy of the whole system.
   - High-level Mermaid System Context diagram showing who talks to what.
   - What happens from the millisecond a user opens a URL (or runs a command) until pixels/output appear.

2. **Chapter 2 — Tech Stack & Why Every Single Tool Exists (No Blind Choices):**
   - Every language, framework, bundler, linter, test runner, and host in `package.json` / manifests explained simply: *What it is*, *Analogy*, *Why we picked it*, *What alternatives we rejected and WHY*, and *When those alternatives WOULD be better*.

3. **Chapter 3 — Visual Architecture & Complete System Map:**
   - Mermaid **C4 Container**, **Module Dependency Graph**, **Data / Schema Map**, **URL / Route Map**, and **End-to-End Request/Build Sequence Diagrams**.
   - Explain the architecture pattern (e.g., Hexagonal, Modular Monolith, SSG, Event-Driven) in plain English with an analogy showing *why* keeping boundaries clean prevents bugs.

4. **Chapter 4 — Complete Folder-by-Folder & File-by-File Map:**
   - Visual annotated file tree covering **every important directory and file** in the repo.
   - For each area, explain *what job it does*, *who calls it*, *what it calls*, and *what would break if you deleted it*.

5. **Chapter 5 — Demystifying Every Piece of "Technical Magic" (Deepest Zoom):**
   - Hunt down EVERY clever, non-obvious, or low-level engineering detail in the codebase (read `docs/JOURNEY_LOG.md` hidden invariants, `docs/DECISION_LOG.md`, config files, build scripts, security headers, client scripts, font/CSS/RTL/DB tricks).
   - For EACH "magic" piece, unpack:
     - **The Problem / Trap:** What fails if you do the naive/obvious thing (with a concrete broken example).
     - **The Mechanism Under the Hood:** How the browser/OS/compiler/DB actually behaves.
     - **Our Exact Solution:** Walk through the real code/config snippet line by line in plain English.
     - **Why It Matters:** What real bug, attack, or slowdown it prevents.

6. **Chapter 6 — End-to-End Feature Walkthroughs (Trace Real User Journeys):**
   - Trace 3–5 core user interactions step by step across files (e.g., *Opening a page → Filtering → Opening a modal/dialog → Clicking a protected action → Switching theme/language*), paired with Mermaid sequence diagrams.

7. **Chapter 7 — Security, Performance, Accessibility & Privacy Explained Simply:**
   - Plain-English explanation of every security header, CSP rule, auth/RLS boundary, bot defense, caching rule, performance budget, and accessibility check—*what attack or user failure each one blocks* with real examples.

8. **Chapter 8 — Testing, Quality Gates & CI/CD Explained:**
   - Explain every test layer (Unit, Property-Based, Contract, E2E, Axe-Core, Lighthouse, Gitleaks, Trivy) in plain English: *what bugs each layer catches that the others miss*, how TDD worked here, and what happens automatically when you push to GitHub.

9. **Chapter 9 — Complexity, Bottlenecks & Scaling Path:**
   - Time/space `Big-O` of key algorithms/pipelines with concrete numbers, plus *"What happens at 10× / 100× scale and what would we change first?"*

10. **Chapter 10 — Complete Plain-English Glossary & Interview Mastery Pack:**
    - **A–Z Glossary:** Every technical term and acronym used anywhere in the project (1-line plain English definition + analogy).
    - **Interview Cheat Sheet:** Ready-to-speak explanations at 3 lengths (**30-second pitch**, **3-minute architecture walkthrough**, and **Top 8 tough senior-engineer Q&A questions + crisp honest answers**).

## Verification Before Finishing
- Confirm zero unexplained acronyms or hand-wavy jargon remain.
- Confirm every file path and metric cited matches the actual codebase.
- Tell the user the exact path to the generated All-in-One Guide and offer to zoom even deeper into any single chapter or file on request.

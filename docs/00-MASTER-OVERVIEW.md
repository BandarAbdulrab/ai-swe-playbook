# 00 — Master Overview: System Philosophy, Rigor Tiers, Model Routing & Setup

## 1. The Governing Equation of 2026 AI Software Engineering

Software engineering with AI has matured through three eras:
1. **Prompt Engineering (2023–2024):** Crafting better chat prompts for one-off snippets.
2. **Context Engineering (2025):** Managing *what* enters the context window to fight attention degradation ("context rot").
3. **Harness Engineering (2026–Present):** Building the **deterministic outer environment**—types, linters, lifecycle hooks, sandboxes, tests, proof artifacts, and bounded loops—that turns a probabilistic model into a reliable software engineer.

Empirical studies (Amazon's 50-team enterprise study, the 2025 DORA Report, OpenAI's 1M-LOC Codex experiment, Stripe's 1,300+ PR/week Minions, and GitClear's 623M-LOC maintainability study) all converge on one law:

$$\text{Production-Grade AI Engineering} = \text{Model Intelligence} + \text{Deterministic Harness} + \text{Human Architectural Ownership}$$

- **AI is a habit multiplier, not a brain replacement.** It accelerates strong engineering discipline and accelerates messy debt equally.
- **You rent or swap the model; you own the harness.** Put your rules in open standards (`AGENTS.md`, `SKILL.md`, CLI scripts, linters, tests) so your engineering quality survives any model change.
- **Spec-driven AI from line 1 does NOT mean blind vibe-coding.** You own the *problem definition, data model, architectural boundaries, non-goals, and final comprehension*; the AI handles implementation, boilerplate, and verification inside strict rails.

---

## 2. The 5-Layer Enforcement Hierarchy ("The Potato Pyramid")

Whenever an agent makes a mistake, **do not just yell at it in chat or bloat `AGENTS.md`**. Push the fix as high up this pyramid as possible—from expensive, repeated human review up to zero-token, permanent machine enforcement:

```mermaid
flowchart TD
    L1["Layer 1: Codebase & Type Design (Cheapest · Permanent)\nStrict types, discriminated unions, modular folders, zero 'broken windows'"] --> L2["Layer 2: Static Analysis & Hooks (0 LLM Tokens · Milliseconds)\nBiome/Oxlint/Ruff, Typecheck, Opengrep, Gitleaks, Arch fitness, Pre/PostToolUse"]
    L2 --> L3["Layer 3: Runtime Verification & Proofs (Objective Truth)\nRed-Green TDD, Integration, PBT, Mutation, Playwright/DevTools E2E, Formal TLA+"]
    L3 --> L4["Layer 4: Progressive-Disclosure Prose (Probabilistic · Prune Often)\nLean <120-line AGENTS.md + on-demand SKILL.md + Decision/Journey Logs"]
    L4 --> L5["Layer 5: Human Review (Most Expensive · Highest Leverage)\nPlan sign-off, Automatic CS Walkthrough, Risk-based gate on Auth/DB/Billing/API"]
```

### Three Empirical Rules Backing This Pyramid
1. **Codebase Is Memory:** Leaving one sloppy hack (`setTimeout(0)`, `any`, skipped auth) in your repo teaches every future AI session that the hack is an approved pattern. Fix or delete bad examples immediately.
2. **Bloat Hurts Intelligence (ETH Zurich, Feb 2026):** Auto-generated or bloated `AGENTS.md` files *lower* agent task success by **0.5%–3%** while inflating token costs by **>20%**. Keep root `AGENTS.md` under **120 lines** (strictly verified commands, repo map, and non-inferable invariants).
3. **The Bitter Lesson (Prune Regularly):** Every time you upgrade to a stronger model, audit your prose rules and delete hand-holding instructions the new model no longer needs.

---

## 3. The 3-Tier Scale Selector ("Only What's Needed")

Never apply enterprise ceremony to a 100-line script, and never ship a production SaaS app with toy-script rigor. Pick your tier at **Step 1** based on the **cost of being wrong**:

| Dimension | Tier 1: Micro / Prototype | Tier 2: Indie MVP / Capstone / Tool | Tier 3: Serious Production / Multi-User SaaS |
| :--- | :--- | :--- | :--- |
| **Typical Size** | `< 200` LOC (script, homework spike, throwaway demo) | `200 – 5,000` LOC (student capstone, indie app, internal tool) | `5,000+` LOC or handling real user data / money / uptime |
| **Planning & Spec** | 5-line inline prompt (inputs, outputs, edge cases) | `docs/SPEC.md` + `docs/PLAN.md` + `plan-and-grill` interview + C4 Container + ERD | Full `SPEC.md` + Design Doc + **Elephant-Goldfish** fresh-chat spec attack + MADR 4.0 ADRs + OpenAPI/AsyncAPI |
| **Architecture** | Single script/module | Clean **Modular Monolith** (Data-First + Hexagonal core for complex logic) | **Modular Monolith** enforced by fitness functions (`dependency-cruiser`/`import-linter`); split services *only* on empirical triggers |
| **Task Tracking** | None | `docs/PLAN.md` checkboxes or `feature-tracking.json` | `feature-tracking.json` or Git-native **`Beads (bd)`** DAG + GitHub Issues |
| **Testing & Proofs** | Quick smoke test | Red-Green TDD (unit + real-DB integration) + fast lint/types + browser check | Full TDD + Testcontainers + Contract tests + Property-Based Testing + diff-scoped Mutation + Playwright E2E + `k6` load smoke |
| **Review & Audit** | Quick self-read | Clean-slate `adversarial-review` + `pre-launch-audit` (Security + Legal basics) | Cross-model adversarial review + full 4-pillar `pre-launch-audit` + Expand-Contract DB migrations + OTel/Sentry/Runbooks |
| **Session Hygiene** | 1 session | Fresh session per vertical slice + `.agents/handoff.md` | Strict 1 atomic task = 1 fresh session + `DECISION_LOG.md` + `JOURNEY_LOG.md` + Git worktrees for parallel work |

---

## 4. IDE & Tooling Setup (Your Recommended Combo)

You only need **Antigravity App** (which handles the entire workflow by default), optionally paired with **your existing VS Code** whenever you want a traditional editor view:

1. **Antigravity App (Primary — AI Mission Control):**
   - Select your project under **Projects**, run all planning, specs, diagrams/artifacts, TDD implementation, browser verification, and reviews directly here.
   - Review proposed code diffs cleanly in the **Files Changed** pane and rich docs/diagrams in the **Artifacts** pane.
2. **VS Code + Official Google Antigravity Extension (Optional Visual Companion):**
   - Click the **Antigravity icon** in VS Code's left Activity Bar → **Sign In** with the *exact same Google Account*.
   - Rules, skills, MCP servers, and quotas sync automatically across both surfaces.
   - Optional: in VS Code Settings (`Ctrl+,`), search **Antigravity Style** and set to `agy` for matching shortcuts.
   - Use VS Code whenever *you* want to browse a large tree, set GUI breakpoints, or use Flutter/C++/Java/Python IDE debuggers—or just tell the AI *"open this project in VS Code"*.
3. **Optional Local AI Add-On (Whenever You Want Offline/Private AI):**
   - Tailored to your **ASUS Vivobook 14X OLED (i9-13900H, 16 GB RAM, RTX 3050 4 GB VRAM)** — see [05-TOOLS-STACK-LOCAL-AI-PORTABILITY.md](./05-TOOLS-STACK-LOCAL-AI-PORTABILITY.md).

---

## 5. Model Routing Strategy & Session Reset Mechanics

### How Automatic vs. Manual Routing Works
- **Handled automatically by Antigravity:**
  - Selecting **`Orchestrator`** automatically pairs a frontier planner (**Neon/Carbon**) with a fast executor (**Helium/Hydrogen**) inside one conversation.
  - Subagents (`browser`, `run_workflow` map workers) automatically run on fast tiers (`flash` / **Helium**) while your main conversation stays on **Neon (High)**.
- **Handled by you (~5 seconds, guided automatically by the AI):**
  - The AI cannot click "New Conversation" or change your chat's model dropdown for you.
  - Instead, your Starter Kit's `AGENTS.md` + `session-handoff` skill forces the AI to **automatically stop at every phase/task boundary, write `.agents/handoff.md`, and print a ready-to-paste Handoff Box** telling you: (1) whether to open a New Conversation, (2) which model to select, and (3) the exact 1-line prompt to paste.

### Concrete Model Selection Table

| Task / Phase | Model to Select | Why |
| :--- | :--- | :--- |
| **Default (90% of work):** Brainstorm, Specs, Architecture, TDD Coding, Debugging, Refactoring | **Gemini 4 Neon (High)** | Frontier reasoning & coding accuracy at half Carbon's quota weight. |
| **Hardest 5%:** Complex Tier-3 architecture, deep security audit, clean-slate adversarial review, or bug stuck after 2 tries | **Gemini 4 Neon (`Extra`)** or **Gemini 4 Carbon** | Maximum deliberative depth + fresh model perspective to catch blind spots. |
| **Quota-saving multi-step slices:** Well-specified vertical slices when conserving Pro quota | **Orchestrator** | Automated Neon planner + fast executor inside one session. |
| **Mechanical / high-volume tasks:** Browser UI clicking, doc formatting, log skimming, parallel `run_workflow` workers | **Gemini Helium** (`Medium` / `High`) | Faster and ~2× cheaper quota than Neon (and stronger than Hydrogen). |
| **Offline / Private / NDA Snippets:** Tab autocomplete or sensitive local code | **Local Ollama** (`Qwen2.5-Coder 3B` / `7B`) | \$0 marginal cost, 100% on-device privacy on your RTX 3050 4 GB laptop. |

### The 3 Hard Triggers to Start a New Conversation (Beating Context Rot)
Empirical benchmarks (Chroma Research *Context Rot* + Coding Sloth's 1,000-hour study) show reasoning drops sharply in the **"Dumb Zone" (~40–60% context fill / ~100K–200K tokens)** even on 1M-token windows, and automatic compaction mid-task causes loss of subtle constraints. Always open a **New Conversation** on these 3 triggers:
1. **Phase Boundary:** Moving from *Spec/Planning* → *Implementation*, or *Implementation* → *Adversarial Review* (**never** let the builder session review its own code).
2. **Atomic Task Boundary:** Immediately after verifying and committing 1 vertical slice.
3. **Context / 2-Strike Trigger:** Chat feels long (~50% full) **OR** the AI fails twice to fix the same bug → run `session-handoff` → start fresh with narrowed runtime evidence.

---

## 6. The Zero-Witchcraft Mentor & Explain-First Teaching Standard (Built In by Default)

Because you are using **spec-driven AI from line 1** and want deep, all-around mastery without drowning in unexplained senior jargon ("witchcraft language"), your `AGENTS.md` and skills enforce **three non-negotiable teaching rules**:

1. **Explain First, Then Ask (No Blind Interrogation):** Whenever the AI asks you to make a technical decision (tech stack, scale tier, architecture, security/CSP mode, database, hosting), it MUST **first** teach you what the decision means in plain English + everyday analogy, define every technical term/acronym immediately, compare 2–3 concrete options side-by-side (how each works, real example, pros/cons/costs), and explain its recommendation + WHY—**only then** ask you to choose.
2. **The Zoom-In Teaching Ladder (Highest Big Picture → Deepest Smallest Detail):** Never rush through a cryptic 60-second summary. Teach from top to bottom:
   - **30,000-ft Big Picture & Analogy** + Mermaid C4/System diagram
   - **Annotated File Map & End-to-End Sequence Flow** (tracing real inputs → outputs across files)
   - **Under the Hood ("No Witchcraft"):** Every clever trick, compiler/browser quirk, header, regex, CSS rule, or library magic explained line-by-line with concrete examples
   - **Trade-Offs, `Big-O`, Failure Modes & Scaling Limits**
3. **All-in-One Capstone & Deferred-Learning Mode (`deep-mastery-guide`):**
   - Prefer moving fast during coding and learning everything together at the end (or missed deep explanations on a finished project)? Say *"build fast now, teach me at the end."* The AI logs every technical mechanism into `docs/JOURNEY_LOG.md` (`Teaching Notes`), and at the end runs **`deep-mastery-guide`** to generate a single, complete, self-contained **All-in-One Master Study Guide** (`docs/PROJECT-MASTERY-GUIDE.md` or gitignored `.local/PROJECT-MASTERY-GUIDE.md` on public repos) covering everything from 30,000 ft down to the smallest line of code, complete with diagrams, plain-English glossary, and interview talking points.

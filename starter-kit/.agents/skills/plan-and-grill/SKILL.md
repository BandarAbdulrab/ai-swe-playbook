---
name: plan-and-grill
description: >-
  Use this skill when starting a new Greenfield project ("Start Greenfield:") or planning a major
  feature. Enforces Explain-First decision briefs (never expecting the user to know trade-offs
  upfront), zero-jargon teaching with analogies/examples, data-first design, NFRs, architecture
  diagrams, and atomic vertical-slice implementation plans before any code is written.
---

# Plan & Grill — Explain-First Discovery, Architecture & Spec Skill

Never jump straight into writing code—and **NEVER interrogate the user with raw technical questions assuming they already know every stack, pattern, or trade-off!**

## Mandatory "Explain First, Then Ask" Rule (Zero Witchcraft!)

Before asking the user to decide ANY technical, architectural, stack, scale, or security question:
1. **Explain What the Decision Actually Is:** 1–2 plain-English sentences + an everyday analogy. Zero unexplained jargon!
2. **Demystify Every Term Immediately:** If you mention *SSG, SSR, CSP, RLS, Hexagonal, WAL, BFF, Edge CDN, hydration, idempotency*, define it on the spot in plain English with a concrete example.
3. **Present 2–3 Concrete Options Side-by-Side:** For each option, give *How it works simply*, *Concrete example*, *Pros*, *Cons*, and *When it hurts / costs you*.
4. **Give Your Clear Recommendation + WHY** tailored specifically to *this* project.
5. **ONLY THEN Ask the User to Choose** (so they can make a genuinely informed decision without doing outside research first).
- Group questions into clean, digestible rounds (2–3 decisions per round, never a wall of 15 cryptic questions).

## Steps

1. **Refuse Premature Code & Run Explain-First Discovery Rounds:**
   Guide the user cleanly through these decisions—teaching context & trade-offs *before* every question:
   - **Scale Tier:** Explain Tier 1 Micro (`<200` LOC) vs. Tier 2 Indie MVP (`200–5k` LOC) vs. Tier 3 Production (`5k+` LOC / real money/PII) with concrete examples of what changes in each.
   - **Core Pain & V1 Scope:** Lock 1 primary pain, max 3–5 core V1 actions, V2 future extensions, and **Explicit Non-Goals** (explain how Non-Goals stop AI gold-plating).
   - **Tech Stack & Hosting:** Do the research/comparison FOR the user—present the top 2–3 realistic stacks with honest pros/cons/costs (leaning toward **\$0 Cloud Serverless** unless the use case fits a VPS/native app better) and recommend the best fit.
   - **Integrations & Compliance-by-Offloading:** Explain simply why offloading payments (hosted Stripe/Paddle Checkout), auth (Better Auth/managed), and cookie-free analytics (Umami) shrinks legal/security risk.

2. **Design Data-First (`Entities → Relationships → Permissions/RLS`):**
   Before designing UI screens, map every entity, primary key, Mermaid `erDiagram`, hot query indexes, and RBAC/RLS ownership rules—and explain *why* data-first prevents broken backends later.

3. **Right-Size Architecture & Quantify NFRs:**
   - Default to a **Modular Monolith** (with **Hexagonal Ports & Adapters** for rich logic) unless an empirical trigger justifies splitting—explain *what* that means visually with an analogy.
   - Translate each relevant NFR (Performance, Security, Accessibility, Privacy, Observability, Cost) into concrete, plain-English targets.

4. **Generate Planning Artifacts (Matched to Scale Tier):**
   - `docs/SPEC.md`, `docs/ARCHITECTURE.md` (Mermaid **C4 Context**, **C4 Container**, **ERD**, and **Rejected Alternatives**), `docs/adr/0001-*.md` (MADR 4.0), `docs/PLAN.md` + `feature-tracking.json`, and `docs/design.md` (if UI).

5. **Deep Big-Picture-to-Detail Architecture Walkthrough (Zero Jargon!):**
   Before asking for final plan sign-off, walk the user cleanly through:
   - **Big Picture:** Real-world analogy + how every box in the Mermaid C4 diagram talks to the others.
   - **Data & User Flow:** Step-by-step trace of 1 core user journey through the planned system.
   - **Trade-Offs & Rejected Paths:** Plain-English explanation of what we chose, what we rejected, and why.
   - **Learning Preference Check:** Ask whether they want **full detailed Zoom-In explanations after every slice** OR **fast shipping during build + the full All-in-One `deep-mastery-guide` at the end** (or both!).

6. **Prepare Handoff:**
   - For Tier 2–3, recommend a quick fresh-chat **Goldfish Spec Stress Test** (translating any technical findings back to the user in plain English!) before coding.
   - Run `session-handoff` once approved so coding begins in a clean conversation.

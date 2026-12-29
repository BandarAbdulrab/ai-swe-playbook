# 06 — High-Leverage Prompt & Workflow Library

Ready-to-copy prompts refined from 95+ developer resources and 2025–2026 empirical studies. Most of these are **already automated** inside your Starter Kit skills—keep this file handy whenever you want to invoke a pattern manually or switch to another AI tool.

---

## 1. Autopilot Kickoff Prompts (All You Need to Remember)

### Greenfield Kickoff (`Gemini 4 Neon High`)
```text
Start Greenfield: <describe your app/program idea in 2–5 sentences>.
Use the plan-and-grill skill. Do NOT write code yet—interview me first, lock the scale tier, data model, NFRs, architecture diagrams, and implementation plan.
```

### Brownfield Kickoff (`Gemini 4 Neon High`)
```text
Start Brownfield: <describe what you want to understand, fix, refactor, or add>.
Use the brownfield-archaeology skill. Do NOT edit source code yet—complete build forensics, Git hotspots, AST blast-radius mapping, and hidden invariants discovery first.
```

---

## 2. The 3-Section Anti-Slop Feature Prompt (For Precise One-Off Requests)
```markdown
## 1. The Task
<Hyper-specific description of exact behavior, inputs, outputs, and user flow.>

## 2. Background & Ground Truth
- Target files / reference pattern to follow: `<exact file paths>`
- External docs / specs: `<exact URLs or use Context7>`
- UI reference: <attach screenshots or wireframes if frontend>

## 3. Do NOT (Hard Negative Constraints)
- Do NOT modify files outside: `<explicit allowlist>`
- Do NOT reformat unrelated code or invent speculative abstractions
- Do NOT weaken or skip existing tests
```

---

## 3. The 6-Question Architecture & PRD Context Prompt (Defeats LLM Stack Bias)
```markdown
Before recommending a tech stack or architecture, anchor every choice to these exact constraints:
1. Expected scale & budget: <e.g., 1,000–5,000 users; $0/mo serverless free tier>
2. Team & skills: <e.g., solo final-year CS student; adaptive multi-stack>
3. Existing systems & integrations: <e.g., Stripe Checkout hosted redirect, Resend, Cloudflare>
4. Core V1 features (NOW — max 4 actions): <list>
5. Expected V2 extensions (LATER): <list>
6. Explicit Non-Goals (DO NOT BUILD): <list>

Propose the simplest architecture that satisfies these constraints (defaulting to Modular Monolith unless an empirical trigger justifies splitting), explain rejected alternatives, and draw C4 Context, C4 Container, and ERD diagrams in Mermaid.
```

---

## 4. "Goldfish" Spec Stress-Test Prompt (Run in a Brand-New Fresh Chat!)
```markdown
You have ZERO prior context about this project. Read ONLY `docs/SPEC.md` and `docs/PLAN.md`.
1. Explain back in your own words what you think we are building and how each piece connects. Flag anything ambiguous.
2. Attack the spec adversarially: identify missing edge cases, race conditions, idempotency bugs, security/RLS holes, NFR gaps, and failure modes (e.g., what happens if a webhook arrives twice, a dependency times out, or a user double-clicks?).
3. Output a concrete numbered patch list to harden `docs/SPEC.md` before any code is written. Do NOT write application code.
```

---

## 5. Precision Design Micro-Gate Prompt (ThePrimeagen Phase 1–4 Pattern)
```markdown
We are implementing Slice <X> (`<name>`). Do NOT write the full implementation yet.
Follow these gated phases and STOP for my approval after Phase 3:
- Phase 1 (Data Structures / Types): Propose exact structs, schemas, and discriminated unions.
- Phase 2 (Interfaces / Signatures): Propose exact function/port signatures (no unnecessary wrappers).
- Phase 3 (TODO Blast Radius): List exact files and exact locations where edits/TODOs will go.

(Optional Phase 4 for high-risk core changes: After I approve, implement a trial pass, run tests, then report every place you had to deviate from our types/interfaces/TODOs before we lock the final code.)
```

---

## 6. Hypothesis-First Root-Cause Debugging Prompt (Stops Symptom Patching)
```markdown
Do NOT edit any code yet.

## Expected Invariant
<What MUST hold true>

## Raw Evidence
<Paste exact stack trace, failing test output, trace_id, or git bisect culprit commit>

## Relevant Code Slice
<Exact file paths / lines>

Using ONLY the evidence above:
1. List your top 3 root-cause hypotheses ranked by probability, citing exact line/log evidence for each.
2. Identify any assumptions that are NOT yet proven.
3. Give me the SINGLE fastest diagnostic log, query, or minimal failing test that will confirm or falsify Hypothesis #1.
```

---

## 7. Pre-Feature Codebase Simplification Audit (Fight AI Bloat Between Slices)
```markdown
Audit this codebase for unnecessary complexity, duplicated logic, dead code, over-abstractions, and assumptions that no longer hold.
Show me what we could remove or simplify, with exact `file:line` evidence for each recommendation.
Then propose the smallest behavior-preserving refactoring plan (verified by existing tests) BEFORE we add the next feature.
```

---

## 8. Clean-Slate Adversarial Review Prompt (Run in Fresh Session — `Carbon` or `Neon Extra`)
```markdown
You are an independent, skeptical senior engineer who did NOT write this code.
Inspect ONLY `git diff` (against `main`) and `docs/SPEC.md` using the `adversarial-review` skill.
Assume hidden bugs, security flaws, or bloat exist. Check:
1. Spec Drift (anything missing or unrequested)
2. DRY / Duplication & Unnecessary Abstractions
3. Security (Auth, IDOR/RLS, input validation, slopsquatting/new deps, secrets, error leaks)
4. Performance & Complexity (`O(n²)` loops, N+1 queries, missing indexes, blocking I/O)
5. Test Integrity (zero weakened assertions, `.skip`, or mirror tests)

Drop trivial style nitpicks (linters handle those). Output only high-signal findings ranked Critical / High / Medium with exact `file:line` and concrete fixes.
```

---

## 9. End-of-Session Handoff Prompt (Trigger at ~50% Context or After Any Slice)
```markdown
Stop implementation and run the `session-handoff` skill.
1. Update `docs/JOURNEY_LOG.md`, `docs/DECISION_LOG.md` (including rejected approaches), and `feature-tracking.json`.
2. Write a strictly factual `.agents/handoff.md` (<120 lines): Objective, Verified Commits, Uncommitted/Red State, Key Invariants (`file:line`), Dead Ends NOT to Retry, and Exact Next Atomic Step.
3. Print the **Autopilot Handoff Box** telling me: whether to open a New Conversation, which model to select, and the exact 1-line starter prompt to paste next.
```

---

## 10. Deep CS Engineering Walkthrough Prompt (Automatic by Default, Manual Deep Dive)
```markdown
Pause and give me a Computer Science deep dive on `<module / slice / file>`:
1. End-to-end data flow (with a short Mermaid sequence diagram if helpful).
2. Architectural pattern & design trade-offs (why this over 2 concrete alternatives).
3. Time & space complexity (`Big-O`), concurrency/failure edge cases, and scaling bottleneck at 100× load.
4. Security & data-integrity invariants this code relies on.
```

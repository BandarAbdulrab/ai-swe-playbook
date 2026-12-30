# AI Software Engineering Playbook & Portable Starter Kit (2026)

A complete, evidence-backed engineering system for building **high-quality, well-architected, secure, production-ready software** with AI coding agents—covering **both Greenfield (0 → Production)** and **Brownfield (Existing Codebase Mastery)** workflows.

Designed for **Google Antigravity** (defaulting to **Gemini 4 Neon High** + **Gemini Helium** / **Orchestrator**), built on open standards (`AGENTS.md`, `SKILL.md`, plain CLI scripts, `.mcp.json`) so **90%+ of your workflow stays instantly portable** if you switch models or tools (Claude Code, Codex, Cursor, Aider, OpenCode, or local models).

---

## You Only Need to Remember 2 Things

You do **not** need to memorize the 7 playbook chapters or 20 checklists. The Starter Kit turns the workflow into an **autopilot state machine** that guides you phase by phase, automatically teaches you the CS architecture and trade-offs, and tells you when to start a fresh chat and which model to select.

1. **Bootstrap any new or existing project folder** (takes ~5 seconds):
   ```powershell
   .\init-project.ps1 -Target "C:\path\to\your-project"
   ```
   *(Or open the project in Antigravity and say: `"Bootstrap this project using my ai-swe-playbook starter kit."`)*
2. **Send ONE kickoff message** in a fresh Antigravity conversation (model: **Gemini 4 Neon (High)**):
   - **New project (Greenfield):** `"Start Greenfield: <describe your idea>"`
   - **Existing codebase (Brownfield):** `"Start Brownfield: <what you want to understand, fix, refactor, or add>"`

From there, the AI enforces the full workflow automatically and prints a **Handoff Box** at the end of every phase or feature slice telling you the exact next step, model, and copy-paste starter prompt.

---

## One-Time Global Setup (Optional, Recommended)

Install your 7 universal skills once into `~/.gemini/config/skills/` so **every** project you open in Antigravity App or VS Code inherits them automatically:

```powershell
.\install-global-skills.ps1
```

---

## What's Inside This Repository

### Part 1: Master Playbook (`docs/`)
Read these to master the complete **What, How, Why, When, and Trade-Offs** behind modern AI software engineering:

| File | What You'll Learn |
| :--- | :--- |
| [00-MASTER-OVERVIEW.md](./docs/00-MASTER-OVERVIEW.md) | The Governing Equation (`Model + Harness + Human Ownership`), 5-Layer Enforcement Pyramid, 3-Tier Scale Selector, Model Routing (`Neon High` / `Helium` / `Carbon` / `Orchestrator`), Session Reset Mechanics, IDE Combo, and Automatic CS Walkthroughs |
| [01-SOFTWARE-ARCHITECTURES.md](./docs/01-SOFTWARE-ARCHITECTURES.md) | Big-Picture CS Architecture Field Guide (Modular Monolith, Layered, Hexagonal/Clean, Event-Driven, Serverless, Microservices + 4 Split Triggers, CQRS, 5 AI Patterns), Hybrid Composition, Data-First Design, 8-Category NFR Matrix, and Docs/Diagrams Matrix |
| [02-GREENFIELD-WORKFLOW.md](./docs/02-GREENFIELD-WORKFLOW.md) | Complete Greenfield Track (Step 0 → Production), Brainstorm/Spec/Elephant-Goldfish, Walking Skeleton, Loops & Harness Engineering, Red-Green-Refactor TDD, UI Anti-Slop, Multi-Pass Review, and Zero-Downtime CI/CD |
| [03-BROWNFIELD-WORKFLOW.md](./docs/03-BROWNFIELD-WORKFLOW.md) | Complete Brownfield Track (Existing Codebase Mastery): 4 AI Legacy Failure Modes, 5-Stage Archaeology Playbook, Characterization & Golden-Master Tests, Strangler Fig / Branch by Abstraction / Mikado Method, and Scientist Production Parity |
| [04-QUALITY-SECURITY-PERF-LEGAL.md](./docs/04-QUALITY-SECURITY-PERF-LEGAL.md) | Systematic Debugging (`git bisect`, Hypothesis-First, OTel), Performance & Bottleneck Profiling (empirical benchmarks, `EXPLAIN ANALYZE`, caching, `k6`), Tri-Layer OWASP 2025–2026 Security, GitHub Free vs. Local `Gitleaks`, Compliance-by-Offloading, and GDPR/ToS/Licenses/WCAG/PCI-DSS |
| [05-TOOLS-STACK-LOCAL-AI-PORTABILITY.md](./docs/05-TOOLS-STACK-LOCAL-AI-PORTABILITY.md) | MCP vs. CLI vs. Skills vs. LSP (token benchmarks), RAG vs. Agentic Search, Rust-Speed Linters, 2026 \$0 Serverless & \$5 VPS Stacks, Exact Local AI Setup for **ASUS Vivobook 14X OLED (i9-13900H / 16 GB RAM / RTX 3050 4 GB)**, Antigravity Actions, ~\$20/mo Budget, and 90/10 Multi-Model Portability |
| [06-PROMPT-AND-TEMPLATE-LIBRARY.md](./docs/06-PROMPT-AND-TEMPLATE-LIBRARY.md) | Ready-to-copy high-leverage prompts for every phase, debugging, auditing, code review, and session handoffs |

### Part 2: Drop-In Starter Kit (`starter-kit/`)
Stamped into any repository via `init-project.ps1` (safe, non-destructive, never overwrites existing code):

```text
starter-kit/
├── AGENTS.md                        # Lean (<120 lines) universal brain + Autopilot Phase Machine + Auto CS Walkthrough
├── CLAUDE.md                        # Windows-safe `@AGENTS.md` pointer for Claude Code
├── GEMINI.md                        # Thin Antigravity-specific adapter (<25 lines)
├── .aider.conf.yml                  # 2-line Aider pointer
├── .gitignore.template              # Blocks .env*, keys, heap dumps, .local/security-audits/, .agents/handoff.md
├── .mcp.json                        # Minimalist portable MCP config (Context7 + Playwright)
├── .github/workflows/ci.yml         # Free GitHub Actions CI (Gitleaks + auto-lint/test + Trivy)
├── .agents/
│   ├── hooks.json                   # Antigravity PreToolUse safety/test-lock, PostToolUse fast-lint, Stop verify loop
│   └── skills/                      # 7 portable agentskills.io runbooks
│       ├── plan-and-grill/SKILL.md
│       ├── brownfield-archaeology/SKILL.md
│       ├── tdd-red-green/SKILL.md
│       ├── adversarial-review/SKILL.md
│       ├── pre-launch-audit/SKILL.md
│       ├── session-handoff/SKILL.md
│       └── deep-mastery-guide/SKILL.md
├── scripts/agent/                   # 100% portable deterministic scripts (Windows/macOS/Linux)
│   ├── guard-command.py             # Blocks destructive commands, secret leaks, and Green-phase test tampering
│   ├── check-fast.py                # Sub-second auto-lint & format hook (Biome/Oxlint/Ruff/Go/Rust)
│   ├── stop-verify.py               # Bounded Stop-hook verification loop (safe against infinite loops)
│   ├── verify.ps1                   # Single Windows verification gate (Gitleaks + lint + typecheck + tests)
│   └── verify.sh                    # Single POSIX verification gate
└── docs/templates/                  # Ready-to-fill engineering artifacts
    ├── SPEC.md
    ├── PLAN.md
    ├── feature-tracking.json
    ├── ADR-MADR4.md
    ├── DECISION_LOG.md
    ├── JOURNEY_LOG.md
    ├── RUNBOOK.md
    └── design.md                    # Anti-slop UI constraints, 5 Dark Mode rules, 9 Laws of UX
```

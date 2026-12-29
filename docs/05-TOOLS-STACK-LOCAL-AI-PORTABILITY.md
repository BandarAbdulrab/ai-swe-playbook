# 05 — Tools, Protocols, Free/OSS 2026 Stacks, Local Laptop AI & Multi-Model Portability

How to pick the right agent protocols, codebase retrieval tools, deterministic analyzers, \$0 cloud stacks, exact local AI setup for your laptop, and a **90%+ model-agnostic repository architecture**.

---

## 1. MCP vs. CLI vs. Agent Skills vs. LSP (Empirical Token Economics)

Mounting 5+ eager MCP servers before a coding session can silently burn **20,000–55,000+ tokens on every single turn** just injecting JSON tool schemas—diluting attention and draining your quota. Use the **4-Layer Capability Stack**:

| Mechanism | Upfront Context Cost | Typical Single-Task Cost | Core Strength | Use It For |
| :--- | :--- | :--- | :--- | :--- |
| **1. Direct CLI** (`git`, `gh`, `psql`, `curl`, `jq`) | **~200–500 tok** | **~1.4K tok (1×)** | 10×–40× cheaper; Unix pipe composability; models already know flags natively. | **Default** for all local dev commands, builds, tests, git, DB queries, and custom headless test harnesses (`--json`). |
| **2. Agent Skills** (`SKILL.md` + `scripts/`) | **~30–50 tok / skill** | **~3.3K tok (~2.3×)** | 3-layer progressive disclosure (only name + 1-line description at rest); ships in Git; cross-agent standard (`agentskills.io`). | **Default** for workflows, SOPs, review checklists, architecture rules, and repeatable runbooks. |
| **3. LSP** (`tsserver`, `pyright`, `gopls`, `rust-analyzer`) | **~0 upfront** | On-demand spans | 100% compiler/AST accuracy—zero false positives in comments/strings. | **Default** for multi-file symbol renaming, call-site blast-radius mapping, type diagnostics. |
| **4. MCP** *(Minimalist / Deferred)* | Eager: ~19K–55K+<br>Deferred: **~300–1K** | Eager: ~59K (10–40×)<br>Deferred: **~4K–8K** | Managed OAuth 2.1, secret isolation, multimodal payloads, live external docs/browsers. | **Strictly minimalist (2–3 high-value servers max):** **Context7** (live library docs) + **Playwright / Chrome DevTools** (browser verification) + governed remote SaaS only when genuinely needed. |

---

## 2. RAG vs. Agentic Codebase Search (What Works for Code vs. Prose)

Naive vector RAG (chunking source files into a vector DB) actively **hurts active coding**: code is exact and structural, fixed chunks split classes/imports, `git checkout` invalidates embeddings, and cosine similarity returns near-duplicate wrong functions.

| Context Need | Best 2026 Solution | Why It Wins |
| :--- | :--- | :--- |
| **Active Coding, Debugging & Refactoring** | **Agentic Search (`ripgrep` + `glob` + `tree-sitter`/`ast-grep` + Repo Map / `SymDex` + LSP)** | Live filesystem truth (zero staleness), exact symbol & call-graph precision. |
| **Fast-Moving External Library Docs** | **Context7** (MCP/CLI) or vendor **`llms.txt`** | Injects exact version-matched docs (React 19, Drizzle, Tailwind v4, etc.), eliminating training-cutoff hallucinations. |
| **Whole-Repo Snapshot (<150K tokens)** | **Repomix** (`npx repomix` — XML + tree-sitter signature compression + built-in **Secretlint**) or **Gitingest** | Gives a clean, secret-redacted architectural overview for deep audits. |
| **Large Prose Knowledge Bases** *(Wikis, RFCs, ADRs, Support Policies)* | **Hybrid RAG** (BM25 + dense vectors + per-tenant ACLs) or **Linked Markdown Wiki (`wiki.md`)** | Semantic prose retrieval shines on natural-language documents, not source code. |

---

## 3. Rust-Speed Deterministic Toolchain (Zero-Token Guardrails)

Never prompt an LLM to enforce style, formatting, or known bug/security patterns—run sub-second deterministic tools via `.agents/hooks.json` (`PostToolUse`) and `scripts/agent/verify.ps1`:

| Language / Role | Recommended 2026 OSS Tool | Why It Wins |
| :--- | :--- | :--- |
| **JS / TS Lint + Format** | **Biome v2** (all-in-one w/ Biotype type-aware rules) or **Oxlint** (870+ ESLint-compatible rules, 50–100× faster) | Sub-100ms feedback loops; pair with **React Doctor** (`millionco/react-doctor`) on React apps. |
| **Python Lint + Type** | **Ruff** (lint + format) + **`ty`** (Astral, 15–30× faster than mypy) or **Pyright** | Millisecond feedback; replaces Flake8/Black/isort/pyupgrade in one binary. |
| **Go / Rust** | `golangci-lint` / `cargo clippy -- -D warnings` | Compiler-grade idiomatic and bug enforcement. |
| **Architecture Boundaries** | `dependency-cruiser` (JS/TS), `import-linter` (Python), `ArchUnit` (JVM) | Mechanically prevents Modular Monolith boundary violations in CI. |
| **SAST (Security)** | **Opengrep** (true LGPL-2.1 OSS fork of Semgrep CE) | Unrestricted open-source AST vulnerability scanning (SQLi, XSS, SSRF, IDOR). |
| **SCA / Containers / Licenses** | **Trivy** (Apache 2.0) | Single binary scanning lockfiles, Dockerfiles, IaC, SBOMs, and OSS licenses. |
| **Secret Scanning** | **Gitleaks** (local pre-commit & `PreToolUse`) + **TruffleHog** (CI history & live key verification) | Free, unlimited protection on **both private and public** repos. |
| **Dependency Updates** | **Renovate** (AGPLv3 free GitHub App) or **Dependabot** | Automated PR grouping and pinned digest updates. |

---

## 4. Best 2026 Open-Source & Free-Tier Developer Stacks

> **Critical 2025–2026 Ecosystem Shifts Reflected Below:**
> - **Vercel Hobby & GitHub Pages prohibit commercial use** → **Cloudflare Workers & Pages Free** allows commercial use with unlimited static bandwidth.
> - **Supabase Free pauses DBs after 7 days idle** → **Neon Postgres Free** auto-scales to zero and wakes cleanly without permanent pausing.
> - **MinIO Community was archived read-only** → use **RustFS** (Apache 2.0) or **SeaweedFS** for self-hosted S3, and **Cloudflare R2** for \$0 cloud egress.
> - **Lucia Auth npm package was deprecated** → use **Better Auth** (MIT, unlimited users in your own DB).

| Layer | Primary Default: \$0/mo Cloud Serverless (Commercial-Safe) | Alternative: Sovereign ~\$4–\$6/mo VPS (Zero Lock-In) |
| :--- | :--- | :--- |
| **Hosting / Compute** | **Cloudflare Workers & Pages** (100k req/day, unlimited static sites; \$5/mo gentle cliff) | **Coolify** (Apache 2.0, zero paywalls) or **Dokploy** on Hetzner VPS (always-on, 0 cold start) |
| **Database** | **Neon Postgres** (1 GB/proj, 100 CU-hrs, instant branching) or **Turso** (5 GB SQLite) | Self-hosted **PostgreSQL** (or **PocketBase** single binary for lightweight MVPs) |
| **Object Storage** | **Cloudflare R2** (10 GB free, **\$0 egress**, S3 API) | **RustFS** (Apache 2.0) or **SeaweedFS** |
| **Auth** | **Better Auth** (MIT, unlimited users in your DB) | **Better Auth** (app) / **Authentik** (self-hosted SSO) |
| **CI/CD & Testing** | **GitHub Actions** (unlimited public / 2,000 Linux min private) + Vitest/Pytest + Playwright + k6 | Same |
| **Observability** | **OpenTelemetry** → **Grafana Cloud Free** (50 GB logs/traces) + **Sentry Free** + **PostHog Free** (1M events) | **GlitchTip** (1–2 GB RAM Sentry drop-in) + **Uptime Kuma** + **Umami** (cookie-free analytics) |
| **Email & Payments** | **Resend** (free tier) + **Stripe Checkout / Paddle** (pay-per-transaction, `SAQ A`) | Same |
| **Docs & API Portal** | **Astro Starlight** + **Mermaid / D2** + **Scalar** (OpenAPI 3.1 + built-in MCP) | Same |

---

## 5. Exact Local / Private AI Setup for Your Laptop

**Your Hardware Profile:**
- **Model:** ASUS Vivobook 14X OLED (`K3405VC`)
- **CPU:** 13th Gen Intel Core `i9-13900H` (fast multi-core CPU!)
- **System RAM:** `16 GB` (`15.7 GB` usable)
- **GPU:** **NVIDIA GeForce RTX 3050 Laptop GPU — `4 GB VRAM`**

### Hardware-Accurate Sizing Rules
- Your **`4 GB VRAM`** ceiling dictates two clean local tiers—**do NOT pull 14B–30B models** (they will spill into Windows disk swap and crawl):
  1. **100% GPU Tier (Blazing Fast, 40–80+ tok/s): `3B–4B` at `Q4_K_M` (~2.2–2.8 GB weights)**
     - **`qwen2.5-coder:3b`** — Best ultra-fast local FIM tab-autocomplete inside VS Code (**Continue** extension) + instant regex/bash helpers.
     - **`gemma3:4b`** / **`phi4-mini`** — Fast offline general CS study & private Q&A.
  2. **Hybrid GPU + CPU Offload Tier (~8–15 tok/s, Usable for Privacy): `7B–8B` at `Q4_K_M` (~4.5–5.5 GB weights)**
     - **`qwen2.5-coder:7b`** — Private/NDA single-file code edits, sensitive `.env`/schema discussions, offline debugging.
     - **`deepseek-r1:7b`** (or `deepseek-r1:8b`) — Offline algorithmic/CS reasoning & debugging.
     - **Critical Memory Flags:** Always enable Flash Attention + `q8_0` KV-cache quantization (cuts context RAM ~50%) and cap context to **`8192–16384`** so Windows + VS Code + browser never hit swap!

### Quick Setup Commands (Whenever You Decide to Install It)
```powershell
# 1. Install Ollama (open-source local runtime)
winget install Ollama.Ollama

# 2. Set KV-cache quantization env vars (User scope) for 50% lower VRAM/RAM context footprint
[Environment]::SetEnvironmentVariable("OLLAMA_FLASH_ATTENTION", "1", "User")
[Environment]::SetEnvironmentVariable("OLLAMA_KV_CACHE_TYPE", "q8_0", "User")

# 3. Pull your two tailored models (total ~7 GB disk)
ollama pull qwen2.5-coder:3b    # 100% RTX 3050 VRAM (fast tab-autocomplete)
ollama pull qwen2.5-coder:7b    # Hybrid GPU+i9 CPU (private/offline coding)
```
**Role Split:** Local Ollama handles **offline/NDA snippets and optional \$0 VS Code tab-autocomplete**; **Gemini 4 Neon (High)** handles all serious multi-file engineering.

---

## 6. Google Antigravity Platform, Plan Budget & 90/10 Portability Blueprint

### 6.1 Realistic Monthly Budget (Final-Year CS Student)
- **Recommended Plan: Paid Google AI Pro — `~\$19.99/month`** *(verify local currency & student pricing at `https://antigravity.google/docs/plans.md`)*.
  - Unlocks **Gemini 4 Neon (High / Extra)**, **Gemini 4 Carbon**, **Gemini Helium/Hydrogen**, and **Orchestrator** on rolling 5-hour + weekly quota windows.
  - Combined with the \$0 Cloud Serverless stack + free GitHub + local Ollama = **~\$20/month total all-in**.
  - **Ultra (`\$99.99–\$199.99/mo`) is unnecessary** unless running heavy parallel swarms full-time. Follow our fresh-session + lean `AGENTS.md` + CLI-first rules to stretch Pro quota dramatically, and use optional Google One AI Credit overages only during rare crunch weeks if needed.

### 6.2 Native Antigravity Features Harnessed by Your Starter Kit
- **Rules (`AGENTS.md`, `GEMINI.md`, `.agents/rules/*.md`):** Hierarchical discovery up to `.git`; `24 KB/file` cap, `20,000`-token aggregate budget.
- **Skills (`.agents/skills/*/SKILL.md` or `~/.gemini/config/skills/`):** Progressive disclosure—only name & description load at rest.
- **Lifecycle Hooks (`.agents/hooks.json`):** Strict camelCase protojson at 6 checkpoints: `SessionStart`, `PreToolUse` (our safety & TDD Green-lock gate), `PostToolUse` (our sub-second auto-lint hook), `PreInvocation`, `PostInvocation`, and `Stop` (our bounded verification loop checking `continuationActive`).
- **Orchestration & Automation:** `run_workflow` (Python async fan-out + `with_budget`), `/swarm`, Sidecars/`/automation`, OS-level Terminal Sandbox, and built-in Browser Automation.

### 6.3 The 90/10 Multi-Model Portability Blueprint
Your Starter Kit separates **90%+ vendor-neutral intelligence** from **<10% thin harness adapters** so switching to Claude Code, OpenAI Codex, Cursor, Aider, or OpenCode takes under 2 minutes:

| Capability | Portable Core (90% — Author Here!) | Antigravity Adapter (<10%) | Other Tools (Zero Rewrite!) |
| :--- | :--- | :--- | :--- |
| **Always-On Rules** | `AGENTS.md` (<120 lines) | Optional `<25`-line `GEMINI.md` | Claude Code: `CLAUDE.md` (`@AGENTS.md`); Codex/Cursor/OpenCode: native `AGENTS.md`; Aider: `.aider.conf.yml` |
| **Workflow Runbooks** | `.agents/skills/*/SKILL.md` | Native discovery | Native in Codex/Cursor/OpenCode; copy/link to `.claude/skills/` for Claude Code |
| **Checks & Guards** | `scripts/agent/*.py` & `verify.ps1/.sh` | `.agents/hooks.json` thin JSON wrapper | `.claude/settings.json` / Git pre-commit / GitHub Actions call the **exact same scripts** |
| **External Tools** | `.mcp.json` (Stdio & Streamable HTTP) | `~/.gemini/config/mcp_config.json` | Native `.mcp.json` in Claude Code, Cursor, Codex, OpenCode |

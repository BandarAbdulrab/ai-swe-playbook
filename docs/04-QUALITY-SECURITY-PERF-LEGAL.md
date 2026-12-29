# 04 — Debugging, Performance & Bottlenecks, Security, and Legalities

Everything that separates an app that *works on localhost* from software that survives real users, traffic spikes, attackers, and regulators.

---

## Part 1: Systematic Debugging Techniques (Human + AI)

AI coding assistants introduce a dangerous debugging failure mode: **shotgun symptom patching** (wrapping crashes in `try/catch`, adding `?.` optional chaining, or bumping timeouts without finding the root cause).

### 1.1 The 6-Step Scientific Debugging Loop
1. **Observe:** Capture raw, exact evidence—full stack trace, HTTP payload, `trace_id`, commit SHA, exact expected vs. actual delta. Never summarize away error codes.
2. **Hypothesize:** Formulate ranked, falsifiable theories and state what evidence would *disprove* each one.
3. **Minimal Repro:** Strip away UI/unrelated modules into the smallest deterministic script or failing test that reproduces the bug on demand.
4. **Isolate:** Binary-search the fault space (disable layers, inspect OTel spans, or run **`git bisect`**).
5. **Root-Cause Fix:** Repair the broken invariant—never patch over corrupted state.
6. **Regression Test:** Confirm the new test **fails before** the fix and **passes after** the fix so the bug stays dead forever.

### 1.2 Automated Regression Hunting (`git bisect run`)
Across 1,024 commits, `git bisect` locates the exact breaking commit in **≤ 10 steps** (`O(log N)`):
```bash
git bisect start
git bisect bad HEAD
git bisect good <last-known-good-tag-or-sha>
git bisect run pytest tests/test_repro.py   # exit 0 = good, 1..127 (!=125) = bad, 125 = skip
git show <culprit-sha>
git bisect reset
```
**AI Force-Multiplier:** Feed *only* `git show <culprit-sha>` + the failing test output to **Gemini 4 Neon (High)**. Shrinking the search space from 500 files to 1 commit turns guesswork into near-certainty.

### 1.3 Stopping AI Symptom Patching: Hypothesis-First + 2-Strike Circuit Breaker
- **Hypothesis-First Gate:** Paste raw evidence + minimal code slice and explicitly command:
  > *"Do NOT edit code yet. Rank your top 3 root-cause hypotheses with exact line/log evidence, and give me 1 diagnostic log/query/test to confirm or falsify #1."*
- **The 2-Strike Circuit Breaker:** If an AI fails to resolve a bug after **2 fix cycles**, **STOP**. Wipe the polluted chat (run `session-handoff`), capture real runtime evidence (debugger breakpoint, `git bisect`, `EXPLAIN ANALYZE`, or trace span), and restart in a fresh session (optionally on **Neon Extra** or **Carbon**).

### 1.4 Structured Logging, OpenTelemetry & Error Tracking
- **Structured JSON Logs (Constant `msg`, Typed Fields):** Never `console.log("Failed " + userEmail)`. Emit JSON with static event name (`"payment_charge_failed"`), typed metadata, `trace_id`, and `span_id` (`pino` in Node, `structlog` in Python, `slog` in Go). **Scrub all PII and secrets at the logging middleware boundary.**
- **OpenTelemetry (OTel):** Vendor-neutral standard unifying **Traces**, **Metrics**, and **Logs** with W3C `traceparent` headers across HTTP, queues, and workers. **Rule:** Never put unbounded values (`user_id`, `email`, `request_id`) in **metric labels** (explodes time-series cost)—keep high-cardinality fields in **traces and logs**.
- **Error Tracking (Sentry Free / GlitchTip):** Upload private source maps in CI (delete `.map` from public builds!), scrub PII in `beforeSend`, tag every error with Git `release` SHA and `trace_id`, and alert on **SLO burn / new issue types** instead of noisy per-error pings.

---

## Part 2: Performance, Bottlenecks & Compatibility

### 2.1 Empirical Reality Checks (Measure Before Optimizing!)
Never guess where a bottleneck is—**Amdahl's Law** guarantees optimizing a 5% step yields ≤ 5% speedup while adding bugs. Keep these real benchmarks in mind before adding distributed complexity:
- **Single \$12 VPS (`1 vCPU, 2 GB RAM`) Capacity (`p95 < 500 ms`, `p99 < 1 s`, `<1%` errors, sustained 5 min):**
  - Python FastAPI + Postgres: **2,150 concurrent users** | Node.js Express + Postgres: **3,500** (+60%) | Node + **1s Nginx micro-cache**: **5,250 concurrent users (~25k–30k DAUs!)**.
  - Go / Rust + Postgres: **6,500–6,900** | Go / Rust + embedded **SQLite WAL**: **11,750–14,050 concurrent users**!
- **Scale Up Before Scaling Out (PostgreSQL Equal-Hardware Benchmark: 12 Cores / 24 GB):**
  - `1 Big Postgres Box`: **76,000 concurrent users** vs. `3 Read Replicas`: **41,000** (-46%) vs. `3 Shards`: **20,000** (-74% due to scatter-gather & ~3× CPU/request).
  - **Rule:** Always **scale vertically first**. Add read replicas or shards *only* when working-set data exceeds max-box RAM on slow/IOPS-capped disks, or max single-box CPU is truly saturated.
- **Big-O Scaling (`1,000` → `1,000,000` items):** A `0.4s` laptop run hides `O(n²)` (`×1,000,000` work!) and `O(2ⁿ)` (never finishes). Always audit hot request paths for nested loops and full table scans.

### 2.2 The Bottleneck Hunting Toolkit

| Layer | How to Measure & Diagnose | High-Leverage Fixes |
| :--- | :--- | :--- |
| **CPU** | **Flamegraphs:** `py-spy record --idle` (Python), `go tool pprof` (Go), `node --cpu-prof` / Speedscope (Node). | Move heavy JSON/regex/crypto off event loop; compile regexes once; eliminate `O(n²)` loops. |
| **Memory** | **Heap Snapshots:** `Memray` flamegraph (Python), Chrome DevTools `node --inspect` Allocation Delta (Node). *(Store dumps in `.local/`—RAM contains secrets!)* | Fix detached closures, unremoved listeners, and unbounded `Map` caches (use bounded LRU). |
| **Database** | **`EXPLAIN (ANALYZE, BUFFERS)`** + `pg_stat_statements`. Hunt `Seq Scan`, high `Rows Removed by Filter`, disk sorts, and N+1 query waterfalls. | Add composite B-tree indexes (`equality cols first, range/sort last`); fix N+1 via `JOIN` / `selectinload` / `DataLoader`; add **PgBouncer (`pool_mode = transaction`)** for serverless/high concurrency. |
| **Caching** | Track cache hit ratio + hot endpoints (`/feed`, `/profile`). | **Cache-Aside** + **1s Nginx/edge micro-cache**; defeat **Cache Stampede** with **`singleflight` request coalescing + ±15% TTL jitter**; pair event invalidation with bounded safety TTL (e.g., 5 min). |
| **Slow Work** | Anything taking `> 500 ms–1 s` (LLM calls, emails, PDFs, media, webhooks). | Return `202 Accepted` immediately; offload to **Async Queue + Workers** (BullMQ, Cloudflare Queues, SQS, Temporal) with **idempotency keys**, exponential backoff + jitter, and **Dead-Letter Queues (DLQ)**. |
| **Load Testing** | **`k6`** (JS/TS + CI SLO thresholds), **`Locust`** (Python stateful), or **`Vegeta`** (constant RPS). **Always test on realistic seeded data for ≥ 5 min!** | Run smoke load on staging before launch; correlate p99 spikes directly to `pg_stat_statements` and CPU flamegraphs. |
| **Client / Mobile** | Test on **throttled 3G / slow Wi-Fi** (not just fast home Wi-Fi!). | Eliminate sequential cold-start waterfalls: render **optimistic local snapshot** first (`0` blocking requests before first paint) + refresh remaining API calls **in parallel** (cuts slow-network startup `35s → 3s`). |

### 2.3 Frontend Core Web Vitals & Compatibility
- **Core Web Vitals (75th percentile):**
  - **LCP ≤ 2.5s:** SSR/edge cache, `fetchpriority="high"` on hero image, AVIF/WebP + `srcset`, don't lazy-load above-the-fold hero.
  - **INP ≤ 200ms:** Break long tasks (`>50ms`), avoid full-screen re-renders and layout thrashing, keep DOM lean (`<1,500` nodes).
  - **CLS ≤ 0.1:** Explicit `width`/`height` or `aspect-ratio`, skeleton placeholders reserving exact space, animate only `transform`/`opacity`.
- **Cross-Browser / Cross-OS / API Compatibility:**
  - Target **W3C WebDX Baseline Widely Available** web APIs; test Chromium + WebKit (iOS Safari `dvh` & safe-area insets) + Firefox via Playwright.
  - Cross-OS hygiene: use `path.join`/`pathlib.Path`, `.gitattributes` (`* text=auto eol=lf`), store all timestamps in **UTC ISO-8601**.
  - APIs: evolve via **Expand-Contract**, gate breaking changes in CI (`oasdiff`), and announce retirements with RFC 8594 `Deprecation` + `Sunset` HTTP headers.

---

## Part 3: Tri-Layer Security (2025–2026)

AI coding tools frequently ship working apps with disabled RLS, missing IDOR checks, hallucinated packages, and uncapped API keys. Harden **all three layers**:

### 3.1 OWASP Tri-Layer Threat Summary
1. **OWASP Web Top 10 (2025/2026):** `A01` Broken Access Control (now includes SSRF), `A02` Security Misconfiguration, **`A03` Software Supply Chain Failures (NEW)**, `A04` Crypto Failures, `A05` Injection, `A06` Insecure Design, `A07` Auth Failures, `A08` Integrity Failures, `A09` Logging/Alerting Failures, **`A10` Mishandling Exceptional Conditions (NEW — fail-open auth & leaked stack traces)**.
2. **OWASP LLM Top 10 (`LLM01–10`):** Prompt Injection, Sensitive Info Disclosure, Excessive Agency, Supply Chain, Poisoning, Unbounded Consumption (Denial-of-Wallet), Misinformation, Hidden Context Exposure, Vector/RAG ACL Leaks, Improper Output Handling (`DOMPurify` before rendering LLM output!).
3. **OWASP Agentic Top 10 (`ASI01–10`):** Goal Hijack, **Tool Poisoning & MCP Rug-Pulls** (treat every tool output as *data*, never instructions; pin MCP versions), Identity/Privilege Abuse (**Principle of Least Agency**), Unsandboxed RCE, Memory Poisoning, Insufficient Guardrails/HITL gates.

### 3.2 Critical Security Controls (Non-Negotiable)
- **AuthN & AuthZ:**
  - Browser apps: prefer **Server-Side Sessions / BFF with `HttpOnly; Secure; SameSite=Lax` cookies** — **never store tokens in `localStorage`**.
  - Federated login: **OAuth 2.1 (mandatory PKCE)** + **OIDC** (*remember: OAuth = authorization, OIDC = identity!*).
  - **Prevent IDOR/BOLA:** Check resource ownership in business logic **AND** enforce **PostgreSQL Row-Level Security** (`ENABLE` + `FORCE ROW LEVEL SECURITY`) using a non-superuser role and transaction-scoped `SET LOCAL app.current_tenant_id` (PgBouncer-safe!).
- **Anti-Slopsquatting (Supply Chain):** Research shows ~**19.7%** of AI-suggested packages don't exist (and 43% recur deterministically, letting attackers register malware under those exact names). **Always:** verify every new package before installing, commit lockfiles, run frozen CI installs with **`--ignore-scripts`**, and scan SBOMs with **Trivy**.
- **5-Layer AI API Cost & Abuse Defense (For Apps Calling LLMs):**
  1. Pre-request **per-user quota check** (daily/weekly/monthly limits in DB — **never editable by the user!**).
  2. Live **per-user kill switch** without redeploying.
  3. **Per-IP rate limiting** (stops multi-account abuse; use composite risk scores for free-trial fraud so shared home/dorm NATs aren't falsely banned).
  4. **Provider-side hard monthly spend cap** as last-resort circuit breaker.
  5. Automated **daily cost anomaly check**.
- **GitHub Free Privacy & Secret Protection (No Subscription Needed!):**
  - GitHub's native Secret Scanning + Push Protection is **free & automatic on Public repos**, but **NOT free on Private repos**.
  - **Our \$0 Universal Protection (Private + Public):** Local **Gitleaks** wired into Git pre-commit + Antigravity `PreToolUse` hook + free GitHub Actions CI + **gitignored `.local/security-audits/`** so deep vulnerability reports, threat models, and secrets **never** reach GitHub.

### 3.3 18-Point Pre-Launch Security Checklist
1. Deny-by-default auth on every API route (public routes explicitly allowlisted)
2. Object ownership (IDOR/BOLA) checked on every query/mutation
3. Postgres RLS (`ENABLE + FORCE`) on every user/tenant table (`SET LOCAL`)
4. Zero secrets in frontend bundles (`NEXT_PUBLIC_*`/`VITE_*`) or source code
5. `.env*` in `.gitignore` + `Gitleaks` clean across full Git history
6. Strict exact-origin CORS allowlist (`Vary: Origin`, **never `*` with credentials**)
7. Rate limiting on auth, password reset (30-min token expiry), write, and LLM routes
8. Strict server-side input validation (Zod `.strict()` / Pydantic `extra="forbid"`)
9. HTTPS enforced + HSTS (`max-age=63072000; includeSubDomains; preload`)
10. Private storage buckets locked to authenticated owners + signed URLs
11. Upload max file size + strict MIME/magic-byte allowlist
12. Email verification / bot protection before account activation
13. Short token TTL (5–15 min access) + rotating refresh tokens
14. Hard spending cap on every third-party/AI API key
15. Security headers verified: CSP Level 3 (`nonce` + `'strict-dynamic'`), `nosniff`, `Referrer-Policy`, `Permissions-Policy`, `frame-ancestors 'none'`
16. Zero `console.log` / structured logs containing PII, passwords, tokens, or raw prompts
17. Production debug mode OFF + friendly error fallback (zero raw stack traces)
18. **Test the entire app while logged out** + verify every AI-added dependency provenance

---

## Part 4: Legalities, Compliance & Compliance-by-Offloading

> *Engineering compliance guide for builders—not formal legal advice. Consult qualified legal counsel before high-risk commercial launches.*

### 4.1 Compliance-by-Offloading (Architectural Cheat Code)
Shrink your legal, security, and audit surface dramatically by **offloading sensitive operations to specialized external services**:

| Sensitive Operation | Offload To (2026 Default) | Compliance Burden Eliminated | What YOU Still Own (Shared Responsibility) |
| :--- | :--- | :--- | :--- |
| **Card Payments & Billing** | **Stripe Checkout** (Full Hosted Redirect) or **Paddle / Lemon Squeezy** (Merchant of Record) | Keeps you in minimal **PCI-DSS v4.0.1 `SAQ A`** (your servers never touch PAN/CVV; MoR also handles global VAT/sales tax!). | Verify webhook HMAC signatures + idempotency; store only customer/subscription IDs; never log card data; show upfront price + 1-tap Cancel. |
| **Auth / Passwords / OAuth** | **Better Auth** (battle-tested OSS crypto in your DB) or managed Auth | Eliminates hand-rolled hashing, timing attacks, OAuth PKCE bugs. | Enforce RBAC/RLS in your own queries; Sign in with Apple if offering Google Sign-In on iOS. |
| **Web Analytics** | **Umami** (cookie-free, GDPR-compliant) | **Eliminates tracking cookies** → often eliminates cookie-consent banner risk entirely! | Still disclose in Privacy Policy; if adding Meta Pixel / GA / session replay, require prior opt-in consent. |
| **Transactional Email** | **Resend / Postmark** | Handles SPF/DKIM/DMARC & bounce hygiene. | Include 1-click Unsubscribe on marketing emails; rate-limit password reset sends; never email real users from staging. |
| **Edge TLS / DDoS / WAF** | **Cloudflare Free** | Auto-renewing TLS 1.3 certs, DDoS shielding, bot mitigation. | Still secure origin APIs, CORS, and app-level auth. |

### 4.2 Core Legal & Regulatory Checklists
- **Terms of Service (ToS) & Privacy Policy:**
  - Link both on Sign-Up and in Settings (`Privacy`, `Terms`, `Delete Account`).
  - **Privacy Policy:** Plain-English list of *what* data you collect, *why* (lawful basis), **every external subprocessor** (including LLM providers), retention windows (including backup overwrite window), and how to delete data.
  - **ToS Essentials for AI Apps:** **AI Output Non-Reliance Disclaimer** (probabilistic, not legal/medical/financial advice), **Limitation of Liability & "AS IS" Warranty**, **Acceptable Use Policy** (banning abuse/scraping/uploading regulated PHI/PCI data), IP ownership of user inputs/outputs, and Refund/Cancellation policy.
- **GDPR (EU/UK) — Right to Erasure (Art. 17) Across Logs & Backups:**
  - **Trackers:** Load **zero** analytics/pixels/replays before user taps **Accept**; make **Reject** equally prominent. Execute DPAs (Art. 28) with subprocessors; 72-hour breach response plan.
  - **Logs:** Log opaque `user_id` UUIDs only + PII-scrubbing middleware + 14–30 day retention. Once the `users` row is deleted, historical logs point to nobody.
  - **Backups:** Use **Crypto-Shredding** (per-user Data Encryption Key in separate KMS destroyed on deletion) OR UK ICO **"Beyond Use"** (encrypted restricted backups + hashed suppression list replayed automatically on restore + short 30–90d expiry). Keep a PII-free erasure audit log.
- **CCPA / CPRA (2026) & COPPA & EU AI Act:**
  - Honor browser **`Sec-GPC: 1` / `navigator.globalPrivacyControl`** automatically without friction.
  - **COPPA (Under-13 Kids — up to \$53,000/violation):** Ask Date of Birth *before* saving any user data on consumer apps; block under-13 without storing anything.
  - **EU AI Act Art. 50 (Enforced Aug 2, 2026):** Clearly disclose whenever users interact with an AI chatbot/agent and mark synthetic media (C2PA/metadata).
  - **Transparent Subscriptions:** Display price, renewal cadence, and easy **one-tap Cancel in Settings** right next to Subscribe (no dark patterns).
- **Open-Source License Compatibility Traps:**
  - **Safe for closed-source commercial apps:** `MIT`, `BSD-2/3`, `Apache 2.0` (includes explicit patent grant), `LGPL` (dynamically linked).
  - **Critical Traps:**
    1. **Apache 2.0 + GPLv2-only = Incompatible!**
    2. **AGPLv3 closes the SaaS loophole:** Modifying/combining AGPLv3 software in a web app requires releasing your entire app's source code (unless buying a commercial license).
    3. **Frontend JavaScript IS distribution:** Shipping a GPLv3 JS library to users' browsers triggers GPL even in SaaS!
  - Enforce automated CI license checks (`Trivy`) on every PR.
- **AI-Generated Code Copyright & Privacy (USCO 2025):**
  - Purely AI-generated code cannot be copyrighted in the US; meaningful human architecture, editing, and selection preserve copyright (pair with closed repos/trade secrets). For commercial/NDA repos, use **Zero Data Retention (ZDR) / no-training** tiers or local models.
- **Accessibility (WCAG 2.2 Level AA — EU EAA June 2025, US ADA Title II Apr 2026):**
  - Use semantic HTML (`<button>`, `<label>`, `<nav>`, `<main>` — never `<div onClick>`), `≥ 4.5:1` text contrast, `≥ 24×24px` tap targets, visible unobscured focus rings, password-manager paste support, automated **`axe-core` in Playwright CI**, and manual `Tab`/`Shift+Tab` keyboard-only check on core flows.

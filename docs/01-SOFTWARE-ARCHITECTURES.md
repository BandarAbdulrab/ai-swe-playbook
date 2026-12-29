# 01 — Software Architectures, Data-First Design, NFRs & Engineering Docs

A complete Computer Science field guide to understanding **how real software systems are structured**, how architectural styles compose, how to choose the right one without over-engineering, and how to document systems professionally.

---

## 1. Macro & Micro Software Architecture Patterns (The Big Picture)

Real production systems rarely pick just *one* pattern—they **compose** them (e.g., a **Modular Monolith** on the outside, **Hexagonal** on the inside, with an **Event Queue** for slow background work and **Serverless Edge** for static/CDN delivery).

```mermaid
flowchart LR
    Client["Web / Mobile Clients"] --> Edge["Edge / CDN / Static\n(Serverless / Cloudflare)"]
    Edge --> Monolith["Modular Monolith (1 Deployable)\n───────────────────────\n[Users Module] [Billing Module]\n[Core Domain: Hexagonal Ports & Adapters]"]
    Monolith --> DB[("Primary DB\n(PostgreSQL)\nModule-owned tables")]
    Monolith -->|"Publish Event / Job"| Queue["Message Queue / Outbox\n(Async Workers)"]
    Queue --> Workers["Background Workers\n(Emails, AI Jobs, PDF/Video)"]
```

### Complete Architecture Comparison Matrix

| Architecture | How It Works | Strengths | Weaknesses / Traps | Reach For It When... |
| :--- | :--- | :--- | :--- | :--- |
| **1. Modular Monolith *(Default #1)*** | One deployable unit cleanly divided into domain modules (`users/`, `orders/`, `billing/`) with strict public facades and private internals, sharing one DB (with module-owned tables). | Simple to build, debug, refactor, and deploy; native ACID transactions; zero network-hop overhead; **~90% of microservice modularity at ~20% of ops cost**. | Requires discipline (automated boundary checks like `dependency-cruiser` / `import-linter`) so it doesn't decay into a "Big Ball of Mud." | **95% of new projects** (Tier 2 MVPs, capstones, startups, small-to-medium teams). |
| **2. Layered / N-Tier** | Horizontal technical slices: `Presentation (UI/Routes) → Business/Service → Data Access (Repo) → DB`. | Universally understood; fast to scaffold; clean separation of HTTP from SQL. | Business logic often leaks into controllers or becomes coupled to the ORM/DB schema; hard to swap DB or test without DB. | Simple CRUD apps and small Tier 2 services. |
| **3. Hexagonal (Ports & Adapters) / Clean *(AI & TDD Superpower)*** | Core business domain sits in the center with **zero framework/DB imports**, talking only through **Ports** (interfaces/protocols). External tech (HTTP, Postgres, Stripe, Fake in-memory test double) plugs in as **Adapters**. | **Blazingly fast, rock-solid TDD** (swap Postgres/Stripe for in-memory Fakes); domain invariants stay 100% pure; effortless to swap vendors later. | Slight extra boilerplate (interfaces + adapter wiring) — overkill for trivial 1-endpoint CRUD. | Any module with **rich business logic** (billing, pricing, permissions, state machines, AI orchestration) inside a Modular Monolith. |
| **4. Event-Driven (Pub-Sub / Queues)** | Producers emit immutable events (`OrderPlaced`) to a broker/queue; independent consumers react asynchronously (`email`, `analytics`, `AI processing`). | Loose coupling; absorbs traffic spikes; keeps HTTP response times fast (`200 OK` in `120 ms` instead of blocking `14 s` on transcoding/LLM calls). | Eventual consistency; duplicate deliveries (**consumers MUST be idempotent**); harder end-to-end tracing (needs W3C `trace_id` propagation). | Slow background jobs (LLM calls, emails, webhooks, media), or when many unrelated features react to one event. |
| **5. Serverless / Edge** | Stateless functions/workers scaled automatically by the platform (Cloudflare Workers, AWS Lambda) + managed DB/storage. | **\$0 idle cost**; scales to zero and spikes automatically; minimal server patching/ops. | Cold starts (on some platforms); execution time/memory limits; vendor runtime lock-in; DB connection exhaustion (needs pooling/HTTP drivers). | Spiky workloads, \$0 serverless indie projects, webhooks, edge APIs, static + dynamic web apps. |
| **6. Microservices** | Independent deployable services, each with its **own database**, communicating over HTTP/gRPC/events. | Independent team deployments; isolated scaling & fault domains; polyglot runtimes. | **2× CPU/request overhead** (serialization + network hops); distributed transactions (Sagas/Outbox); brutal debugging. *Empirical benchmark:* on the same \$112/mo budget, a 1×8-core monolith served **60,000 users** vs. **18,000–30,000** for 4-box microservices. | **ONLY when an empirical trigger fires** (see below)—never on Day 1! |
| **7. CQRS** *(Command Query Responsibility Segregation)* | Separate the **Write model** (normalized, validated commands) from the **Read model** (denormalized views/caches/search indexes optimized for fast queries). | Massive read scalability; clean separation when write rules and read shapes diverge wildly. | Eventual consistency between write and read stores; extra sync code. | High read/write asymmetry (feeds, dashboards, analytics) *after* simpler indexing + caching hit limits. |

### The 4 Empirical Triggers to Split a Modular Monolith into Microservices
Never split into microservices because "it sounds scalable." Wait until at least one trigger fires:
1. **Asymmetric Scaling:** One workload (e.g., GPU AI inference, video transcoding) needs radically different hardware than standard CRUD.
2. **Strict Compliance / Security Isolation:** Isolating PCI/HIPAA/high-trust workloads to shrink audit scope.
3. **Organizational Scale (Conway's Law):** Multiple independent teams collide daily in the same deploy pipeline.
4. **Genuine Tech Heterogeneity:** A subdomain truly requires a different language/runtime (e.g., Python ML worker alongside a TypeScript web backend).

---

## 2. The 5 AI System Architecture Patterns (When Your App Uses AI)

If the software *you are building* includes AI features, pick the simplest pattern that solves the user problem:

| Pattern | Architecture Flow | Best For | Key Trade-Off |
| :--- | :--- | :--- | :--- |
| **1. RAG** *(Retrieval-Augmented Generation)* | `Docs → Chunk + Embed → Vector/Hybrid DB` → at query time `Retrieve top chunks → Prompt + Context → LLM` | Grounding answers in fresh, private, or frequently changing knowledge with citations. | Must enforce **per-tenant ACL filters** before retrieval so users never see other tenants' chunks. |
| **2. Single AI Agent** | `Goal → LLM (Decide → Call Tool → Observe) loop → Memory → Done` | Multi-step dynamic tasks where steps cannot be hardcoded in advance. | Needs strict `max_steps`, spend caps, and read-only-first tool permissions. *If steps never change, use a deterministic workflow instead!* |
| **3. Multi-Agent System** | `Orchestrator → Specialist Agents (Researcher / Builder / Critic) → Shared State → Merge` | Complex tasks needing isolated contexts and adversarial verification. | Higher latency and token cost; watch for cascading errors (`ASI08`). |
| **4. LLM Gateway** | `App → Gateway (Auth + Rate/TPM Limits + Semantic Cache + Guardrails + Router) → Small / Large / Fallback / Local Model` | Production AI apps needing cost control, fallback resilience, and unified observability. | One extra hop, but prevents Denial-of-Wallet and provider-outage crashes. |
| **5. Fine-Tune & Serve** | `Base Model + Curated Dataset → Fine-Tune → Eval Suite → Dedicated Endpoint` | Fixed style/format consistency or narrow domain tasks at massive scale. | High data/maintenance cost; **does not inject fresh knowledge** (use RAG for fresh facts). |

---

## 3. Data-First Design (Always Before UI Screens)

AI coding agents build fragile backends when you start from UI screenshots without defining the data model. Always lock these 3 steps in `docs/SPEC.md` **before generating code**:
1. **Entities (What You Track):** List every core noun (`User`, `Organization`, `Project`, `Invoice`, `AuditEvent`) and its primary key (`UUIDv7` / `ULID` to avoid ID enumeration).
2. **Relationships & Cardinality (ERD):** Draw a Mermaid `erDiagram` mapping `1:1`, `1:N`, and `M:N` links, ownership (`tenant_id` / `owner_id`), cascade/soft-delete rules, and hot query indexes.
3. **Permissions Matrix (RBAC / ABAC / RLS):** For every entity and action (`Create / Read / Update / Delete`), write explicitly **who** is allowed and enforce it both in **application middleware** and **PostgreSQL Row-Level Security (RLS)**.

### Boundary Discipline (Anti-Slop Data Rule)
Validate strictly at **external boundaries** (HTTP requests via Zod `.strict()` / Pydantic `extra="forbid"`, CLI args, webhooks, env vars). Inside your core domain, pass strict typed objects and **discriminated unions** (making impossible states unrepresentable) so internal functions don't drown in redundant defensive null checks.

---

## 4. Non-Functional Requirements (NFRs) — The 8 Quantified Pillars

Never write vague NFRs like *"fast and secure."* Anchored to **ISO/IEC 25010:2023**, **OWASP ASVS 5.0**, and **FinOps**, every NFR in Tier 2–3 must specify a **target** and **how it is verified**:

| NFR Pillar | What to Specify | Example Concrete Target | How to Verify |
| :--- | :--- | :--- | :--- |
| **1. Availability & Resiliency** | Uptime SLO, RTO (max downtime), RPO (max data loss), offline/graceful fallback | 99.9% rolling 28d; graceful offline UI + independent status plane | Uptime Kuma, fault-injection toggle, backup restore drill |
| **2. Latency** | Tail percentiles (`p50`, `p95`, `p99`), never averages | Read API `p95 < 250 ms`, `p99 < 600 ms`; async offload if >1s | `k6` in staging; OpenTelemetry span histograms |
| **3. Throughput & Scale** | Expected DAUs, peak concurrent users, payload/pagination caps | `1,000` concurrent users (`p95 < 500 ms`, `<1%` errors); max 100 items/page | `k6` / `Locust` 5-minute sustained load test on seeded DB |
| **4. Security** | AuthN/AuthZ model, RLS, TLS 1.3, rate limits, OWASP ASVS L1/L2 | BFF `HttpOnly` cookies, `FORCE RLS`, Zod validation, `Gitleaks`+`Opengrep`+`Trivy` | Automated SAST/SCA + logged-out pentest + `pre-launch-audit` |
| **5. Maintainability** | Module boundaries, typing strictness, complexity & duplication caps | Zero circular deps, strict TS/Pyright, diff-scoped mutation ≥75% on core | `Biome`/`Oxlint`/`Ruff`, `dependency-cruiser`, `Stryker`/`mutmut` |
| **6. Portability / Flexibility** | Containerization, 12-Factor env config, open protocols | Standard Postgres + S3 API + OTel + OpenAPI (low vendor lock-in) | Clean spin-up from `.env.example` + Docker/IaC |
| **7. Observability** | Unified OTel traces/logs/metrics, correlation IDs, PII scrubbing | 100% W3C `trace_id` propagation; zero PII in JSON logs; error grouping | OTel → Grafana Cloud + Sentry/GlitchTip |
| **8. Cost / FinOps** | Infra + LLM unit economics, hard spending caps | \$0/mo serverless free tier; per-user daily/monthly AI quotas + hard provider cap | Billing alerts + provider hard budget limit |

---

## 5. Professional Engineering Documents & Diagrams Matrix

> **The Pragmatic Rule of Documentation:** *Match the weight of the document to the cost of being wrong.* Cheap two-way-door choice? A clean PR message is enough. Expensive one-way-door choice (schema, auth, public API, framework)? Write it down first.

| Artifact | Answers | Lifespan | Write It When... | Skip When... |
| :--- | :--- | :--- | :--- | :--- |
| **PRD / `SPEC.md`** | **What** we're building, **why**, acceptance criteria, & **Non-Goals** | Active → Archived | Every Tier 2–3 feature/product | Bug fixes, internal refactors, Tier 1 scripts |
| **RFC / Design Doc** | **Should** we & **how** (architecture, NFRs, **rejected options**, rollout) | Living during build | Tier 3 work >2 weeks, schema/API/security impact | Routine CRUD following existing patterns |
| **ADR (`MADR 4.0`)** | **What** architectural choice was locked in & **why** | **Immutable** (never edit; supersede with new ADR) | Exact moment you pick DB, auth, framework, or pattern | Easily reversible local choices |
| **C4 Diagrams (L1–L3)** | **Where** systems, containers, & components connect | Living Docs-as-Code | Every Tier 2–3 repo (L1 Context + L2 Container always; L3 only for complex core) | **Never hand-maintain Level 4 (Code)** — generate on demand |
| **Sequence / ERD / State** | **How** flows execute over time, data relates, or states transition | Embedded in `ARCHITECTURE.md` / `SPEC.md` | Auth/webhook/payment flows, DB schemas, order/job lifecycles | Simple 1-hop CRUD |
| **OpenAPI 3.1 / AsyncAPI 3.0** | Exact machine-readable HTTP / Event contract | Living, linted in CI | External/internal REST APIs (render via **Scalar**) & event queues | In-process functions (use language types) |
| **`CHANGELOG.md`** | Notable user-facing changes per SemVer (`Added/Changed/Fixed/Security`) | Append-only | Libraries, CLIs, versioned APIs, public releases | Private continuously deployed prototypes |
| **`RUNBOOK.md`** | Exact 3 AM steps to confirm, mitigate, & verify an alert | Living ops doc | Every Tier 3 production service & paging alert | Non-prod / Tier 1–2 toys |
| **3-Layer Continuity Logs** | `AGENTS.md` + `DECISION_LOG.md` (rejected paths!) + `JOURNEY_LOG.md` | Updated per milestone | Multi-session builds & brownfield work (human + AI memory) | Single 15-min task |

### Diagram Tool Selector
- **Mermaid (Default):** Renders natively in GitHub, Antigravity Artifacts, VS Code, and Starlight—best for Sequence, ERD, State, and small-to-medium C4/Flowcharts.
- **D2 (`d2lang.com`) / LikeC4:** Upgrade to these when large Tier 3 C4 architectures (>15–20 nodes) get visually tangled in Mermaid.
- **Excalidraw (`.excalidraw.svg`):** Best for fast freehand whiteboarding during brainstorming.

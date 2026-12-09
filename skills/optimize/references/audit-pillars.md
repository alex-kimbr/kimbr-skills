# 14-Pillar Production Optimization Taxonomy

Auto-detect which pillars apply to the target repository during Phase 0. Skip non-applicable pillars cleanly rather than fabricating work.

---

## Pillar 1: Network & Wire Payload Reduction (`[OPT-NET]`)
*Inspired directly by "Neon Byte Reduction (NBR)" — routinely yields 50–77% wire byte drops.*
- **What to measure:** Real bytes transferred per session, per endpoint, per WebSocket/SSE frame, compressed vs. uncompressed sizes, request frequency, and field-level payload histograms.
- **High-leverage fixes:**
  - Strip unused, internal, or UI-hidden payload fields (often 40–70% of JSON bloat — also a security win!).
  - Enable/fix transport compression (`br`/`gzip`/`zstd` for HTTP, `permessage-deflate` or binary framing for WebSockets).
  - Fix stacked streaming bugs, duplicate event broadcasts, chatty polling, and redundant refetch storms.
  - Replace full-object resyncs with delta/patch syncs, pagination/cursor limits, and field projection (`select`/sparse fieldsets).
  - Batch N tiny requests into single round-trips; coalesce concurrent identical requests.
- **Aggressive target:** **-50% to -75% wire bytes** on top traffic paths; **-50% request count** per core user flow.

## Pillar 2: Client, Mobile, Desktop & UI Responsiveness (`[OPT-UI]`)
*Inspired by the <20ms thread-opening campaign — routinely yields 50–86% faster interactions.*
- **What to measure:** Real end-to-end timings for screen transitions, route opens, list scrolling, typing/input lag, cold/warm app start, hydration, layout thrashing, and **every single operation taking >20ms** on the main/UI thread.
- **High-leverage fixes:**
  - Build a repeatable timing harness capturing p50/p95/p99 per interaction and flamegraphing every >20ms span.
  - Eliminate unnecessary re-renders, deep context cascades, unvirtualized large lists, synchronous storage/crypto on the UI thread, and layout-thrashing DOM reads/writes.
  - Preload/warm critical data and code paths on intent (hover/press/route transition); move heavy parsing/sorting/markdown/diffing to background workers or native modules.
  - Flatten view hierarchies and avoid expensive main-thread serialization across JS/native or IPC bridges.
- **Aggressive target:** **Every core interaction / transition < 20ms** (or **-60% to -85% p95 latency**); **60/120fps** scroll with zero jank frames.

## Pillar 3: Database, Queries & Data Access (`[OPT-DB]`)
*Usually the single highest-impact backend bottleneck in production businesses.*
- **What to measure:** Queries per request (count + total DB ms), `EXPLAIN (ANALYZE, BUFFERS)` on top queries, sequential scans on large tables, lock wait times, connection pool saturation, ORM hydration overhead, and unused/bloated indexes.
- **High-leverage fixes:**
  - Eliminate every N+1 query (use joins, `WHERE id = ANY(...)`, DataLoader/batching).
  - Replace `SELECT *` with explicit column projections; add composite, partial, or covering (`INCLUDE`) indexes matching real `WHERE`/`ORDER BY` clauses.
  - Replace `OFFSET` pagination on large tables with keyset/cursor pagination.
  - Batch bulk inserts/updates (`COPY`, multi-row `INSERT`, `UNNEST`), eliminate unnecessary transactions/round-trips, and drop redundant/unused indexes slowing writes.
  - Add read-optimized materialized views or denormalized counters for expensive real-time aggregations.
- **Aggressive target:** **-70% DB queries per hot route**, **-75% p95 query latency**, **zero N+1 queries** on top 20 endpoints.

## Pillar 4: Frontend Bundle, Assets & Web Vitals (`[OPT-BUNDLE]`)
- **What to measure:** Initial JS/CSS transfer + parsed bytes per route, dependency treemap, LCP / INP / CLS / TTFB, font/image payload sizes, barrel-file import cascades, and waterfall chains.
- **High-leverage fixes:**
  - Break barrel-file re-exports that defeat tree-shaking; replace heavy dependencies (e.g., `moment`, full `lodash`, massive icon packs, unsplit syntax highlighters/charts/editors) with lean or dynamically imported equivalents.
  - Code-split modals, admin routes, heavy editors, and below-the-fold widgets.
  - Convert raster assets to AVIF/WebP with proper `srcset`/sizing, subset fonts, inline critical CSS, eliminate render-blocking waterfalls, and reserve dimensions to kill CLS.
- **Aggressive target:** **-45% to -65% initial JS bundle**, **LCP < 1.5s**, **INP < 100ms**, **CLS < 0.05**.

## Pillar 5: Backend Compute, Memory & Concurrency (`[OPT-CPU]`)
- **What to measure:** CPU flamegraphs under realistic load, heap usage & GC pause times, event-loop lag / thread-pool starvation, p50/p95/p99 endpoint latency, and peak memory per instance.
- **High-leverage fixes:**
  - Eliminate repeated JSON parse/stringify, uncompiled regexes in loops, O(n^2) scans/joins in memory, redundant hashing/crypto, and synchronous I/O on async event loops.
  - Reuse HTTP/DB/TLS connection pools (`keep-alive`), stream large files/exports instead of buffering whole payloads in RAM, and bound in-memory caches to prevent OOM leaks.
  - Parallelize independent downstream I/O calls (`Promise.all` / goroutines / async gather) instead of awaiting sequentially.
- **Aggressive target:** **-50% p99 compute latency**, **-40% peak RAM**, **2x–5x throughput per core**.

## Pillar 6: Caching, State Sync & Edge Delivery (`[OPT-CACHE]`)
- **What to measure:** Cache hit/miss ratios across browser/CDN/edge/Redis/in-memory tiers, duplicate upstream requests, cache stampede/thundering-herd spikes, and origin egress volume.
- **High-leverage fixes:**
  - Add proper `Cache-Control`, `ETag` / `If-None-Match`, `stale-while-revalidate`, and immutable hashed static assets at CDN/edge.
  - Add singleflight / request coalescing so concurrent cache misses trigger one origin fetch, not 100.
  - Cache expensive deterministic computations, auth/permission lookups (with safe TTL/invalidation), and read-heavy tenant metadata with strict tenant-scoped keys.
- **Aggressive target:** **>85% cache hit ratio** on read-heavy endpoints; **-60% origin compute load**.

## Pillar 7: Test Suite Hygiene & Signal-to-Noise Purge (`[OPT-TEST]`)
*Inspired by the 423k-line unit test purge — cuts CI time, removes refactor friction, and eliminates false confidence.*
- **What to measure:** Total test LOC vs. production LOC, runtime per test file, flakiness rate, tests that break on behavior-preserving refactors, mock-to-assertion ratio, and duplicate/tautological tests (e.g., tests asserting mocked return values or testing framework internals).
- **High-leverage fixes:**
  - Audit test files in parallel batches and classify every file/suite: **Keep (High Signal)**, **Consolidate/Rewrite (Contract/Integration)**, or **Purge (Fragile / Redundant / Mock-Tautology / Dead Feature)**.
  - Replace dozens of brittle mock-heavy unit tests with fast, high-signal boundary/contract/integration tests.
  - Fix slow test setups (shared read-only fixtures, transactional DB rollbacks, avoiding unnecessary full app boots/sleeps).
- **Aggressive target:** **-50% to -70% test suite wall time**, **zero flaky tests**, and **purge 100% of zero-value mock-tautology / dead tests** while preserving or improving real bug-catching coverage.

## Pillar 8: CI/CD Pipelines & Build Speed (`[OPT-CI]`)
- **What to measure:** Wall-clock duration of every CI workflow, job, and step (checkout, install, build, typecheck, lint, test, docker build, deploy), cache hit rates, and wasted redundant runs.
- **High-leverage fixes:**
  - Fix broken dependency/build/Docker layer caches; enable remote/incremental build caching (Turborepo/Nx/Bazel/Gradle/Cargo sccache/BuildKit).
  - Run only affected packages/tests on PRs (`--affected` / path filters); shard remaining slow suites across parallel runners.
  - Cancel superseded runs on new pushes (`concurrency: cancel-in-progress`), parallelize independent lint/typecheck/test jobs, and prune redundant full rebuilds across stages.
- **Aggressive target:** **-50% to -75% PR CI wall-clock time** and **-40% CI runner minutes**.

## Pillar 9: Cloud, Infrastructure, LLM & Third-Party FinOps (`[OPT-COST]`)
*Direct bottom-line production savings for real businesses.*
- **What to measure:** Top cloud/vendor cost drivers: network egress, compute/DB idle capacity, storage/snapshot accumulation, third-party API call volume (Stripe, Maps, Email/SMS, Analytics, Auth), observability ingestion volume, and **LLM/AI token spend** (prompt sizes, cache hit rates, model routing, redundant calls).
- **High-leverage fixes:**
  - **LLM FinOps:** Enable prompt caching, strip redundant system/tool/RAG context bloat, route trivial classification/extraction tasks to small/fast models, batch embeddings, and deduplicate identical LLM queries.
  - **Cloud/Vendor FinOps:** Compress egress & move static/media behind zero-egress CDN/object storage, right-size over-provisioned pods/DBs, auto-sleep idle preview environments, cache/debounce chatty third-party API lookups, and add lifecycle retention policies on logs/buckets.
- **Aggressive target:** **-40% to -70% LLM token / egress / observability spend** with equal or better output quality.

## Pillar 10: Dead Code, Dependency Bloat & Entropy Purge (`[OPT-CLEAN]`)
*Reduces build time, bundle size, CVE exposure, onboarding friction, and AI coding token costs.*
- **What to measure:** Unreachable files, unused exports/types/components, stale feature flags, orphaned routes/endpoints, unused npm/pip/cargo/go dependencies, duplicate libraries doing the same job (e.g., 2 HTTP clients, 3 date libraries), and circular dependency cycles.
- **High-leverage fixes:**
  - Run static dead-code detectors (`knip`, `ts-prune`, `depcheck`, `vulture`, `cargo-udeps`, `deadcode`, `madge`) and verify runtime/dynamic entrypoints before deleting.
  - Remove dead feature flags and their unreachable branches; consolidate duplicate utility libraries; break circular imports.
- **Aggressive target:** **Zero unused dependencies**, **zero orphaned modules/stale flags**, **-25%+ install & typecheck time**.

## Pillar 11: Observability, Logging & Alert Noise (`[OPT-OBS]`)
- **What to measure:** Log lines & bytes emitted per request/hour, high-cardinality metric tags, noisy healthcheck/polling logs, unstructured `console.log`/print spam, unredacted payload dumps, and false-positive alert frequency.
- **High-leverage fixes:**
  - Replace chatty multi-line per-request info logs with one structured wide event / canonical log line per request (sampled for healthy 2xx traffic, 100% captured for errors/slow spans).
  - Stop logging full request/response bodies, PII, or healthcheck spam; cap metric label cardinality.
- **Aggressive target:** **-60% to -80% log ingestion volume** while **improving** root-cause debuggability on failures.

## Pillar 12: Security & Data-Flow Hardening (`[OPT-SEC]`)
*Inspired by deep data-flow security scanning on fast-moving AI-written codebases.*
- **What to measure:** End-to-end untrusted data flows (request -> validation -> authz -> DB -> serializer), over-exposed DB/ORM fields leaked into responses, missing authz/tenant checks, unthrottled expensive endpoints, webhook signature verification gaps, and critical/high CVEs.
- **High-leverage fixes:**
  - Enforce explicit response DTOs/schemas (doubles as wire-byte reduction AND eliminates accidental PII/internal-field leaks).
  - Add missing tenant-isolation checks, rate limiting on auth/AI/export/search endpoints, strict input validation, parameterized queries, and safe webhook verification.
  - Upgrade or remove vulnerable dependencies.
- **Aggressive target:** **Zero over-exposed internal/PII fields**, **zero critical/high exploitable data-flow issues**, **100% rate-limit + authz coverage on sensitive/expensive endpoints**.

## Pillar 13: Background Jobs, Queues & Async Workflows (`[OPT-JOBS]`)
- **What to measure:** Queue depth/lag, job retry/failure rates, duplicate execution rates, p95 job duration, synchronous HTTP endpoints doing heavy work (>500ms) that belong in background jobs, and unbatched fan-out storms.
- **High-leverage fixes:**
  - Move heavy email/PDF/export/webhook/AI/analytics work off synchronous user-facing request paths.
  - Enforce idempotency keys, exponential backoff with jitter, dead-letter queues, bounded concurrency, and batched workers.
- **Aggressive target:** **-80% redundant/retried job executions**, **zero sync request timeouts** on heavy workflows.

## Pillar 14: Developer Experience & Local Loop Speed (`[OPT-DX]`)
*Faster local loops compound across every human engineer AND every AI agent iteration.*
- **What to measure:** Cold `install`, `dev` server startup, HMR latency, `typecheck`, `lint`, and single-file `test` runtime.
- **High-leverage fixes:**
  - Enable TypeScript incremental/project references or fast checkers/linters (`oxlint`/`biome`/cached `eslint`), fix barrel-file HMR bottlenecks, optimize Docker dev layer caching, and add fast targeted scripts.
- **Aggressive target:** **Local typecheck/lint/targeted test < 5s**, **dev server cold start -50%**.

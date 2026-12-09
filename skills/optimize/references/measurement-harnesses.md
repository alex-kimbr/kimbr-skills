# Measurement Harnesses & Scoreboard Playbook

**Golden Rule:** Never guess where bytes, milliseconds, queries, or dollars live. Build or run a real, repeatable measurement harness first, capture exact numbers, and sort descending by total impact.

---

## Harness Principles

1. **Realistic Inputs & Warm/Cold Separation:** Measure realistic production-like payloads, record counts, and user journeys — not empty tables or trivial 1-item mocks. Report both **cold** and **warm** numbers where applicable.
2. **Repeatable One-Command Runner:** Every harness should run from a single command (e.g., `scripts/bench-<area>.<ext>` or an existing tool command) and emit machine-readable JSON + a crisp summary table so before/after comparisons are apples-to-apples.
3. **Pareto Attribution:** Always attribute totals back to **specific routes, sockets, queries, components, files, or CI jobs** so you can build a ranked Scoreboard.
4. **Non-Invasive During Phase 1:** Do not alter production behavior while measuring baselines. Prefer instrumentation wrappers, profiling flags, proxy/interceptor harnesses, read-only `EXPLAIN`, or isolated bench scripts.

---

## Concrete Measurement Recipes by Pillar

### 1. Network / Wire Bytes (`[OPT-NET]`)
- **What to build/run:**
  - Instrument or proxy real HTTP/WebSocket/SSE sessions across top 5–10 user flows (initial load, navigation, live updates, search, mutations).
  - Log per endpoint/message type: `count`, `raw_bytes`, `compressed_bytes`, `total_bytes`, `% of session total`, and **top fields by byte weight** (JSON key-size histogram).
  - Cross-reference serialized response fields against actual frontend/client consumers to quantify **unused/hidden bytes**.
- **Scoreboard columns:** `Endpoint / Event | Calls/Session | Avg Raw (KB) | Avg Wire (KB) | Total Wire (KB) | % Share | Unused Fields %`

### 2. Client / Mobile / UI Latency (`[OPT-UI]`)
- **What to build/run:**
  - Automated Playwright / Puppeteer / Detox / XCTest / Perfetto / React Profiler / custom `performance.mark`/`measure` harness driving core interactions (app open, thread/page switch, search, form submit, long-list scroll) over N iterations (e.g., 10 runs, reporting p50 / p95 / p99).
  - Flag **every single synchronous span / render / IPC call > 20ms** with stack/component attribution.
- **Scoreboard columns:** `Interaction / Span | p50 (ms) | p95 (ms) | p99 (ms) | Calls >20ms | Root Bottleneck`

### 3. Database & Query Profiling (`[OPT-DB]`)
- **What to build/run:**
  - Enable query logging/instrumentation per request on top routes (Prisma/Drizzle/SQLAlchemy/ActiveRecord/pg event hook) to count exact queries per request and detect identical repeated patterns (N+1s).
  - Run `EXPLAIN (ANALYZE, BUFFERS)` on the slowest & most frequent queries against realistic row counts.
  - Inspect `pg_stat_statements` / `pg_stat_user_tables` / `pg_stat_user_indexes` (if local/staging DB available) for seq scans and unused indexes.
- **Scoreboard columns:** `Route / Query | Queries/Req | Total DB ms | Rows Scanned vs Returned | Plan Issue (N+1 / SeqScan / Overfetch)`

### 4. Frontend Bundle & Assets (`[OPT-BUNDLE]`)
- **What to build/run:**
  - Production build with bundle analyzer (`vite-bundle-visualizer`, `@next/bundle-analyzer`, `esbuild --metafile`, `webpack-bundle-analyzer`, `source-map-explorer`).
  - Measure route-by-route initial JS/CSS (raw + brotli/gzip), largest dependencies, image/font sizes, and Lighthouse / Web Vitals metrics.
- **Scoreboard columns:** `Route / Chunk / Asset | Raw (KB) | Brotli (KB) | Top Culprit Packages | Load Timing`

### 5. Backend Compute & Memory (`[OPT-CPU]`)
- **What to build/run:**
  - Load generator (`autocannon`, `k6`, `wrk`, `hey`, `oha`) against realistic local/staging endpoints + runtime profiler (`node --cpu-prof` / `0x` / `clinic`, `py-spy`, `go tool pprof`, `cargo flamegraph`).
  - Record throughput (req/s), p50/p95/p99 latency, peak RSS/heap, and top CPU functions (% self / % total).
- **Scoreboard columns:** `Endpoint / Function | RPS | p50 (ms) | p99 (ms) | Peak RAM (MB) | Top CPU Hotspot (%)`

### 6. Caching & State Sync (`[OPT-CACHE]`)
- **What to build/run:**
  - Inspect HTTP response headers (`Cache-Control`, `ETag`, `Vary`), Redis/in-memory hit/miss counters, and client-side duplicate fetch logs during a standard user session.
- **Scoreboard columns:** `Resource / Endpoint | Req/Session | Cacheable? | Current Hit % | Duplicate Fetches | Origin Cost`

### 7. Test Suite Hygiene (`[OPT-TEST]`)
- **What to build/run:**
  - Run full test suite with per-file timing output (`vitest --reporter=json`, `jest --json`, `pytest --durations=50`, `go test -json`).
  - Compute per-directory/file metrics: test LOC, assertion count, mock count (`vi.mock`/`jest.mock`/`unittest.mock`), runtime, and recent git churn/flakiness.
  - Parallel-audit suspect files (high LOC / high mock density / slow runtime) to separate high-signal contract tests from brittle/tautological junk.
- **Scoreboard columns:** `Test File / Suite | LOC | Runtime (s) | Mock Count | Signal Grade (Keep / Consolidate / Purge) | Rationale`

### 8. CI/CD & Build Speed (`[OPT-CI]`)
- **What to build/run:**
  - Inspect CI YAML workflows + recent CI run timings (via `gh run list`/`gh run view` if available, or local timed reproductions of each CI stage).
  - Measure exact seconds spent in: checkout, install, cache restore/save, build, typecheck, lint, unit tests, e2e tests, docker build, deploy.
- **Scoreboard columns:** `Workflow / Job / Step | Avg Duration (s) | % of Wall Time | Cache Hit? | Parallelizable / Skippable?`

### 9. Cloud, Infra & LLM FinOps (`[OPT-COST]`)
- **What to build/run:**
  - Audit LLM call sites: measure average prompt/context tokens, output tokens, model tier, calls per user action, and prompt-cache eligibility.
  - Audit cloud/IaC configs, storage/egress patterns, third-party SDK call frequency, and log volume per request.
- **Scoreboard columns:** `Cost Driver | Volume / Unit | Est. Monthly Impact / Share | Primary Waste Pattern`

### 10. Dead Code, Dependency Bloat & Entropy (`[OPT-CLEAN]`)
- **What to build/run:**
  - Run ecosystem dead-code & dependency analyzers (`npx knip`, `depcheck`, `madge --circular`, `vulture`, `cargo udeps`, `go mod tidy` diff, grep for stale feature flags).
  - Verify dynamically loaded modules/routes/reflection before marking safe to delete.
- **Scoreboard columns:** `Category | Count | Est. LOC / Size | Impact (Bundle / Install / Typecheck / Maintenance)`

### 11–14. Observability, Security Data-Flow, Jobs & DX (`[OPT-OBS]`, `[OPT-SEC]`, `[OPT-JOBS]`, `[OPT-DX]`)
- **Observability:** Count log calls & bytes emitted during a single traced flow; audit metric tag cardinality.
- **Security Data-Flow:** Trace entrypoints -> authz -> DB -> serializer; list leaked internal fields, unthrottled expensive endpoints, and `npm audit`/`pip-audit`/`cargo audit` high/critical findings.
- **Background Jobs:** Inspect queue configs, retry policies, idempotency guards, and synchronous endpoints exceeding 500ms doing deferrable work.
- **Local DX:** Time `install`, `dev` cold start, `typecheck`, `lint`, and single-test execution locally with wall-clock timers.

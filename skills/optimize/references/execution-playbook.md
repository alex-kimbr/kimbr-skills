# Relentless Execution, Dual-Pass Polish & Deployment Playbook

Follow this playbook **only after** the user has approved the Master Optimization Proposal (Phase 2).

---

## 1. Execution Architecture: Clean Loop + Parallel Workers

Long optimization runs fail when the main thread gets cluttered with raw logs, sprawling file dumps, or unrelated tangents.

- **Main Coordinator Thread:** Owns the live **Scoreboard**, slice sequencing, target tracking, and final integration decisions.
- **Parallel Workers / Subagents (when supported by your runtime):**
  - **Path Mappers:** Map every route, socket, query, or test suite in parallel and return compact JSON/tables.
  - **Verifiers / Profilers:** Run benchmarks, load tests, and regression suites independently and report crisp pass/fail + before/after numbers.
  - **Skeptical Reviewers (Pass 2):** Inspect each completed slice with fresh eyes (zero sunk-cost bias).
- **Cross-Model Dual-Pass (Optional Superpower):** When your environment supports delegating to another model provider (e.g., an aggressive optimization model discovering 50–85% structural wins + a strict reviewer/polisher model auditing the diff), run Pass 2 on the secondary model if the user approved it. Otherwise, run Pass 2 in a fresh subagent with an adversarial review prompt.

---

## 2. The Relentless Target Loop (Anti-Premature-Stop Rule)

Standard agent loops stop after the first easy 15–20% win. **Do not do that.**

For each approved workstream:
```text
1. Verify baseline measurement on the committed benchmark harness.
2. Pick the #1 bottleneck on the current Scoreboard.
3. Implement a clean, vertical fix on an isolated slice (`[OPT-<AREA>] ...`).
4. Run tests + typecheck + build + benchmark harness.
5. Record the new Scoreboard numbers.
6. Check progress against the approved numeric target:
   - Target MET? -> Proceed to Pass 2 (Verification & Polish) -> Ship slice.
   - Target NOT met? -> Re-profile! Look at the NEW #1 bottleneck on the scoreboard.
     Think structurally (compression, algorithmic redesign, payload pruning,
     index/schema changes, caching, worker offload, native paths, CI sharding).
     Iterate until the target is met OR you can prove with hard profiling data
     that you hit a physical/architectural floor (explain exact floor + options).
```

---

## 3. Vertical PR / Commit Slicing Rules

Never ship a giant, tangled mega-diff. Slice every workstream into **small, reviewable, independently revertible vertical chunks**:

- **Tag every branch, commit, and PR** with its workstream prefix:
  - `[OPT-NET]` Network / Wire Bytes
  - `[OPT-UI]` Client / Mobile / App Latency
  - `[OPT-DB]` Database & Queries
  - `[OPT-BUNDLE]` Frontend Bundle & Assets
  - `[OPT-CPU]` Backend Compute & Memory
  - `[OPT-CACHE]` Caching & Edge Delivery
  - `[OPT-TEST]` Test Suite Purge & Speedup
  - `[OPT-CI]` CI/CD & Build Speed
  - `[OPT-COST]` Cloud / Infra / LLM FinOps
  - `[OPT-CLEAN]` Dead Code & Dependency Purge
  - `[OPT-OBS]` Observability & Log Volume
  - `[OPT-SEC]` Security & Data-Flow Hardening
  - `[OPT-JOBS]` Background Jobs & Async
  - `[OPT-DX]` Local DX & Dev Loop
- **One concern per slice:** Keep each slice small enough to review in minutes and revert cleanly if production metrics wobble (typically < 400–800 net lines unless it is a pure verified deletion/purge slice).
- **Every PR / slice summary MUST contain:**
  1. What changed and why
  2. Exact **Before vs. After** measurement from the harness (with command to reproduce)
  3. Verification results (tests, typecheck, build, edge-case checks)
  4. Rollback instruction (e.g., `git revert <sha>` or feature flag toggle)

---

## 4. Safe Test-Purge & Dead-Code Deletion Protocol

Deleting code is high-leverage and high-risk if done recklessly. Enforce these guardrails:
1. **Never delete tests solely to make CI green** or to artificially inflate deletion counts.
2. Only delete a test when it meets at least one objective criterion:
   - Tests deleted/unreachable code
   - Strictly duplicates coverage already enforced by a stronger integration/contract test
   - Pure mock-tautology (asserts what its own mocks returned, catching zero real bugs while breaking on every clean refactor)
   - Tests framework/third-party library internals rather than project behavior
3. Whenever purging a cluster of brittle unit tests around critical business logic (auth, billing, data integrity, state transitions), ensure a crisp, fast **contract/integration test** covers the real invariant first.
4. For dead-code deletion: double-check dynamic imports, reflection, CLI/cron/webhook entrypoints, GraphQL/RPC resolvers, and public package exports before removing.

---

## 5. Pass 2 — Independent Verification & Polish Checklist

Before marking any slice ship-ready, run a skeptical review verifying:
- [ ] **Functional equivalence:** Zero silent behavioral regressions, edge-case breakages, or API contract breaks for existing clients (including older mobile/web clients if backward compatibility matters!).
- [ ] **Benchmark integrity:** The speedup is genuine — not caused by skipping work, swallowing errors, disabling validation, or measuring a warm cache against a cold baseline.
- [ ] **Security & tenancy:** No cross-tenant cache key collisions, no accidental removal of authz/rate-limit checks, no leaked internal fields.
- [ ] **Code clarity:** No cryptic micro-hacks where clean, readable code achieves 95%+ of the gain; performance-critical invariants have a brief "why" comment.
- [ ] **Regression guard:** Where practical, preserve lightweight benchmark or budget checks (e.g., bundle budget, query-count assertion, payload-size snapshot) so the win does not regress next month.

---

## 6. Shipping, Deployment & Post-Deploy Proof

Respect the user's approved shipping and deployment mode:

1. **Pre-Ship Gate:** Full lint, typecheck, test suite, production build, and final integrated benchmark run must all be green.
2. **Deploy (only if approved):**
   - Prefer staged rollout: **staging/preview -> smoke & benchmark check -> production** (with feature flags or canary when risky).
   - Never bypass branch protections, CI gates, or production safety checks.
3. **Post-Deploy Verification:**
   - Verify health endpoints, error rates, latency/payload/DB metrics, and core user journeys after deploy.
   - If any regression or elevated error rate appears, **immediately execute the rollback plan**, stabilize production, and report root cause.
4. **Final Handoff:** Deliver the **Final Before vs. After Scoreboard** (using [proposal-template.md](proposal-template.md)), links to all PRs/commits/deployments, and the permanent commands to re-run the benchmarks.

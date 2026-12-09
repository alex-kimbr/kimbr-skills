---
name: optimize
description: >-
  Measurement-driven, end-to-end codebase and production performance optimization
  workflow. Audits the active project across network payloads, UI/app latency,
  database queries, frontend bundles, backend compute, caching, CI/CD, test bloat,
  dead code, cloud/LLM FinOps, observability, security data-flow, async jobs, and DX.
  Builds real measurement harnesses and a baseline scoreboard first, presents a full
  prioritized optimization proposal with aggressive numeric targets for user approval,
  then relentlessly implements, verifies, polishes, slices into tagged vertical PRs,
  and deploys until every approved target is met. Invoke via /optimize (optional scope
  like "/optimize network", "/optimize db", "/optimize ci", "/optimize full").
metadata:
  short-description: Measurement-driven full-stack optimization audit, proposal, build, and deploy
  version: "1.0.0"
---

# Optimize — Measurement-Driven Production Performance & Efficiency Skill

Turn any codebase into a relentlessly optimized, lean, fast, cost-efficient production system using a **measure-first, scoreboard-driven, vertical-slice execution loop**.

Works across **Claude, Gemini, and OpenAI** agents. Invoke via `/optimize` (or `$optimize`), optionally passing a scope or target:
- `/optimize` or `/optimize full` — Auto-detect the stack and audit all applicable pillars.
- `/optimize <pillars>` — Focus on specific areas (e.g., `network`, `latency`, `db`, `bundle`, `backend`, `cache`, `tests`, `ci`, `cost`, `dead-code`, `observability`, `security`, `jobs`, `dx`).
- `/optimize --target "<goal>"` — Anchor the run on an explicit user target (e.g., `"cut wire bytes by 50%"`, `"every route under 20ms"`, `"cut CI time by 60%"`).

---

## Core Operating Principles (Non-Negotiable)

1. **Measure Real Behavior First — Never Guess.**
   Do not propose or implement speculative micro-optimizations from static reading alone. Capture real numbers (wire bytes, query counts & `EXPLAIN ANALYZE`, real operation latencies, bundle graphs, CI logs, test runtimes, token/cost telemetry) and rank them on a **Scoreboard**. Real bottlenecks are almost always Pareto top-heavy.
2. **Hard Approval Gate Before Any Production Mutation.**
   Phases 0–2 are strictly **analysis, benchmarking, and planning**. You may create temporary or non-invasive benchmark scripts to gather real baselines, but **never modify production code, delete tests, open PRs, or deploy** until the user reviews and approves the Master Proposal.
3. **Aggressive Numeric Targets — Never Stop at +20%.**
   Every workstream gets a bold, measurable target (e.g., `-50% wire bytes`, `all hot ops < 20ms`, `-70% DB queries`, `-60% CI wall time`). Vague "make it faster" loops stall early. Once approved, keep profiling the *next* top bottleneck on the scoreboard and invent structural fixes until every target is met or mathematically proven bounded with evidence.
4. **Keep the Main Optimization Loop Clean.**
   Offload deep subsystem discovery, parallel path mapping, independent verification, and adversarial code review to subagents/parallel workers (using whatever subagent or cross-model delegation tool your runtime provides). Feed only crisp, structured findings back into the main thread.
5. **Small, Tagged, Reversible Vertical Slices.**
   Never dump a 10,000+ line unreviewable mega-diff. Slice approved work into clean, independently revertible vertical PRs/commits tagged by workstream (e.g., `[OPT-NET]`, `[OPT-DB]`, `[OPT-UI]`, `[OPT-TEST]`, `[OPT-CI]`, `[OPT-COST]`).
6. **Discover Boldly, Polish Strictly (Dual-Pass Quality Bar).**
   Big 50–85% wins often require bold structural changes. Every slice MUST pass a second, skeptical verification and polish pass (ideally a fresh subagent or a secondary model when cross-model delegation is available) to catch behavioral regressions, harden edge cases, verify data-flow security, and keep the diff clean.

---

## Mandatory Workflow Phases

Load the reference guides progressively as you enter each phase so context stays sharp.

### Phase 0 — Stack Discovery & Scope Calibration
1. Inspect the repository root, package manifests, runtime/frameworks, DB/ORM config, frontend/mobile targets, test runners, CI workflows (`.github/workflows`, etc.), container/deploy configs, and observability/AI integrations.
2. Read [references/audit-pillars.md](references/audit-pillars.md) and select **only the pillars that genuinely apply** to this project (skip irrelevant ones explicitly with a one-line reason).
3. If the user passed a narrow scope (e.g., `/optimize network db`), restrict deep measurement to those pillars unless a critical adjacent bottleneck directly blocks them.
4. Map how this project builds, tests, merges, and deploys so the final shipping plan matches reality (PR workflow, branch protections, CI checks, staging/prod deploy commands, or IaC).

### Phase 1 — Measurement Harness & Baseline Scoreboard
Read [references/measurement-harnesses.md](references/measurement-harnesses.md) before running benchmarks.
1. **Build or run a real, reproducible measurement harness** for each active pillar (scripts that capture real sockets/payload bytes, real query counts/timings, real route/render/operation timings, real bundle chunks, real CI step durations, test value vs. runtime stats, dead-code/unused-dep graphs, cost drivers).
2. Use parallel read-only workers/subagents (where supported) to map every path in large repos and aggregate exact measurements without polluting the main context.
3. Produce the **Baseline Scoreboard**: rank the top bottlenecks by measured impact (bytes, ms, query count, seconds, dollars, lines of fragile test bloat). Identify the top 10–20% of paths causing 70–90% of the waste.
4. Do **not** alter application logic during Phase 1. Keep any temporary harness artifacts cleanly separated (or proposed as permanent regression benchmarks in Phase 2).

### Phase 2 — Master Optimization Proposal (HARD APPROVAL GATE)
Read [references/proposal-template.md](references/proposal-template.md) and present a complete, executive-ready **Master Optimization Proposal** to the user. It MUST include:
1. **Executive Summary & Baseline Scoreboard** (measured numbers, how they were measured, and Pareto breakdown).
2. **Workstream Breakdown** (grouped by pillar, tagged `[OPT-<AREA>]`), each specifying:
   - Concrete **Baseline -> Target** numeric goal
   - Root causes discovered (with exact file paths & measured cost)
   - Exact **Fixes, Refactors, and New Capabilities/Harnesses to Build**
   - **Vertical Slice Plan** (ordered list of small PRs/commits with rollback tags)
   - Risk level, verification criteria, and rollback strategy
3. **Deployment & Verification Plan** (how changes will be merged, staged, smoke-tested, deployed, and monitored post-deploy).
4. **Explicit Approval Checklist** asking the user to confirm:
   - Scope: approve **ALL**, select specific workstreams/IDs, or adjust targets
   - Shipping mode: **tagged PRs** (default), **single feature branch**, or **direct commits**
   - Deployment mode: **deploy automatically after green CI/verification**, **deploy to staging only**, or **stop at ready-to-merge PRs**
   - Optional dual-model polish preference (if cross-model delegation is available in the user's environment)

**STOP HERE and wait for explicit user approval.** Do not write production fixes or deploy until the user confirms.

### Phase 3 — Relentless Vertical Execution Loop (Post-Approval)
Read [references/execution-playbook.md](references/execution-playbook.md) when starting execution.
Execute approved workstreams in priority order (highest impact / lowest risk first, or foundational harnesses first):
1. **Commit/stabilize the benchmark harness** so every slice is verified against the exact same automated measurement.
2. For each vertical slice (`[OPT-<AREA>] <concise title>`):
   - Implement the change cleanly on an isolated slice branch/commit.
   - Re-run the measurement harness AND relevant automated tests/typecheck/build.
   - Update the live **Scoreboard** with exact before/after deltas.
   - **Target Check**: If the workstream target is NOT yet met, re-profile the *new* top offender on the scoreboard and continue iterating (e.g., payload pruning, compression, schema/index redesign, query consolidation, caching, algorithmic optimization, native paths, CI sharding, dead-code/test purge). **Do not stop at +15–20% when the approved target is 50–85%.**
   - Only mark a target unreachable if you have hard profiling data proving the remaining floor (e.g., OS/hardware/network RTT floor) and document it clearly.
3. For **Test Purge** workstreams: never delete tests blindly. Categorize tests by signal-to-noise (mocking implementation details, redundant assertions, flaky timing tests, dead feature tests), verify coverage of real user contracts/invariants is preserved or strengthened with leaner integration tests, and confirm CI stability before and after.

### Phase 4 — Independent Verification & Dual-Pass Polish
Before shipping any slice (and once across the full integrated set):
1. Run an **independent skeptical review pass** — preferably via a fresh subagent or a secondary model (e.g., pairing bold performance discovery with a strict reviewer model) — inspecting the full diff for:
   - Silent behavioral changes, subtle race conditions, stale-cache bugs, or broken serialization contracts
   - Security / data-flow regressions (authz bypasses, cross-tenant cache leaks, over-exposed fields)
   - Code readability, maintainability, and adherence to repo conventions
   - Benchmark validity (confirming speedups aren't artifacts of skipped work, broken error paths, or warm-cache bias)
2. Fix all valid findings and re-run the full verification suite (lint, typecheck, build, test suite, and benchmark harness).

### Phase 5 — Ship, Deploy & Post-Deploy Proof
Follow the user's approved shipping and deployment mode strictly:
1. Open clean, tagged vertical PRs (each with baseline vs. post-slice scoreboard numbers, verification commands, and rollback instructions) or merge per approved mode.
2. Confirm CI is green on every slice.
3. If deployment was approved:
   - Execute the repository's sanctioned deployment workflow (staging first if available, then production).
   - Run post-deploy smoke checks and re-verify key production/staging metrics (latency, payload bytes, error rates, DB/resource health).
   - If any regression or elevated error rate appears, trigger the rollback plan immediately and report it.
4. Deliver the **Final Optimization Report** with the complete **Before vs. After Scoreboard**, list of shipped slices/PRs/deployments, permanent benchmark commands kept in the repo, and any remaining follow-up opportunities.

# Proposal & Scoreboard Templates

Use the **Master Optimization Proposal** template at the end of Phase 2 (before editing any production code), and the **Final Optimization Report** template at the end of Phase 5.

---

## Template A: Phase 2 — Master Optimization Proposal

```markdown
# Optimization Master Proposal — <Project Name>

## 1. Executive Summary
- **Stack Detected:** <languages, frameworks, DB, frontend/mobile, CI, cloud/deploy>
- **Active Pillars Audited:** <list>
- **Skipped Pillars (Not Applicable):** <list with brief 1-line reason each>
- **Measurement Harnesses Built / Run:** <list of commands/scripts used to gather real numbers>
- **Headline Opportunity:** <e.g., "-62% wire bytes, -78% DB queries on top 10 routes, -65% CI time, -48% initial JS bundle">

---

## 2. Baseline Scoreboard (Measured Reality)

| ID | Pillar | Tag | Metric | Measured Baseline | Proposed Target | Top Pareto Culprit(s) |
| :- | :----- | :-- | :----- | ----------------: | --------------: | :-------------------- |
| W1 | Network | `[OPT-NET]` | Session wire bytes | `1,840 KB` | `<= 750 KB (-59%)` | `/api/feed` unused fields (54%), uncompressed WS (23%) |
| W2 | Database | `[OPT-DB]` | Queries / hot request | `47 queries / 310ms` | `<= 6 queries / <= 45ms` | N+1 in `getDashboard()` + missing composite index |
| ... | ... | ... | ... | ... | ... | ... |

*(Include a brief per-pillar top-offenders table underneath for the heaviest bottlenecks with exact file paths.)*

---

## 3. Proposed Workstreams, Fixes & New Builds

### Workstream W1: <Title> (`[OPT-NET]`)
- **Target:** `<Baseline>` -> `<Aggressive Numeric Target>`
- **Root Causes (Measured):**
  1. `<Exact file/route + measured bytes/ms/queries>`
  2. ...
- **What We Will Build & Fix:**
  - **Harness / Guard:** `<permanent benchmark or budget check to keep regressions out>`
  - **Slice 1 (`[OPT-NET] ...`):** `<concrete change + expected impact>`
  - **Slice 2 (`[OPT-NET] ...`):** `<concrete change + expected impact>`
- **Risk & Rollback:** `<Low/Med/High>` — `<backward compatibility notes + exact revert/flag plan>`
- **Verification Gate:** `<exact benchmark + test commands>`

*(Repeat for each proposed workstream W2, W3, ... ordered by Impact / Risk.)*

---

## 4. Deployment & Verification Strategy
- **Slicing Strategy:** `<N>` vertical PRs/commits tagged `[OPT-*]`, ordered so foundational harnesses and low-risk wins land first.
- **Polish Pass:** Independent skeptical review pass per slice before merge/deploy.
- **Rollout Plan:** `<PR -> CI -> Staging smoke/bench -> Production deploy -> Post-deploy verification>`.
- **Rollback Plan:** Each slice is independently revertible; risky runtime changes guarded by `<feature flags / canary / DB online index creation>`.

---

## 5. Approval Required Before Execution

Reply to approve and configure execution:
1. **Scope:** `Approve ALL` | `Select IDs (e.g., W1, W2, W4)` | `Adjust targets: ...`
2. **Shipping Mode:** `Tagged vertical PRs (Recommended)` | `Single feature branch` | `Direct commits on current branch`
3. **Deployment Mode:** `Deploy automatically after green verification` | `Staging only` | `Stop at ready-to-merge PRs`
4. **Dual-Model Polish (optional):** `Use independent subagent (default)` | `Delegate review pass to <model>`
```

---

## Template B: Phase 5 — Final Before vs. After Report

```markdown
# Final Optimization Report — <Project Name>

## 1. Before vs. After Scoreboard

| ID | Tag | Metric | Baseline | Final | Delta | Target | Status |
| :- | :-- | :----- | -------: | ----: | ----: | -----: | :----- |
| W1 | `[OPT-NET]` | Session wire bytes | `1,840 KB` | `568 KB` | **`-69.1%`** | `-59%` | MET |
| ... | ... | ... | ... | ... | ... | ... | ... |

## 2. Shipped Vertical Slices
- `[OPT-NET]` <title> — <PR/commit link> — <measured delta> — Verified: <tests/bench>
- ...

## 3. Polish & Verification Findings Resolved
- <Concise list of edge cases, regressions, or security findings caught and fixed in Pass 2>

## 4. Deployment & Post-Deploy Health
- **Environment(s):** <staging / production>
- **Deploy Reference:** <release/deploy ID or commit>
- **Post-Deploy Checks:** <smoke tests, error rate, live latency/bytes confirmation>

## 5. Permanent Benchmark Commands Kept in Repo
- `<command 1>` — <what it verifies>
- `<command 2>` — <what it verifies>
```

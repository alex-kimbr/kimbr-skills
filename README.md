# kimbr-skills

Reusable, cross-agent skills built on the [Agent Skills](https://agentskills.io) open standard (`SKILL.md`). Every skill in this repository works across **Claude Code**, **OpenAI Codex**, **Gemini CLI**, **Antigravity**, and compatible coding agents, and can be invoked directly via slash commands.

---

## Skills Catalog

| Skill | Slash Command | Description | Entrypoint |
| :--- | :--- | :--- | :--- |
| **`optimize`** | `/optimize` *(Codex: `$optimize` or `/optimize`)* | Measurement-driven, end-to-end codebase and production performance optimization across 14 pillars (network wire bytes, `<20ms` UI/app latency, DB queries, bundles, backend compute, caching, test purge, CI/CD, cloud/LLM FinOps, dead code, observability, security data-flow, async jobs, DX). Builds real benchmarks & a baseline scoreboard first, proposes an approval-gated master plan with aggressive numeric targets, then relentlessly builds, polishes, slices into tagged vertical PRs, and deploys until every target is met. | [`skills/optimize/SKILL.md`](./skills/optimize/SKILL.md) |

*(More skills coming soon — each new skill lives in `skills/<skill-name>/`.)*

---

## Skill Details

### `optimize` (`/optimize`)

Inspired by measurement-first, multi-hour autonomous optimization playbooks (such as Neon Byte Reduction, `<20ms` UI responsiveness campaigns, and large-scale test-suite purges), expanded into a full **14-pillar production engineering audit and execution system**.

**How it works:**
1. **Phase 0 — Stack Discovery:** Auto-detects the repo's tech stack and activates only the applicable optimization pillars.
2. **Phase 1 — Measurement Harness & Baseline Scoreboard:** Builds/runs real repeatable benchmarks first (actual wire bytes, query counts/`EXPLAIN`, operation latencies, bundle sizes, CI timings, test runtime/signal ratios, dead-code & cost drivers) and ranks Pareto bottlenecks — **zero production code edits yet**.
3. **Phase 2 — Master Optimization Proposal (Hard Approval Gate):** Presents a full baseline scoreboard, root causes, aggressive numeric targets, vertical `[OPT-*]` PR slice plan, and rollout/rollback strategy, then **waits for your approval** before changing anything.
4. **Phase 3 — Relentless Vertical Execution Loop:** Ships approved work in small, independently revertible vertical PRs/commits tagged by area (`[OPT-NET]`, `[OPT-DB]`, `[OPT-UI]`, `[OPT-TEST]`, `[OPT-CI]`, `[OPT-COST]`, etc.), re-measuring after every slice and refusing to stop early at +15–20%.
5. **Phase 4 & 5 — Dual-Pass Verification, Ship & Post-Deploy Proof:** Runs a skeptical independent review pass (fresh subagent or secondary model when available), ships via your approved mode, executes deployment + post-deploy metric checks, and outputs the final **Before vs. After Scoreboard**.

**Usage examples:**
```text
/optimize                                              # Full auto-detected production audit + proposal
/optimize network db                                   # Focused audit on network payloads & database queries
/optimize tests ci                                     # Test suite hygiene purge & CI speedup
/optimize --target "cut wire bytes by 50% and CI 60%"  # Anchor directly to custom numeric targets
```

---

## Installation

### Option 1: Install via `npx skills` (Fastest)

Install all skills from this repo in one command:
```bash
npx skills add alex-kimbr/kimbr-skills
```

Or install a single skill:
```bash
npx skills add alex-kimbr/kimbr-skills --skill optimize
```

### Option 2: Universal Installer Script (Claude + Codex + Gemini + Antigravity)

Clone the repository and run the included installer to symlink all skills (or specific ones) into **Claude Code**, **OpenAI Codex**, **Gemini CLI**, and **Antigravity** at once:

```bash
git clone https://github.com/alex-kimbr/kimbr-skills.git
cd kimbr-skills

# Install ALL skills globally across Claude Code, Codex, Gemini CLI & Antigravity
./install.sh --global

# Or install only specific skill(s) globally
./install.sh --global optimize

# Or install into a specific project repository (committable for your team)
./install.sh --project /path/to/your/repo
./install.sh --project /path/to/your/repo optimize

# List all skills in this repository
./install.sh --list
```

### Option 3: Manual / Per-Platform Paths

The installer copies skills into `~/.agents/skills/<skill-name>` and symlinks them to each agent's discovery path. If you prefer manual setup, copy or symlink any folder from `skills/<skill-name>` into:

| Agent / CLI | Global Path (All Projects) | Project-Local Path | Invocation |
| :--- | :--- | :--- | :--- |
| **Shared Standard** | `~/.agents/skills/<skill>` | `.agents/skills/<skill>` | `/<skill>` |
| **Claude Code** | `~/.claude/skills/<skill>` | `.claude/skills/<skill>` | `/<skill>` |
| **OpenAI Codex** | `~/.codex/skills/<skill>` | `.codex/skills/<skill>` | `/<skill>` or `$<skill>` |
| **Gemini CLI** | `~/.gemini/skills/<skill>` | `.agents/skills/<skill>` | `/<skill>` |
| **Antigravity / T3 Code** | `~/.gemini/config/skills/<skill>` | `.agents/skills/<skill>` | `/<skill>` |

---

## Adding New Skills to This Repo

1. Create `skills/<new-skill-name>/SKILL.md` with valid YAML frontmatter (`name` and `description`).
2. Keep `SKILL.md` concise and put bulky playbooks, templates, or helper scripts in `references/`, `templates/`, or `scripts/` for progressive disclosure.
3. Add the new skill to the **Skills Catalog** table and **Skill Details** section in this `README.md`.
4. Commit and push — `./install.sh` and `npx skills add alex-kimbr/kimbr-skills` pick up new directories under `skills/` automatically.

---

## License

[MIT](./LICENSE)

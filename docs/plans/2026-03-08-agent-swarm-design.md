# Agent Swarm Architecture — Design Doc

> Approved in brainstorming session 2026-03-08.

**Goal:** A single `/swarm` command that takes an idea, runs interactive PM → auto plan → auto work → auto compound → prompts `/ship`.

**Architecture:** 4 skills (swarm, pm, swarm-plan, swarm-work) + prompt templates for sub-agents. Swarm orchestrates phases. PM is interactive; plan/work/compound are fully automatic. Compound logic lives in swarm orchestrator.

**Delivery:** Claude Code Skills in `~/.claude/skills/`, symlinked from `~/claudeorc/skills/`.

**Integration:** Existing `/ship` handles final test + review + PR. Superpowers skills (TDD, worktrees) used internally by sub-agents.

---

## Flow

```
User: /swarm "idea"
  → PM Agent (interactive) → spec
  → swarm-plan (auto, 3 parallel research agents) → plan
  → swarm-work (auto, N parallel workers) → implementation
  → compound (auto, inline) → knowledge extraction
  → "Run /ship to deliver"
```

## Key Decisions

| Decision | Choice | Rationale |
|----------|--------|-----------|
| Worker isolation | Worktree per worker | Parallel agents can't conflict |
| Review phase | Delegated to /ship | Avoids duplication with existing dual review |
| Compound storage | Project docs/ + global memory/ | Project-specific + cross-project patterns |
| Test strategy | Every worker commit must pass tests | Green-only commits; /ship does final gate |
| P1 auto-fix | Workers self-fix before reporting | Keeps pipeline moving without human input |

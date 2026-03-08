# claudeorc v0.2 — Architecture Fixes & Ship Integration

## Overview
Fix 4 architectural gaps in the swarm pipeline and integrate /ship into the orchestrator so users only need two touchpoints: confirm spec and confirm merge. Everything else is fully automatic.

## Target Users
Developers using claudeorc to go from idea to PR. They want to type `/swarm "idea"`, answer a few PM questions, then come back to a merge-ready PR.

## User Stories

- As a developer, I want worktree changes merged back to my feature branch automatically so that parallel workers don't leave orphaned branches.
  - **AC:** After all workers complete, all changes are on a single feature branch with clean commits. Merge conflicts stop the pipeline and report which files conflict.

- As a developer, I want `/swarm` to work from any project directory so that prompt templates resolve correctly regardless of where I run it.
  - **AC:** Running `/swarm` from any project directory correctly finds and reads prompt templates via `${CLAUDE_SKILL_DIR}`.

- As a developer, I want the combined work reviewed for integration issues before shipping so that 5 workers' code doesn't have naming conflicts or interface mismatches.
  - **AC:** After worktree merge, an integration review agent checks: naming consistency, no duplicate code, interfaces match between components, no leftover TODOs. P1 issues auto-fixed, P2+ reported.

- As a developer, I want `/swarm` to take my code all the way to a merge-ready PR so that I don't need to manually run `/ship` afterward.
  - **AC:** After compound phase, swarm automatically: creates feature branch (if not on one), commits, pushes, creates PR, runs tests, runs dual review, posts review comments. Stops at merge and asks for confirmation.

- As a developer, I want the compound phase to extract useful knowledge (not noise) so that the knowledge base stays high-signal.
  - **AC:** Compound agent only receives data from workers that had concerns, retries, or self-review findings. Workers that completed cleanly are not passed to compound.

## MVP Scope

1. **Worktree merge flow** — orchestrator merges worker worktrees back to feature branch sequentially. Conflict = stop.
2. **Prompt path fix** — all SKILL.md references to prompt templates use `${CLAUDE_SKILL_DIR}` relative paths.
3. **Remove superpowers reference** — swarm-plan's plan template no longer includes `REQUIRED SUB-SKILL: executing-plans`.
4. **Compound filtering** — only abnormal worker reports (concerns, retries, self-review findings) passed to compound agent.
5. **Integration review phase** — new phase between Work and Compound. One agent reviews combined diff for consistency.
6. **Ship integration** — Phase 6 executes /ship logic inline: feature branch → commit → push → PR → test → dual review → wait for merge confirmation.

## Out of Scope

- Modifying the standalone `/ship` skill (it keeps working independently)
- Auto-merge (always requires user confirmation)
- Updating eval definitions (do after architecture is stable)
- Adding new skills or phases beyond integration review
- Notification integrations (Discord, Slack)

## Tech Constraints

- Must use `${CLAUDE_SKILL_DIR}` (Claude Code native variable) for path resolution
- `/ship` logic is duplicated inline in swarm, not called as a sub-skill (skills can't invoke other skills programmatically)
- Merge confirmation constraint from user's CLAUDE.md: "agent 不可自动 merge"

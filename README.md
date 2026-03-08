# claudeorc

Agent swarm architecture for Claude Code.

One command takes an idea from brainstorm to implementation: interactive PM session, parallel research agents, parallel worker agents in isolated worktrees, knowledge extraction, and handoff to ship.

## Architecture

```
                         /swarm "Build a REST API"
                                  |
                    +-------------+-------------+
                    |    Phase 1: PM Agent      |  <-- interactive
                    |    brainstorm -> spec      |
                    +-------------+-------------+
                                  |
                    +-------------+-------------+
                    |    Phase 2: Plan           |  <-- automatic
                    |                            |
                    |  +--------+--------+----+  |
                    |  |Research|Codebase|Docs|  |  3 agents in parallel
                    |  +--------+--------+----+  |
                    |         \   |   /          |
                    |      merge findings        |
                    |      -> impl plan          |
                    +-------------+-------------+
                                  |
                    +-------------+-------------+
                    |    Phase 3: Work           |  <-- automatic
                    |                            |
                    |  [Worker] [Worker] [Worker] |  N agents in parallel
                    |  worktree worktree worktree |  isolated worktrees
                    |                            |
                    |  test gate after each batch |
                    +-------------+-------------+
                                  |
                    +-------------+-------------+
                    |    Phase 4: Compound       |  <-- automatic
                    |    extract knowledge       |
                    |    problems, patterns      |
                    +-------------+-------------+
                                  |
                    +-------------+-------------+
                    |    Phase 5: /ship          |
                    |    test + review + PR      |
                    +---------------------------+
```

## Quick Start

```bash
git clone <repo> ~/claudeorc
cd ~/claudeorc && ./install.sh
```

Then in any project:

```
/swarm "Build a REST API for task management"
```

The installer symlinks skills into `~/.claude/skills/` so Claude Code picks them up automatically.

## Skills

| Skill | Trigger | Description |
|-------|---------|-------------|
| **swarm** | `/swarm "idea"` | Full orchestrator. Runs all 5 phases from idea to handoff. |
| **pm** | `/pm "idea"` | Interactive product manager. Brainstorms scope, writes a spec. |
| **swarm-plan** | `/swarm-plan [spec-path]` | Dispatches 3 parallel research agents, produces implementation plan. |
| **swarm-work** | `/swarm-work [plan-path]` | Executes plan with parallel workers in worktree isolation. |

Each skill can be invoked standalone or as part of the `/swarm` pipeline.

## How It Works

### Phase 1 -- PM (interactive)

A product manager agent asks clarifying questions one at a time: target users, problem definition, MVP scope, constraints. Produces a structured spec at `docs/specs/YYYY-MM-DD-<topic>.md`. Waits for explicit user confirmation before proceeding.

### Phase 2 -- Plan (automatic)

Three research agents run in parallel, each with a different focus:
- **Research Agent** -- tech stack, build system, test framework, coding patterns
- **Codebase Agent** -- integration points, shared utilities, data models
- **Docs Agent** -- README, CLAUDE.md, package manifests, constraints

Findings are merged into an implementation plan at `docs/plans/YYYY-MM-DD-<topic>.md` with tasks, file paths, dependencies, and acceptance criteria. Independent tasks are marked for parallel execution.

### Phase 3 -- Work (automatic)

Tasks are executed in dependency order. Independent tasks run in parallel (up to 5 workers per batch). Each worker operates in an isolated git worktree so agents cannot conflict. Every batch is gated by the project's test suite. Failed workers get one retry with error context. Failed tests trigger a fix agent. Second failure stops the pipeline -- no forcing through red.

### Phase 4 -- Compound (automatic)

A review agent scans all changes from the session and extracts knowledge: problems encountered, solutions applied, reusable patterns. Writes project-level findings to `docs/knowledge/` and cross-project patterns to `~/.claude/memory/patterns/`.

### Phase 5 -- Handoff

Prints a summary of what was built, files changed, and test status. Prompts the user to run `/ship` for final delivery.

## Project Structure

```
claudeorc/
  install.sh              # Symlinks skills into ~/.claude/skills/
  skills/
    swarm/SKILL.md        # Orchestrator (all 5 phases)
    pm/SKILL.md           # Interactive PM agent
    swarm-plan/SKILL.md   # Parallel research + planning
    swarm-work/SKILL.md   # Parallel execution engine
  prompts/
    research-agent.md     # Tech stack & patterns scanner
    codebase-agent.md     # Integration point analyzer
    docs-agent.md         # Documentation & constraints reader
    worker-agent.md       # TDD worker template
  docs/
    plans/                # Generated implementation plans
    specs/                # Generated product specs
    knowledge/            # Extracted patterns and learnings
```

## Integration

claudeorc produces tested, committed code on a feature branch. It does not handle the final review or PR -- that is delegated to `/ship`, which runs a full test suite, dual code review, and opens a pull request. The two tools are complementary: `/swarm` builds, `/ship` delivers.

## Error Handling

Every phase is gated. If any phase fails, the pipeline stops and reports what went wrong. Workers get one retry. Test failures trigger a fix agent. If the fix agent also fails, execution halts. The pipeline never forces through red tests or broken phases.

## Requirements

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) CLI

## License

MIT

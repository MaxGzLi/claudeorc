# Agent Swarm Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Build 4 Claude Code skills + prompt templates that orchestrate an agent swarm from idea to implementation.

**Architecture:** Skills as SKILL.md files in `~/claudeorc/skills/`, prompt templates in `~/claudeorc/prompts/`, symlinked to `~/.claude/skills/` for activation.

**Tech Stack:** Claude Code Skills (YAML frontmatter + Markdown), Agent tool for sub-agents, Git worktrees for isolation.

---

## Task 1: Project Scaffolding

**Files:**
- Create: `skills/swarm/SKILL.md` (placeholder)
- Create: `skills/pm/SKILL.md` (placeholder)
- Create: `skills/swarm-plan/SKILL.md` (placeholder)
- Create: `skills/swarm-work/SKILL.md` (placeholder)
- Create: `prompts/research-agent.md` (placeholder)
- Create: `prompts/codebase-agent.md` (placeholder)
- Create: `prompts/docs-agent.md` (placeholder)
- Create: `prompts/worker-agent.md` (placeholder)
- Create: `install.sh`

**Step 1: Create all skill directories**

```bash
mkdir -p skills/{swarm,pm,swarm-plan,swarm-work} prompts
```

**Step 2: Create install script**

```bash
cat > install.sh << 'SCRIPT'
#!/bin/bash
# Install claudeorc skills by symlinking to ~/.claude/skills/
set -e
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SKILLS_DIR="$HOME/.claude/skills"

for skill_dir in "$SCRIPT_DIR"/skills/*/; do
  skill_name=$(basename "$skill_dir")
  target="$SKILLS_DIR/$skill_name"
  if [ -L "$target" ]; then
    rm "$target"
  fi
  ln -s "$skill_dir" "$target"
  echo "Linked: $skill_name → $target"
done
echo "Done. Skills available: /swarm, /pm, /swarm-plan, /swarm-work"
SCRIPT
chmod +x install.sh
```

**Step 3: Commit**

```bash
git add -A && git commit -m "chore: scaffold project structure"
```

---

## Task 2: Write PM Agent Skill (`skills/pm/SKILL.md`)

PM Agent is the interactive phase — user explores ideas with a product-minded agent.

**Files:**
- Create: `skills/pm/SKILL.md`

**Step 1: Write the skill**

The PM skill must:
- Accept idea as `$ARGUMENTS` or ask for it
- Ask clarifying questions one at a time (product-focused: users, value, scope, MVP)
- Think in user stories and acceptance criteria
- Produce a structured spec at `docs/specs/YYYY-MM-DD-<topic>.md`
- Spec format: Overview, User Stories, Acceptance Criteria, Out of Scope, Tech Constraints
- After user confirms spec → return control to caller

```yaml
---
name: pm
description: Use when exploring a product idea before building — interactive PM Agent that asks questions, defines scope, and produces a structured spec document
argument-hint: "[your idea in one sentence]"
---
```

Key sections:
- **Overview**: What this does (interactive PM Agent)
- **Process**: Ask questions → define scope → write spec → confirm
- **Spec template**: Structured markdown with user stories + acceptance criteria
- **Output**: `docs/specs/YYYY-MM-DD-<topic>.md`
- **Integration**: Called by `/swarm` as Phase 1, or standalone

**Step 2: Verify skill frontmatter is valid**

```bash
head -5 skills/pm/SKILL.md  # Should show valid YAML frontmatter
```

**Step 3: Commit**

```bash
git add skills/pm/SKILL.md && git commit -m "feat: add PM Agent skill"
```

---

## Task 3: Write Swarm Plan Skill (`skills/swarm-plan/SKILL.md`)

Planning phase — spawns 3 parallel research agents, merges findings into implementation plan.

**Files:**
- Create: `skills/swarm-plan/SKILL.md`
- Create: `prompts/research-agent.md`
- Create: `prompts/codebase-agent.md`
- Create: `prompts/docs-agent.md`

**Step 1: Write the 3 agent prompt templates**

Each prompt template tells a sub-agent what to research and how to report back.

`prompts/research-agent.md`:
- Scan repo for: tech stack, build system, test framework, coding patterns, directory conventions
- Output: structured findings (tech stack, patterns found, conventions)

`prompts/codebase-agent.md`:
- Analyze existing code for: integration points, shared utilities, data models, API patterns
- Output: structured findings (key files, integration points, patterns to follow)

`prompts/docs-agent.md`:
- Read: README, CLAUDE.md, existing docs, package.json/Cargo.toml/etc
- Output: structured findings (project context, constraints, existing decisions)

**Step 2: Write the swarm-plan skill**

```yaml
---
name: swarm-plan
description: Use when a product spec exists and needs to be broken into a concrete implementation plan — dispatches parallel research agents to scan repo, then synthesizes findings into tasks with dependencies
argument-hint: "[path to spec file]"
---
```

Key behaviors:
1. Read spec from `$ARGUMENTS` or find latest in `docs/specs/`
2. Dispatch 3 Agent tool calls **in parallel** (Explore subagent_type):
   - Research Agent (uses `prompts/research-agent.md` as instructions)
   - Codebase Agent (uses `prompts/codebase-agent.md`)
   - Docs Agent (uses `prompts/docs-agent.md`)
3. Merge all 3 findings
4. Produce implementation plan: `docs/plans/YYYY-MM-DD-<topic>.md`
   - Tasks with exact file paths
   - Dependencies between tasks
   - Acceptance criteria per task
   - Independent tasks marked for parallel execution
5. Plan follows superpowers:writing-plans format

**Step 3: Commit**

```bash
git add skills/swarm-plan/ prompts/ && git commit -m "feat: add swarm-plan skill with research agent prompts"
```

---

## Task 4: Write Worker Agent Prompt (`prompts/worker-agent.md`)

**Files:**
- Create: `prompts/worker-agent.md`

**Step 1: Write the worker prompt template**

Based on the existing `implementer-prompt.md` pattern from superpowers, but adapted:
- Receives: task description, file paths, acceptance criteria, project context
- Must: implement → write tests → run tests → fix if red → commit only if green
- Must: self-review before reporting
- Must: ask questions if unclear (don't guess)
- Reports: what was done, files changed, test results, concerns

**Step 2: Commit**

```bash
git add prompts/worker-agent.md && git commit -m "feat: add worker agent prompt template"
```

---

## Task 5: Write Swarm Work Skill (`skills/swarm-work/SKILL.md`)

Execution phase — dispatches parallel worker agents per task.

**Files:**
- Create: `skills/swarm-work/SKILL.md`

**Step 1: Write the skill**

```yaml
---
name: swarm-work
description: Use when an implementation plan with independent tasks needs to be executed — dispatches parallel worker agents with worktree isolation, tests after every change, commits only when green
argument-hint: "[path to plan file]"
---
```

Key behaviors:
1. Read plan from `$ARGUMENTS` or find latest in `docs/plans/`
2. Parse tasks, identify which are independent (can run in parallel) vs sequential (have deps)
3. For each batch of independent tasks:
   a. Dispatch worker agents **in parallel** using Agent tool
      - Each agent gets: full task text, project context, acceptance criteria
      - Each agent uses `prompts/worker-agent.md` as instruction base
      - Each agent works in isolated worktree (`isolation: "worktree"`)
   b. Wait for all agents in batch to complete
   c. Merge worktree changes back
   d. Run system-wide tests
   e. If tests fail: dispatch fix agent for failing tests
   f. If tests pass: move to next batch
4. After all batches done: report summary

Decision flowchart for parallelization:
```
Task has unmet dependency? → Sequential (wait)
Task is independent? → Parallel (dispatch now)
More than 5 parallel? → Batch into groups of 5
```

**Step 2: Commit**

```bash
git add skills/swarm-work/SKILL.md && git commit -m "feat: add swarm-work skill for parallel execution"
```

---

## Task 6: Write Swarm Orchestrator Skill (`skills/swarm/SKILL.md`)

Main entry point — `/swarm` command that orchestrates all phases.

**Files:**
- Create: `skills/swarm/SKILL.md`

**Step 1: Write the skill**

```yaml
---
name: swarm
description: Use when starting a new project or feature from scratch — one command that orchestrates PM brainstorm, parallel planning, swarm execution, knowledge extraction, then prompts /ship to deliver
argument-hint: "[your idea in one sentence]"
disable-model-invocation: true
---
```

Key behaviors:

**Phase 1 — PM (interactive)**
1. If `$ARGUMENTS` provided, pass idea to PM Agent
2. Invoke `/pm $ARGUMENTS`
3. PM Agent handles interactive brainstorm → produces spec
4. User confirms spec → proceed

**Phase 2 — Plan (automatic)**
1. Invoke swarm-plan with spec path
2. 3 parallel research agents scan repo
3. Produces implementation plan
4. Brief summary shown to user (no confirmation needed — full auto)

**Phase 3 — Work (automatic)**
1. Invoke swarm-work with plan path
2. Parallel workers execute tasks
3. Tests after every change
4. Green-only commits

**Phase 4 — Compound (automatic, inline)**
1. After work completes, analyze what was built:
   - Dispatch 1 Agent: "Review all changes in this session. Extract: problems encountered, solutions applied, patterns worth remembering."
2. Write project-level knowledge: `docs/knowledge/YYYY-MM-DD-<topic>.md`
3. Write global patterns (if any): `~/.claude/memory/patterns/<topic>.md`

**Phase 5 — Handoff**
1. Show summary: what was built, files changed, tests status
2. Say: "Swarm complete. Run `/ship` to deliver."

Error handling:
- Any phase fails → stop and report to user
- Worker tests fail after 2 retries → stop and report
- Never force through failures

**Step 2: Commit**

```bash
git add skills/swarm/SKILL.md && git commit -m "feat: add swarm orchestrator skill"
```

---

## Task 7: README and Final Polish

**Files:**
- Create: `README.md`

**Step 1: Write README**

Content:
- Project name: claudeorc (Claude Orchestrator)
- One-line: Agent swarm architecture for Claude Code
- Architecture diagram (ASCII)
- Quick start: `git clone` + `./install.sh` + `/swarm "your idea"`
- Skills reference table
- How it works (5 phases)
- Integration with /ship
- Requirements: Claude Code

**Step 2: Initial git tag**

```bash
git add README.md && git commit -m "docs: add README"
git tag v0.1.0
```

---

## Task 8: Install and Smoke Test

**Step 1: Run install script**

```bash
./install.sh
```

Verify: each skill dir symlinked in `~/.claude/skills/`

**Step 2: Verify skills are discoverable**

Open Claude Code, check that `/swarm`, `/pm`, `/swarm-plan`, `/swarm-work` appear in skill list.

**Step 3: Smoke test with simple idea**

```
/swarm "Build a hello world CLI tool in Node.js"
```

Verify:
- PM Agent asks questions
- After spec confirmed, plan is generated
- Workers execute
- Compound extracts knowledge
- Prompted to /ship

---

## Execution Order & Dependencies

```
Task 1 (scaffold) → no deps
Task 2 (pm skill) → depends on Task 1
Task 3 (swarm-plan + prompts) → depends on Task 1
Task 4 (worker prompt) → depends on Task 1
Task 5 (swarm-work) → depends on Task 4
Task 6 (swarm orchestrator) → depends on Tasks 2, 3, 5
Task 7 (README) → depends on Task 6
Task 8 (install + test) → depends on Task 7
```

**Parallelizable:** Tasks 2, 3, 4 can run in parallel after Task 1.

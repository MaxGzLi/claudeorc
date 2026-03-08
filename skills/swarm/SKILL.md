---
name: swarm
description: Use when starting a new project or feature from an idea — orchestrates PM brainstorm, parallel planning, swarm execution, and knowledge extraction in one command
argument-hint: "[your idea in one sentence]"
disable-model-invocation: true
---

# Swarm — Idea to Implementation Orchestrator

Takes a raw idea through 5 phases: spec, plan, build, learn, handoff. Only Phase 1 is interactive — the rest run automatically.

## Flow

```
         ┌──────────────────────┐
         │  Phase 1: PM         │ ◄── interactive
         │  brainstorm → spec   │
         └──────────┬───────────┘
                    │ user confirms
                    ▼
         ┌──────────────────────┐
         │  Phase 2: Plan       │ ◄── automatic
         │  3 research agents   │
         │  → impl plan         │
         └──────────┬───────────┘
              fail? ├──► STOP
                    ▼
         ┌──────────────────────┐
         │  Phase 3: Work       │ ◄── automatic
         │  parallel workers    │
         │  worktree isolation  │
         │  test-gated batches  │
         └──────────┬───────────┘
              fail? ├──► STOP
                    ▼
         ┌──────────────────────┐
         │  Phase 4: Compound   │ ◄── automatic
         │  review all changes  │
         │  extract knowledge   │
         └──────────┬───────────┘
                    ▼
         ┌──────────────────────┐
         │  Phase 5: Handoff    │
         │  summary + /ship     │
         └──────────────────────┘
```

## Phase 1 — PM (interactive)

Follow the `/pm` skill process:

1. Read `$ARGUMENTS` as the idea. If empty, ask: "What do you want to build?"
2. Ask clarifying questions **one at a time** (users, problem, MVP, out-of-scope, constraints). 3-5 questions, read the room.
3. Propose scope with tradeoffs. Let user push back.
4. Write spec to `docs/specs/YYYY-MM-DD-<topic>.md` using the PM spec template.
5. Show spec path + summary. **Wait for explicit confirmation before proceeding.**

On confirm, print: "Phase 1 complete. Starting planning..." and continue.

## Phase 2 — Plan (automatic)

Follow `/swarm-plan`:

1. Read the spec from Phase 1.
2. Dispatch **3 agents in ONE message** (all parallel, `subagent_type: "Explore"`):
   - **Research** — `prompts/research-agent.md` + spec
   - **Codebase** — `prompts/codebase-agent.md` + spec
   - **Docs** — `prompts/docs-agent.md` + spec
3. Merge findings (tech stack, integration points, constraints).
4. Write plan to `docs/plans/YYYY-MM-DD-<topic>.md` with tasks, file paths, deps, acceptance criteria, parallelization notes.

Print: "📋 Plan ready: `<plan-path>`" and brief task summary. No confirmation needed — proceed.

**Failure:** Stop. Print which agent failed and why.

## Phase 3 — Work (automatic)

Follow `/swarm-work`:

1. Parse plan, build dependency graph.
2. Execute in batches (max 5 workers, each using `prompts/worker-agent.md`, `subagent_type: "general-purpose"`, `isolation: "worktree"`, `mode: "bypassPermissions"`).
3. After each batch:
   - Failed worker → retry once with error context. Second failure → **STOP**.
   - Run tests. Fail → dispatch fix agent. Fix fails → **STOP**.
   - Pass → mark done, loop to next batch.
4. Print per batch: "⚡ Batch N: tasks X, Y, Z — done ✓"

**Failure:** Stop. Report which task failed, error output, and batch state.

## Phase 4 — Compound (automatic)

Dispatch ONE agent (`subagent_type: "general-purpose"`) to:

1. Review all files changed during Phases 2-3.
2. Extract: problems encountered, solutions applied, reusable patterns.
3. Write to `docs/knowledge/YYYY-MM-DD-<topic>.md` using this format per entry:

```markdown
### <Pattern Name>
- **Problem:** What went wrong or was tricky
- **Solution:** What worked
- **Prevention:** How to avoid next time
- **Tags:** #tag1 #tag2
```

4. If cross-project patterns found, also write to `~/.claude/memory/patterns/`.

## Phase 5 — Handoff

Print:

```
✅ Swarm complete
📄 Spec: docs/specs/...
📋 Plan: docs/plans/...
📁 Files changed: N
🧪 Tests: all passing
🧠 Knowledge: docs/knowledge/...

Run /ship to deliver.
```

## Error Handling

- **Any phase fails → full stop.** Print phase number, what failed, and why.
- **Never continue to Phase N+1 if Phase N failed.**
- **Worker retries exhausted → stop at Phase 3.** Report partial progress.
- **Circular dependency → stop at Phase 3.** Report the cycle.

# claudeorc

Agent swarm architecture for Claude Code. | Claude Code 的 Agent 蜂群架构。

One command takes an idea from brainstorm to implementation: interactive PM session, parallel research agents, parallel worker agents in isolated worktrees, knowledge extraction, and handoff to ship.

一条命令，从想法到实现：交互式 PM 对话、并行研究 agent、隔离 worktree 中的并行 worker agent、知识提取，最后交付。

## Architecture | 架构

```
                         /swarm "Build a REST API"
                                  |
                    +-------------+-------------+
                    |    Phase 1: PM Agent      |  <-- interactive | 交互
                    |    brainstorm -> spec      |
                    +-------------+-------------+
                                  |
                    +-------------+-------------+
                    |    Phase 2: Plan           |  <-- automatic | 自动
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
                    |    Phase 3: Work           |  <-- automatic | 自动
                    |                            |
                    |  [Worker] [Worker] [Worker] |  N agents in parallel
                    |  worktree worktree worktree |  isolated worktrees
                    |                            |
                    |  test gate after each batch |
                    +-------------+-------------+
                                  |
                    +-------------+-------------+
                    |    Phase 4: Compound       |  <-- automatic | 自动
                    |    extract knowledge       |
                    |    problems, patterns      |
                    +-------------+-------------+
                                  |
                    +-------------+-------------+
                    |    Phase 5: /ship          |
                    |    test + review + PR      |
                    +---------------------------+
```

## Quick Start | 快速开始

```bash
git clone https://github.com/MaxGzLi/claudeorc.git ~/claudeorc
cd ~/claudeorc && ./install.sh
```

Then in any project | 然后在任意项目中:

```
/swarm "Build a REST API for task management"
```

The installer symlinks skills into `~/.claude/skills/` so Claude Code picks them up automatically.

安装脚本会将 skills 软链接到 `~/.claude/skills/`，Claude Code 自动识别。

## Skills | 技能

| Skill | Trigger | EN | 中文 |
|-------|---------|-----|------|
| **swarm** | `/swarm "idea"` | Full orchestrator. Runs all 5 phases from idea to handoff. | 主编排器。从想法到交付，跑完全部 5 个阶段。 |
| **pm** | `/pm "idea"` | Interactive product manager. Brainstorms scope, writes a spec. | 交互式产品经理。探索范围，输出 spec。 |
| **swarm-plan** | `/swarm-plan [spec]` | Dispatches 3 parallel research agents, produces implementation plan. | 派发 3 个并行研究 agent，产出实施计划。 |
| **swarm-work** | `/swarm-work [plan]` | Executes plan with parallel workers in worktree isolation. | 并行 worker 在隔离 worktree 中执行计划。 |

Each skill can be invoked standalone or as part of the `/swarm` pipeline.

每个 skill 可以独立使用，也可以作为 `/swarm` 流水线的一部分。

## How It Works | 工作原理

### Phase 1 — PM (interactive | 交互)

A product manager agent asks clarifying questions one at a time: target users, problem definition, MVP scope, constraints. Produces a structured spec at `docs/specs/YYYY-MM-DD-<topic>.md`. Waits for explicit user confirmation before proceeding.

PM agent 逐个提问：目标用户、问题定义、MVP 范围、约束条件。产出结构化 spec 到 `docs/specs/`。等用户确认后才继续。

### Phase 2 — Plan (automatic | 自动)

Three research agents run in parallel, each with a different focus:

三个研究 agent 并行运行，各自关注不同方面：

- **Research Agent** — tech stack, build system, test framework, coding patterns | 技术栈、构建系统、测试框架、编码模式
- **Codebase Agent** — integration points, shared utilities, data models | 集成点、共享工具、数据模型
- **Docs Agent** — README, CLAUDE.md, package manifests, constraints | 文档、包配置、约束条件

Findings are merged into an implementation plan at `docs/plans/YYYY-MM-DD-<topic>.md` with tasks, file paths, dependencies, and acceptance criteria. Independent tasks are marked for parallel execution.

合并发现 → 产出实施计划，包含任务、文件路径、依赖关系和验收标准。独立任务标记为可并行。

### Phase 3 — Work (automatic | 自动)

Tasks are executed in dependency order. Independent tasks run in parallel (up to 5 workers per batch). Each worker operates in an isolated git worktree so agents cannot conflict. Every batch is gated by the project's test suite.

按依赖顺序执行任务。独立任务并行运行（每批最多 5 个 worker）。每个 worker 在独立的 git worktree 中运行，互不冲突。每批完成后必须通过测试。

- Failed workers get one retry with error context. | 失败的 worker 带错误上下文重试一次。
- Failed tests trigger a fix agent. Second failure stops the pipeline. | 测试失败触发修复 agent。二次失败则停止流水线。
- No forcing through red. | 绝不强行通过红色测试。

### Phase 4 — Compound (automatic | 自动)

A review agent scans all changes and extracts knowledge: problems encountered, solutions applied, reusable patterns. Writes to `docs/knowledge/` (project-level) and `~/.claude/memory/patterns/` (cross-project).

回顾 agent 扫描所有改动，提取知识：遇到的问题、解决方案、可复用模式。写入项目级 `docs/knowledge/` 和全局 `~/.claude/memory/patterns/`。

### Phase 5 — Handoff | 交付

Prints a summary and prompts the user to run `/ship` for final delivery (test + dual review + PR).

输出总结，提示用户运行 `/ship` 完成最终交付（测试 + 双重 review + PR）。

## Project Structure | 项目结构

```
claudeorc/
  install.sh              # Symlinks skills into ~/.claude/skills/
  skills/
    swarm/SKILL.md        # Orchestrator (all 5 phases) | 编排器
    pm/SKILL.md           # Interactive PM agent | 交互式 PM
    swarm-plan/SKILL.md   # Parallel research + planning | 并行研究 + 规划
    swarm-work/SKILL.md   # Parallel execution engine | 并行执行引擎
  prompts/
    research-agent.md     # Tech stack & patterns scanner | 技术栈扫描
    codebase-agent.md     # Integration point analyzer | 集成点分析
    docs-agent.md         # Documentation & constraints reader | 文档读取
    worker-agent.md       # TDD worker template | TDD worker 模板
  docs/
    plans/                # Generated implementation plans | 生成的实施计划
    specs/                # Generated product specs | 生成的产品 spec
    knowledge/            # Extracted patterns and learnings | 提取的知识
```

## Integration | 集成

claudeorc produces tested, committed code on a feature branch. It does not handle the final review or PR — that is delegated to `/ship`, which runs a full test suite, dual code review, and opens a pull request. The two tools are complementary: `/swarm` builds, `/ship` delivers.

claudeorc 在 feature branch 上产出经过测试的代码。最终的 review 和 PR 交给 `/ship` 处理——跑完整测试、双重代码审查、创建 PR。两个工具互补：`/swarm` 负责建造，`/ship` 负责交付。

## Error Handling | 错误处理

Every phase is gated. If any phase fails, the pipeline stops and reports what went wrong. Workers get one retry. Test failures trigger a fix agent. If the fix agent also fails, execution halts. The pipeline never forces through red tests or broken phases.

每个阶段都有门控。任何阶段失败，流水线立即停止并报告原因。Worker 有一次重试机会。测试失败触发修复 agent。修复也失败则完全停止。绝不强行通过。

## Requirements | 依赖

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) CLI

## License | 许可

MIT

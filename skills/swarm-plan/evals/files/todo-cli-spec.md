# CLI Todo App

## Goal
Build a command-line todo application in Python from scratch.

## Requirements
- `todo add "Buy groceries"` adds a task
- `todo list` shows all tasks with status
- `todo done <id>` marks a task complete
- `todo delete <id>` removes a task
- Tasks stored in ~/.todo.json (JSON file)
- Support filtering: `todo list --done` / `todo list --pending`

## Technical Choices
- Python 3.11+, click for CLI parsing
- No external database; JSON file storage
- Package managed with pyproject.toml
- Tests with pytest

## Out of Scope
- GUI, web interface, or API
- Multi-user support
- Cloud sync

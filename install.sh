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

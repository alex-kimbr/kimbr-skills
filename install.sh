#!/usr/bin/env bash
set -euo pipefail

# Universal installer for alex-kimbr/kimbr-skills
# Installs all skills (or specified skills) globally across Claude Code, OpenAI Codex,
# Gemini CLI, and Antigravity, or directly into a target project repository.

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_DIR="$REPO_ROOT/skills"

usage() {
  cat <<EOF
Usage:
  $(basename "$0") --list                              List all skills in this repository
  $(basename "$0") --global [skill ...]                Install all (or named) skills globally
  $(basename "$0") --project <repo-path> [skill ...]   Install all (or named) skills into a repo's .agents/skills/

Examples:
  $(basename "$0") --global
  $(basename "$0") --global optimize
  $(basename "$0") --project ~/code/my-app optimize
EOF
}

list_skills() {
  for dir in "$SKILLS_DIR"/*/; do
    [ -f "$dir/SKILL.md" ] || continue
    basename "$dir"
  done
}

link_or_replace() {
  local target="$1"
  local link_path="$2"
  mkdir -p "$(dirname "$link_path")"
  if [ -L "$link_path" ] || [ -e "$link_path" ]; then
    rm -rf "$link_path"
  fi
  ln -s "$target" "$link_path"
}

resolve_selected_skills() {
  if [ $# -eq 0 ]; then
    list_skills
  else
    for name in "$@"; do
      if [ ! -f "$SKILLS_DIR/$name/SKILL.md" ]; then
        echo "Error: skill '$name' not found in $SKILLS_DIR" >&2
        exit 1
      fi
      echo "$name"
    done
  fi
}

if [ $# -lt 1 ]; then
  usage
  exit 1
fi

MODE="$1"
shift

case "$MODE" in
  --list)
    echo "Available skills in kimbr-skills:"
    while IFS= read -r skill; do
      echo "  - $skill (/$skill)"
    done < <(list_skills)
    ;;
  --global)
    mkdir -p "$HOME/.agents/skills"
    mapfile -t SELECTED < <(resolve_selected_skills "$@")
    if [ "${#SELECTED[@]}" -eq 0 ]; then
      echo "No skills found in $SKILLS_DIR" >&2
      exit 1
    fi
    for skill in "${SELECTED[@]}"; do
      SRC="$SKILLS_DIR/$skill"
      CANONICAL="$HOME/.agents/skills/$skill"
      rm -rf "$CANONICAL"
      cp -R "$SRC" "$CANONICAL"
      link_or_replace "$CANONICAL" "$HOME/.claude/skills/$skill"
      link_or_replace "$CANONICAL" "$HOME/.codex/skills/$skill"
      link_or_replace "$CANONICAL" "$HOME/.gemini/skills/$skill"
      link_or_replace "$CANONICAL" "$HOME/.gemini/config/skills/$skill"
      echo "Installed globally: $skill -> /$skill"
    done
    echo ""
    echo "Done! Skills are linked for Claude Code, OpenAI Codex, Gemini CLI, and Antigravity."
    ;;
  --project)
    if [ $# -lt 1 ]; then
      echo "Error: --project requires a target repository path." >&2
      usage
      exit 1
    fi
    TARGET_REPO="$(cd "$1" && pwd)"
    shift
    mkdir -p "$TARGET_REPO/.agents/skills"
    mapfile -t SELECTED < <(resolve_selected_skills "$@")
    if [ "${#SELECTED[@]}" -eq 0 ]; then
      echo "No skills found in $SKILLS_DIR" >&2
      exit 1
    fi
    for skill in "${SELECTED[@]}"; do
      SRC="$SKILLS_DIR/$skill"
      DEST="$TARGET_REPO/.agents/skills/$skill"
      rm -rf "$DEST"
      cp -R "$SRC" "$DEST"
      echo "Installed into project: $DEST"
    done
    echo ""
    echo "Commit .agents/skills/ to share these skills with your team."
    ;;
  -h|--help)
    usage
    ;;
  *)
    echo "Unknown option: $MODE" >&2
    usage
    exit 1
    ;;
esac

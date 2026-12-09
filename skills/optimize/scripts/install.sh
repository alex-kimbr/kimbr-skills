#!/usr/bin/env bash
set -euo pipefail

# Portable installer for the cross-agent `optimize` skill (/optimize)
# Supports:
#   - Global user install across Claude Code, OpenAI Codex, Gemini CLI, and Antigravity
#   - Project-local install into any target repository (.agents/skills/optimize)

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_SRC="$(cd "$SCRIPT_DIR/.." && pwd)"
SKILL_NAME="optimize"

usage() {
  cat <<EOF
Usage:
  $(basename "$0") --global                 Install globally for Claude, Codex, Gemini CLI & Antigravity
  $(basename "$0") --project <repo-path>    Install into a specific project's .agents/skills/$SKILL_NAME
EOF
}

link_or_replace() {
  local target="$1"
  local link_path="$2"
  mkdir -p "$(dirname "$link_path")"
  if [ -L "$link_path" ] || [ -e "$link_path" ]; then
    rm -rf "$link_path"
  fi
  ln -s "$target" "$link_path"
  echo "  linked: $link_path -> $target"
}

if [ $# -lt 1 ]; then
  usage
  exit 1
fi

case "$1" in
  --global)
    CANONICAL="$HOME/.agents/skills/$SKILL_NAME"
    mkdir -p "$HOME/.agents/skills"
    if [ "$(realpath "$SKILL_SRC")" != "$(realpath -m "$CANONICAL")" ]; then
      rm -rf "$CANONICAL"
      cp -R "$SKILL_SRC" "$CANONICAL"
      echo "Copied canonical skill to: $CANONICAL"
    else
      echo "Canonical skill already in place: $CANONICAL"
    fi

    link_or_replace "$CANONICAL" "$HOME/.claude/skills/$SKILL_NAME"
    link_or_replace "$CANONICAL" "$HOME/.codex/skills/$SKILL_NAME"
    link_or_replace "$CANONICAL" "$HOME/.gemini/skills/$SKILL_NAME"
    link_or_replace "$CANONICAL" "$HOME/.gemini/config/skills/$SKILL_NAME"

    echo ""
    echo "Done! Invoke via /optimize in Claude Code, Gemini CLI / Antigravity, or OpenAI Codex."
    ;;
  --project)
    if [ $# -lt 2 ]; then
      echo "Error: --project requires a repository path." >&2
      usage
      exit 1
    fi
    REPO_DIR="$(cd "$2" && pwd)"
    DEST="$REPO_DIR/.agents/skills/$SKILL_NAME"
    mkdir -p "$REPO_DIR/.agents/skills"
    rm -rf "$DEST"
    cp -R "$SKILL_SRC" "$DEST"
    echo "Installed project skill at: $DEST"
    echo "Commit .agents/skills/$SKILL_NAME to share /optimize with your team across Claude, Gemini, and OpenAI."
    ;;
  *)
    usage
    exit 1
    ;;
esac

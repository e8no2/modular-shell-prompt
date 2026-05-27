#!/usr/bin/env bash
# Git branch segment. Adds a marker when the worktree is dirty.

if [ -n "${_PROMPT_GIT_LOADED:-}" ]; then
  return 0
fi
_PROMPT_GIT_LOADED=1

segment_git() {
  if ! command -v git >/dev/null 2>&1; then
    return 0
  fi
  local branch
  if ! branch="$(git symbolic-ref --quiet --short HEAD 2>/dev/null)"; then
    if ! branch="$(git rev-parse --short HEAD 2>/dev/null)"; then
      return 0
    fi
  fi
  if [ -z "${branch}" ]; then
    return 0
  fi
  local dirty=""
  if [ -n "$(git status --porcelain 2>/dev/null)" ]; then
    dirty="*"
  fi
  printf '%s%s%s%s' "$(_prompt_color git)" "${branch}" "${dirty}" "$(_prompt_reset)"
}

#!/usr/bin/env bash
# Registry, theme loader, and render loop for the modular prompt.

if [ -n "${_PROMPT_CORE_LOADED:-}" ]; then
  return 0
fi
_PROMPT_CORE_LOADED=1

_PROMPT_DIR="${BASH_SOURCE[0]%/*}"
if [ "${_PROMPT_DIR}" = "${BASH_SOURCE[0]}" ]; then
  _PROMPT_DIR="."
fi
_PROMPT_THEME="${_PROMPT_THEME:-${_PROMPT_DIR}/theme.json}"

declare -a _PROMPT_SEGMENTS=()
declare -A _PROMPT_COLORS=()
_PROMPT_SEPARATOR=" "
_PROMPT_MAX_CWD_DEPTH=3

_prompt_defaults() {
  _PROMPT_SEGMENTS=(exit_code user_host cwd git)
  _PROMPT_COLORS=([exit_ok]=32 [exit_fail]=31 [user_host]=2 [cwd]=34 [git]=35)
  _PROMPT_SEPARATOR=" "
  _PROMPT_MAX_CWD_DEPTH=3
}

_prompt_load_theme() {
  local dump
  if ! command -v python3 >/dev/null 2>&1 || [ ! -f "${_PROMPT_THEME}" ]; then
    _prompt_defaults
    return 0
  fi
  if ! dump="$(python3 - "${_PROMPT_THEME}" <<'PY'
import json
import shlex
import sys

with open(sys.argv[1], encoding="utf-8") as handle:
    data = json.load(handle)

segments = data.get("segments") or ["exit_code", "user_host", "cwd", "git"]
print("_PROMPT_SEGMENTS=(" + " ".join(shlex.quote(str(s)) for s in segments) + ")")
for key, value in (data.get("colors") or {}).items():
    print(f"_PROMPT_COLORS[{shlex.quote(str(key))}]={shlex.quote(str(value))}")
print(f"_PROMPT_SEPARATOR={shlex.quote(str(data.get('separator', ' ')))}")
print(f"_PROMPT_MAX_CWD_DEPTH={int(data.get('max_cwd_depth', 3))}")
PY
)"; then
    _prompt_defaults
    return 0
  fi
  # shellcheck disable=SC1090
  eval "${dump}"
}

_prompt_color() {
  local key="${1:?color key required}"
  if [ -n "${NO_COLOR:-}" ]; then
    return 0
  fi
  printf '\033[%sm' "${_PROMPT_COLORS[${key}]:-0}"
}

_prompt_reset() {
  if [ -n "${NO_COLOR:-}" ]; then
    return 0
  fi
  printf '\033[0m'
}

_prompt_render() {
  # shellcheck disable=SC2155
  local status=$?
  local out=""
  local name
  local chunk
  for name in "${_PROMPT_SEGMENTS[@]}"; do
    if ! declare -F "segment_${name}" >/dev/null 2>&1; then
      continue
    fi
    chunk="$(segment_${name} "${status}")"
    if [ -z "${chunk}" ]; then
      continue
    fi
    if [ -z "${out}" ]; then
      out="${chunk}"
    else
      out="${out}${_PROMPT_SEPARATOR}${chunk}"
    fi
  done
  PS1="${out}\$ "
}

_prompt_load_theme

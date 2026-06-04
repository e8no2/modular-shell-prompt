#!/usr/bin/env bash
# Built-in segments: exit code, user@host, and the trimmed cwd.

if [ -n "${_PROMPT_BUILTINS_LOADED:-}" ]; then
  return 0
fi
_PROMPT_BUILTINS_LOADED=1

segment_exit_code() {
  local status="${1:-0}"
  local color="exit_fail"
  if [ "${status}" -eq 0 ]; then
    color="exit_ok"
  fi
  printf '%s%s%s' "$(_prompt_color "${color}")" "${status}" "$(_prompt_reset)"
}

segment_user_host() {
  printf '%s%s@%s%s' \
    "$(_prompt_color user_host)" \
    "${USER:-user}" \
    "${HOSTNAME:-host}" \
    "$(_prompt_reset)"
}

segment_cwd() {
  local depth="${_PROMPT_MAX_CWD_DEPTH:-3}"
  local path="${PWD/#${HOME}/~}"
  local IFS='/'
  # shellcheck disable=SC2206
  local -a parts=(${path})
  local total=${#parts[@]}
  local start=0
  if [ "${total}" -gt "${depth}" ]; then
    start=$((total - depth))
  fi
  local out=""
  local part
  local i
  for ((i = start; i < total; i++)); do
    part="${parts[i]}"
    if [ -z "${part}" ]; then
      continue
    fi
    if [ -z "${out}" ]; then
      out="${part}"
    else
      out="${out}/${part}"
    fi
  done
  if [ "${start}" -gt 0 ]; then
    out=".../${out}"
  fi
  printf '%s%s%s' "$(_prompt_color cwd)" "${out}" "$(_prompt_reset)"
}

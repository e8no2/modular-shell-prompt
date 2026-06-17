#!/usr/bin/env bash
# Syntax, JSON, and render checks for the prompt.
set -u

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
failures=0

fail() {
  printf 'FAIL: %s\n' "$1"
  failures=$((failures + 1))
}

ok() {
  printf 'ok: %s\n' "$1"
}

for file in "${root}/.bashrc" "${root}/prompt/core.sh" \
  "${root}/prompt/git.sh" "${root}/prompt/builtins.sh" "${root}/tests/run.sh"; do
  name="${file#"${root}/"}"
  if bash -n "${file}"; then
    ok "syntax ${name}"
  else
    fail "syntax ${name}"
  fi
done

if command -v python3 >/dev/null 2>&1; then
  if python3 -c 'import json,sys; json.load(open(sys.argv[1], encoding="utf-8"))' \
    "${root}/prompt/theme.json"; then
    ok "theme.json parses"
  else
    fail "theme.json parses"
  fi
else
  printf 'skip: python3 missing, JSON check skipped\n'
fi

out="$(bash --noprofile --norc -c '
  set -u
  # shellcheck source=/dev/null
  . "$1/.bashrc"
  _prompt_render
  printf "%s" "${PS1}"
' _ "${root}" 2>/dev/null)"

if [ -n "${out}" ]; then
  ok "prompt renders"
else
  fail "prompt renders"
fi

if [ "${failures}" -ne 0 ]; then
  printf '%d check(s) failed\n' "${failures}"
  exit 1
fi
printf 'all checks passed\n'

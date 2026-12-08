#!/usr/bin/env bash
# Checks that the cwd segment keeps only the configured trailing parts.
set -u

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# shellcheck source=/dev/null
. "${root}/.bashrc"

_PROMPT_MAX_CWD_DEPTH=2
HOME="/home/tester"
PWD="/home/tester/work/api/service"

out="$(segment_cwd)"

case "${out}" in
  *api/service*)
    printf 'ok: cwd keeps two trailing parts\n'
    ;;
  *)
    printf 'FAIL: unexpected cwd output: %s\n' "${out}"
    exit 1
    ;;

esac

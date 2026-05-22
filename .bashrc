# shellcheck shell=bash
# Entry point for the modular prompt. Source this from ~/.bashrc.

if [ -n "${_PROMPT_ENTRY_LOADED:-}" ]; then
  return 0
fi
_PROMPT_ENTRY_LOADED=1

_prompt_root="${BASH_SOURCE[0]%/*}"
if [ "${_prompt_root}" = "${BASH_SOURCE[0]}" ]; then
  _prompt_root="."
fi

for _prompt_file in core git builtins; do
  # shellcheck source=/dev/null
  . "${_prompt_root}/prompt/${_prompt_file}.sh"
done
unset _prompt_file
unset _prompt_root

PS1='\$ '
PROMPT_COMMAND="_prompt_render${PROMPT_COMMAND:+; ${PROMPT_COMMAND}}"

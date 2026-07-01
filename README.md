# modular-shell-prompt

A modular bash prompt built from small segment functions. Segment order and
colors live in `prompt/theme.json`, so the layout is data, not code.

## Quick start

```sh
git clone https://github.com/e8no2/modular-shell-prompt.git ~/.config/modular-prompt
echo 'source ~/.config/modular-prompt/.bashrc' >> ~/.bashrc
exec bash
```

The prompt renders the last exit code, user@host, a trimmed cwd, and the git
branch:

```
0 tester@box ~/src/modular-prompt (main)
```

Fail a command and the leading number switches color while everything else
stays put:

```
$ false
1 tester@box ~/src/modular-prompt (main)
```

## How it works

`.bashrc` sources three files from `prompt/` and points `PROMPT_COMMAND` at
`_prompt_render`. That function walks the segment list, calls each
`segment_<name>` function with the captured status, and joins the non-empty
results with the configured separator.

`prompt/theme.json` holds the whole layout:

| key | meaning |
| --- | --- |
| `segments` | ordered list of segment names to render |
| `colors` | ANSI codes keyed by segment name |
| `separator` | text placed between segments |
| `max_cwd_depth` | trailing path parts kept by `cwd` |

Reload after editing without restarting the shell:

```sh
source ~/.config/modular-prompt/.bashrc
```

## Segments

- `exit_code` - the captured status, colored by success or failure.
- `user_host` - `user@host`, dimmed.
- `cwd` - trailing path components, `~` collapsed.
- `git` - branch name, plus `*` when the worktree is dirty.

Register your own by defining `segment_<name>` and adding the name to
`segments`. Unknown names are skipped at render time.

## Project layout

```
.bashrc              entry point and PROMPT_COMMAND hook
prompt/core.sh       registry, theme loader, render loop
prompt/git.sh        git branch segment
prompt/builtins.sh   exit code, user_host, cwd segments
prompt/theme.json    segment order and colors
tests/run.sh         syntax, JSON, and render checks
```

## Development & tests

```sh
bash tests/run.sh
```

The runner checks every shell file with `bash -n`, validates `theme.json` with
Python's stdlib, and renders the prompt in a subshell to confirm it produces
output.

## Limitations

Needs bash rather than plain POSIX sh because segments are functions and the
prompt rides on `PROMPT_COMMAND`. The git segment shells out to `git` and
prints nothing when git is missing or the directory is not a repo. Colors
degrade to plain text when `NO_COLOR` is set.

## License

MIT. See `LICENSE`.

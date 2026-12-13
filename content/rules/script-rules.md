# Script rules

When and how to write scripts. Read this before writing one, whether it sits
in a skill folder, `.rasa/local/hooks/`, or an Element's `bin/`. A skill the
agent re-interprets every run drifts; a script makes the mechanics the same
every time.

## The split

- **Script owns:** state changes, file placement, naming, archive policy,
  timestamps, generated formats, validation: anything with one right answer.
- **Agent owns:** synthesis, judgment, prose.
- **Agent routes:** when the script needs a choice, the agent asks the user and
  passes a flag. Scripts never prompt.

## When

- **Write one** when the same plumbing runs every invocation. If you'd
  otherwise write "every time, do X then Y", that's a script.
- **Don't** for pure judgment (brainstorming, writing, deciding) or for a
  one-off.

## Shape

- **Lives in the skill's folder** as `<skill>.sh`. Scaffold with
  `.rasa/bin/rasa new script <skill>`.
- **Bash by default**, `#!/usr/bin/env bash` and `set -euo pipefail`. Python
  when bash is genuinely clumsy (JSON, parsing, date math); say why in the
  header.
- **Subcommands, not flag soup.** `save.sh write <file>`, not `--action=write`.
- **Find the root by walking up to `.rasa/`.** Never `pwd`-relative.
- **Functions, not one long body.**

## Contract

- **Exit codes:** `0` ok, result on stdout · `1` operational error · `2` usage
  error · `3` refused (preconditions not met). Callers show stderr verbatim.
- **stdout is the result, stderr is diagnostics.** No "Starting…", no "Done!".
- **macOS and Linux.** Mind BSD vs GNU (`sed -i ''`, `date`, `stat`).
- **Changing a script's subcommands or exit codes is breaking.** Update its
  `SKILL.md` in the same change.
- **Test every path** (happy, each error, refusal) before relying on it.

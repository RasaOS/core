# Hook rules

When something must happen automatically. Read this before relying on anyone,
human or agent, to remember a step.

A **hook** is a script a runtime runs on an event: session start, before or
after a tool call, on stop, on commit. Hooks turn "please always…" into
"always".

## Where and how

- **Every hook is a script file:** core's in `.rasa/hooks/`, the project's in
  `.rasa/local/hooks/`. Scaffold with
  `.rasa/bin/rasa new hook <name> --event <Event>`. Runtime config files hold
  only a call to that script, never logic.
- **Register for every runtime.** `rasa new hook` and `rasa hooks install`
  write the same entry to Claude Code (`.claude/settings.json`) and Codex
  (`.codex/hooks.json`); both use the same event names and JSON shape. Claude
  Code's entry is `"$CLAUDE_PROJECT_DIR/<script>"`; Codex's is the plain
  project-relative path, because Codex runs hooks in the session's working
  directory and doesn't document shell expansion. Codex runs a project hook
  only after someone reviews and trusts it (`/hooks`).
- **Runtime-neutral gates go in git hooks.** A check that must hold no matter
  who commits (`rasa check` on pre-commit) is a git hook; every agent and
  human passes through it.
- **Core's hooks:** `session-start` (orients every session: identity,
  installed Elements, "read .rasa/BRAIN.md first") and `pre-commit`
  (`rasa check`). Install them with `.rasa/bin/rasa hooks install`.

## Rules

- **Fast and quiet.** A hook runs on every event. SessionStart output becomes
  model context in both runtimes: keep it to a few lines.
- **Never block on failure you didn't mean.** A broken SessionStart hook must
  exit 0 with no output. Only gates (pre-commit, a PreToolUse guard) exit
  non-zero on purpose, and say why on stderr.
- **Ask before installing.** Hooks change what runs on someone's machine.
  Offer `rasa hooks install`; don't run it silently.
- **Idempotent.** Installing twice changes nothing; `rasa hooks remove` undoes it.

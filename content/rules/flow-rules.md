# Flow rules

When and how to chain steps into a flow. Read this before writing a flow, or
when a task has an order that matters (audit before develop, approval before
deploy).

A **flow** is an ordered set of steps, usually skills, with a gate on each one.
It lives in a `FLOW.md`. A **run** is one pass through a flow: a stamped
record at `.rasa/local/runs/<flow>-<slug>.md`, whose log is its state.

## When

- **Make a flow** when the same multi-skill sequence recurs and its order or
  gates matter (`audit → plan → develop → test → review → merge → deploy`).
- **Don't** for a single skill, or a sequence whose order doesn't matter;
  that's a checklist in the skill.

## Shape

- **Where:** core and Elements install to `.rasa/flows/`; the project's own go
  in `.rasa/local/flows/<name>/FLOW.md`. Scaffold with
  `.rasa/bin/rasa new flow <name>`. Flow names are unique across all of them.
- **Steps** are `### <n>. <id>` headings under `## Steps`, with bullet fields:
  `skill`, `needs` (default: the previous step), `done when` (required),
  `evidence` (required by default), `approval` (`person` when a human must
  sign off), `optional`.
- **A step names a skill; it doesn't restate it.** The skill holds the how;
  the step holds the gate.
- **Parallel steps** share a prerequisite (`needs: scaffold` on both); either
  can close first.

## Running

- **Always through the CLI.** `rasa flow start <flow> <slug>`, then
  `rasa flow done <run> <step> --evidence "…"` after each step. Never edit a
  run's log by hand.
- **The CLI enforces:** prerequisites closed, evidence present when required,
  `--approved-by <person>` for approval steps, `--reason` for skips. Optional
  steps can be skipped; anything else only with `--override "<why>"`, which is
  logged. An override is a flag for review, not a shortcut.
- **Evidence is something checkable:** a path, a PR, a command's result line.
  Not "looks good".
- **Approval means a person actually approved.** An agent never fills
  `--approved-by` on its own say-so.
- **Resuming:** the session-start hook lists active runs and their next step;
  `rasa flow status` shows the same. Pick up where the log says, not where you
  remember.

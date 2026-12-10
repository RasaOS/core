# Function rules

When and how to make a function. Read this before automating anything a
person, a hook or a button should be able to trigger with no AI involved.

A **function** is a named, deterministic script with a declared contract
(`function.json` + `run`). The same runner calls it from the CLI, from hooks
(Claude Code, Codex, git) and from canvas buttons. The model never runs inside
it, and nothing it does depends on one.

## Function, script, skill, or flow?

- **Function:** standalone mechanics someone or something triggers directly
  (save work, export, sync a file, rebuild an index). No judgment.
- **Skill script:** mechanics that exist only to serve one skill's judgment.
  Lives in the skill's folder.
- **Skill:** needs judgment, synthesis or prose.
- **Flow:** an order between skills, with gates.

If a skill keeps telling the agent to "run X, then Y" with no decision
between, that's a function the skill should call.

## Shape

- **Where:** core and Elements install to `.rasa/functions/`; the project's own
  go in `.rasa/local/functions/<name>/`. Scaffold with
  `.rasa/bin/rasa new function <name>`.
- **`function.json`:** `name` (= folder), `description`, `label` (button text),
  `run` (script file), `args` (`string`, `int`, `bool`, `enum` + `values`;
  `required`, `default`), `timeout` (seconds), `triggers` (hook events),
  `gate`, `expose.canvas`.
- **`run`:** reads args from `RASA_ARG_<NAME>` (already validated) and, if it
  needs the hook event, JSON on stdin. Output on stdout, diagnostics on
  stderr, exit `0/1/2/3` (`script-rules.md`). Never prompts. Never calls a model.

## Calling

- **CLI:** `.rasa/bin/rasa fn run <name> k=v …` (`--json` for a machine
  result). An agent with a matching function uses it instead of redoing the
  steps by hand.
- **Hooks:** list events in `triggers` (`Stop`, `SessionStart`, `PreToolUse`,
  … or `git:pre-commit`, `git:post-commit`, `git:pre-push`, …), then run
  `.rasa/bin/rasa fn hooks`. It writes one wrapper per event and registers it
  for Claude Code, Codex and git. Ask before running it, as with any hook.
  A hook-triggered function that fails is logged and never blocks, unless it
  declares `"gate": true`.
- **Canvas:** set `expose.canvas: true`, then `.rasa/bin/rasa fn canvas <name>`
  prints the button (`intent: "fn:<name>"`) or the `html-embed` call
  `window.rasa.emit("fn:<name>", {args})`. Routing `fn:` actions to the runner
  without the model is the kernel side of canon proposal SA-037; until then
  the action reaches the AI turn as a canvas interaction.

## Rules

- **Arguments are data, never shell.** They arrive as environment variables
  and JSON. Never `eval` them or splice them into a command string.
- **Canvas exposure is opt-in per function.** A button can trigger only what
  says `expose.canvas: true`. Anything destructive stays unexposed or requires
  an explicit argument.
- **Fast when hooked.** A `Stop` or `PreToolUse` function runs on every turn
  or tool call.
- **Every run is logged** to `.rasa/log/functions.jsonl` (gitignored): time,
  source, args, exit, duration, the first 500 characters of output.

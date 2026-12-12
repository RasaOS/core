# BRAIN.md — how this RasaOS brain is built and grown

*(Managed by `rasa.core`; `/sync` updates it. Project rules go in `AGENTS.md`.)*

A RasaOS project is a brain: skills it can run, rules it follows, templates it
builds from, stamped records it keeps, and hooks that run without being asked.
Every agent here (Claude Code, Codex, or any loop that reads `AGENTS.md`)
grows it the same way.

## The one rule

**Before creating any structure, use the tool, not your judgment about
shape.** Skills, scripts, rules, templates, stamp models, records, hooks,
agents and new folders all go through:

```sh
.rasa/bin/rasa new skill <name> [--script]   # skill for every runtime (+ script stub)
.rasa/bin/rasa new script <skill>            # deterministic plumbing for a skill
.rasa/bin/rasa new rule <topic>              # .rasa/local/rules/<topic>-rules.md
.rasa/bin/rasa new stamp <model>             # a new kind of record
.rasa/bin/rasa new record <model> <name>     # a stamped document, filed by its model
.rasa/bin/rasa new hook <name> --event <E>   # automation, registered for every runtime
.rasa/bin/rasa new agent <name>              # a subagent definition
.rasa/bin/rasa new flow <name>               # an ordered set of skills with gates
.rasa/bin/rasa new function <name>           # deterministic automation, no AI: CLI, hooks, canvas buttons
.rasa/bin/rasa new corpus <name>             # a structured data store this brain uses (corpus.json)
.rasa/bin/rasa check                         # run after every change; must pass
```

Then fill every TODO, and run `check`.

## When to reach for which

| You notice… | Make |
|---|---|
| A procedure you'd repeat ("every time we X, do Y") | a **skill** (`/scaffold` walks you through it) |
| A step inside it with one right answer | a **script** in that skill |
| "From now on, always/never…" | a **rule**, via `/codify` |
| A document other skills or scripts need to read | a **stamp model** + **records** |
| Something that must happen without anyone remembering | a **hook** |
| A file shape you'll make more than twice | a **template** in `.rasa/local/templates/` |
| A sequence of skills whose order or gates matter | a **flow** (`/flow` runs it) |
| Mechanics a person, hook or button should trigger with no AI | a **function** (`rasa fn run`) |
| Data that's large, tabular, growing, separately sourced or shared | a **corpus** (`corpus-rules.md`) |

Proactively offer these. When a conversation produces a repeatable procedure,
a standing rule, or a record worth keeping, say so and propose the artifact.
Don't create it silently.

## Read before you build

- `.rasa/rules/structure-rules.md` — where everything lives; who owns it.
- `.rasa/rules/authoring-rules.md` — the lifecycle: scaffold → split → stamp → automate → check → record.
- `.rasa/rules/script-rules.md` · `stamp-rules.md` · `hook-rules.md` · `flow-rules.md` · `function-rules.md` · `corpus-rules.md` · `output-rules.md`.

## Flows

A flow chains skills with a gate on each step. `rasa flow list` shows them;
`/flow <name>` runs one. If the session-start context lists an **ACTIVE FLOW
RUN**, resume it before starting anything else in that area. Close each step
with `.rasa/bin/rasa flow done <run> <step> --evidence "…"`.

## Functions

Deterministic automations with no AI involved: `rasa fn list`. When one does
what you're about to do by hand, run it (`.rasa/bin/rasa fn run <name>`).
Core's `snapshot` saves the working tree to a git ref without touching it.
Once `rasa fn hooks` has been run, it saves after every agent turn.

## Corpora

A brain is what it knows how to do. A corpus is the data it works on. Keep the
two apart: rules, framework and vocabulary stay in the brain, and large,
tabular, growing or shared material goes in a corpus (`corpus-rules.md`). Run
`rasa corpus list` to see them and `rasa corpus path <name> <store>` to find
the data. Cite entries as `corpus:<name>/<entry-id>`.

## What's here

- `.rasa/rasa.lock.json` — installed Elements and their pins. `/sync` pulls
  updates; `/promote` sends improvements upstream.
- `.rasa/identity/` + `.rasa/deployment.md` — who this is. `/whoami`.
- `.rasa/hooks/` — `session-start` and `pre-commit`. If `rasa check` warns
  they're missing, offer `.rasa/bin/rasa hooks install`.

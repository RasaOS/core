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

Proactively offer these. When a conversation produces a repeatable procedure,
a standing rule, or a record worth keeping, say so and propose the artifact.
Don't create it silently.

## Read before you build

- `.rasa/rules/structure-rules.md` — where everything lives; who owns it.
- `.rasa/rules/authoring-rules.md` — the lifecycle: scaffold → split → stamp → automate → check → record.
- `.rasa/rules/script-rules.md` · `stamp-rules.md` · `hook-rules.md` · `output-rules.md`.

## What's here

- `.rasa/rasa.lock.json` — installed Elements and their pins. `/sync` pulls
  updates; `/promote` sends improvements upstream.
- `.rasa/identity/` + `.rasa/deployment.md` — who this is. `/whoami`.
- `.rasa/hooks/` — `session-start` and `pre-commit`. If `rasa check` warns
  they're missing, offer `.rasa/bin/rasa hooks install`.

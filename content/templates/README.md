# templates/

The skeletons every brain artifact starts from. `rasa new <kind>` copies the
right one, fills the name, and puts it where it belongs. Don't copy by hand,
and don't freehand the shape.

| Template | `rasa new …` | Lands at (project) | Lands at (Element repo) |
|---|---|---|---|
| `SKILL.md.template` | `skill <name>` | `.agents/skills/<name>/` + `.claude/skills/<name>/` | `content/skills/<name>/` |
| `script.sh.template` | `script <skill>` / `skill --script` | next to the skill's `SKILL.md` | same |
| `rule.md.template` | `rule <topic>` | `.rasa/local/rules/<topic>-rules.md` | `content/rules/` |
| `agent.md.template` | `agent <name>` | `.claude/agents/<name>.md` | `content/agents/` |
| `stamp.json.template` | `stamp <model>` | `.rasa/local/stamps/<model>.json` | `content/stamps/` |
| `record.md.template` | `record <model> <name>` | the model's `location` | — |
| `FLOW.md.template` | `flow <name>` | `.rasa/local/flows/<name>/FLOW.md` | `content/flows/<name>/` |
| `function.json.template` + `function-run.template` | `function <name>` | `.rasa/local/functions/<name>/` | `content/functions/<name>/` |
| `corpus.json.template` | `corpus <name>` | `.rasa/local/corpora/<name>/` | — (declares in `rasa.corpora`) |
| `hook.sh.template` | `hook <name> --event <E>` | `.rasa/local/hooks/<name>` + registered | `content/hooks/` |

A project or Element can override any template by putting a file with the same
name in `.rasa/local/templates/` (project) or `content/templates/` (Element).

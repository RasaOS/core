# Structure rules

Where everything in a RasaOS brain lives. Read this before creating any file
or folder that isn't plain project source. Everything has exactly one home;
if you can't name the home, the thing isn't designed yet.

## Two owners, never mixed

- **Substrate (managed by installed Elements):** `.rasa/rules/`,
  `.rasa/templates/`, `.rasa/stamps/`, `.rasa/hooks/`, `.rasa/flows/`, `.rasa/functions/`, `.rasa/bin/`,
  `.rasa/identity/`, `.rasa/kit/`, `.rasa/corpora/`, `.rasa/rasa.lock.json`, and the skills
  Elements install. Don't hand-edit; `/sync` updates them. A local change you
  mean to keep is recorded as an override (`/sync` offers it); one that should
  go upstream goes through `/promote`.
- **Project (yours):** `AGENTS.md`, `CLAUDE.md`, `.rasa/deployment.md`,
  everything under `.rasa/local/`, `corpora/` (write stores), project skills, and records. No install
  ever overwrites these.

## The map

| Thing | Project home | Element-repo home |
|---|---|---|
| Skill | `.agents/skills/<name>/` + identical `.claude/skills/<name>/` | `content/skills/<name>/` |
| Skill's script | `<skill dir>/<name>.sh` | same |
| Skill's templates / references | `<skill dir>/templates/`, `<skill dir>/references/` | same |
| Rule | `.rasa/local/rules/<topic>-rules.md` | `content/rules/` |
| Template | `.rasa/local/templates/` (same name overrides core's) | `content/templates/` |
| Stamp model | `.rasa/local/stamps/<model>.json` | `content/stamps/` |
| Record (stamped doc) | where its model's `location` says, e.g. `docs/decisions/` | — |
| Hook script | `.rasa/local/hooks/<name>` | `content/hooks/` |
| Subagent | `.claude/agents/<name>.md` | `content/agents/` |
| Flow | `.rasa/local/flows/<name>/FLOW.md` | `content/flows/<name>/FLOW.md` |
| Flow run | `.rasa/local/runs/<flow>-<slug>.md` (written by `rasa flow` only) | — |
| Function | `.rasa/local/functions/<name>/` (`function.json` + `run`) | `content/functions/<name>/` |
| Function run log | `.rasa/log/functions.jsonl` (gitignored, written by `rasa fn` only) | — |
| Corpus (project-local) | `.rasa/local/corpora/<name>/corpus.json` + its data | — (a brain declares use in `rasa.corpora`; data ships as `rasa.corpus.<name>`) |
| Corpus (installed) | read stores `.rasa/corpora/<name>/`, write stores `corpora/<name>/` | `corpus.json` + data at the corpus repo root |
| Project contract | `AGENTS.md` (all agents), `CLAUDE.md` (imports it) | `CLAUDE.md` / `AGENTS.md` at repo root |

## Folder rules

- **One concern per folder.** A folder holds one kind of thing. When a folder
  starts holding two kinds, split it before adding the next file.
- **A skill is a folder, not a file.** `SKILL.md` plus whatever it needs:
  its script, `templates/`, `references/`. Nothing a skill needs lives outside
  its folder.
- **Names are kebab-case and match.** The folder name equals the frontmatter
  `name`; the script is `<name>.sh`; a record's filename equals its `name`.
- **Records go where their model says.** Don't invent `notes/`, `misc/` or
  `tmp/` homes; if no model fits, make one (`rasa new stamp`).
- **Every skill exists for every runtime.** `.agents/skills/` is the source
  for project skills; `.claude/skills/` is the copy (`rasa mirror`).

## Creating anything

Use `.rasa/bin/rasa new <kind> …`. It picks the home, applies the template,
and (in an Element repo) registers the file in `rasa.json`. Then fill every
TODO and run `.rasa/bin/rasa check`. See `authoring-rules.md`.

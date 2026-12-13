# RasaOS · Core

**Canonical name:** `rasa.core`
**Repo / folder:** `core`
**Kind:** `core` (canon Spec §6 — singleton)
**Contract:** Element Contract v1.4.0 (canon SA-036)
**Version:** 0.5.0

## What this Element is

The singleton foundation every RasaOS Element stands on, and the one place
the **universal brain layer** lives (canon SA-036). Every RasaOS project, of
any kind and for any agent runtime, gets from `rasa.core`:

- **`/sync`**: pull upstream changes for every installed Element.
- **`/promote`**: send a local improvement back to the Element that owns it, as a PR.
- **`/whoami`**: the project's identity, composed from its primary Element and deployment layer.
- **`bin/init`**: the reference installer. Any Element can copy it byte-for-byte.
- **`.rasa/`**: runtime-neutral substrate state.
- **`AGENTS.md`**: the session contract shared by Claude Code, Codex and any
  agent that reads `AGENTS.md`.

`rasa.core` is one of two canon singletons (with `rasa.kernel`); the name has
no `.identifier` suffix (Spec §3 exception). It depends on nothing.

## How the brain grows (v0.3.0)

Every agent in every RasaOS project grows the brain the same way. Three
mechanisms make sure it actually happens:

1. **It is always told.** `AGENTS.md` says "read `.rasa/BRAIN.md` before
   creating structure". `CLAUDE.md` imports both files. The `session-start`
   hook repeats it into the context of every Claude Code and Codex session.
2. **It has a tool, not a description.** `.rasa/bin/rasa new
   skill|script|rule|agent|stamp|record|hook` picks the folder, applies the
   template, writes both runtime copies, and in an Element repo registers the
   file in `rasa.json`.
3. **It gets checked.** `.rasa/bin/rasa check` validates skills, rules,
   agents, hooks, stamp models and every record against its model. The git
   `pre-commit` hook runs it for every committer.

| Piece | Installed at | What it is |
|---|---|---|
| `BRAIN.md` | `.rasa/BRAIN.md` | the map: when to make a skill / script / rule / stamp / hook / template |
| `bin/rasa` | `.rasa/bin/rasa` | `new`, `check`, `mirror`, `hooks install/list/remove`, `status` |
| `rules/` | `.rasa/rules/` | structure, authoring, script, stamp, hook, output |
| `templates/` | `.rasa/templates/` | SKILL, script, rule, agent, stamp model, record, hook |
| `stamps/` | `.rasa/stamps/` | `decision`, `handoff` record models |
| `hooks/` | `.rasa/hooks/` | `session-start` (Claude Code + Codex), `pre-commit` (git) |
| `/scaffold` | skill | asks the design questions, runs `rasa new`, fills it, checks it |
| `/codify` | skill | a conversation's decision → a rule every runtime reads (+ a script or hook if it's mechanical) |

Hooks are installed on request (`.rasa/bin/rasa hooks install`), never by
`bin/init`, because they change what runs on someone's machine. Until they
are installed, `rasa check` warns. Codex asks you to trust a project hook
once (`/hooks`).

## Flows (v0.4.0)

A **flow** is an ordered set of steps, usually skills, with a gate on each:
`audit → plan → develop → test → review → merge → deploy`. It's a `FLOW.md`
(steps as `### <n>. <id>` headings with `skill`, `needs`, `done when`,
`evidence`, `approval`, `optional`).

- **Make one:** `.rasa/bin/rasa new flow <name>`.
- **Call or load it:** `/flow <name>`, `rasa flow list`, `rasa flow show <name>`.
- **Enforced by `rasa flow done <run> <step> --evidence "…"`.** It refuses a
  step whose prerequisites aren't closed, a step without evidence, and an
  approval step without `--approved-by <person>`. Overrides are allowed, but
  each one is written to the log.
- **Run state:** each run is a stamped record at
  `.rasa/local/runs/<flow>-<slug>.md`, and its log is the state. The
  session-start hook shows every active run and its next step, so a new
  session resumes instead of starting over.
- **Validated by `rasa check`:** unique step ids, prerequisites that point to
  earlier steps, installed skills, no TODO gates, valid run records.

The model matches galt's crew requests (stage list + gates + event log), but
flows are data that a person writes, not stages fixed in code. Core ships
`grow-skill`. Elements ship their own under `content/flows/`, installed to
`.rasa/flows/<repo>/`.

## Functions (v0.5.0)

A **function** is a named, deterministic script, with no AI involved:
`function.json` (its contract) + `run`. It's for anything a person, a hook or a
button should trigger directly: save work, export, sync, rebuild.

| Caller | How |
|---|---|
| CLI / agent | `.rasa/bin/rasa fn run <name> k=v` (`--json` for a machine result) |
| Hooks | `"triggers": ["Stop", "git:post-commit", …]`, then `rasa fn hooks` (Claude Code, Codex, git). A failure is logged and never blocks, unless the function sets `"gate": true` |
| Canvas | `"expose": {"canvas": true}`, then `rasa fn canvas <name>` prints a `button-row` button (`intent: "fn:<name>"`) or an `html-embed` `window.rasa.emit("fn:<name>", …)` |
| Kernel / API | `rasa fn run <name> --stdin --json --source canvas`: stdin `{"args": …}`, stdout `{ok, exit, stdout, stderr, ms}` |

- **Arguments** are typed and validated before the script runs (`string`,
  `int`, `bool`, `enum`), and arrive as `RASA_ARG_<NAME>` plus JSON on stdin.
  They never pass through a shell.
- **Every run is logged** to `.rasa/log/functions.jsonl` (gitignored), with a
  per-function timeout.
- **Core ships `snapshot`:** it saves the whole working tree, untracked files
  included, to `refs/rasa/snapshots/<stamp>` without touching the tree, index
  or branch. It is triggered on `Stop`, so work is saved after every agent
  turn.

> The canvas path needs the kernel to send `fn:` actions to this runner
> without the model (canon proposal SA-037). Until then a `fn:` button reaches
> the AI turn as an ordinary canvas interaction.

## What an install lays down

```
<project>/
├── AGENTS.md                       runtime-neutral contract (seeded once, project-owned)
├── CLAUDE.md                       "@AGENTS.md" + Claude-only lines (seeded once, project-owned)
├── .claude/skills/{sync,promote,whoami}/   Claude Code reads these
├── .agents/skills/{sync,promote,whoami}/   Codex + AGENTS.md agents read these (identical)
└── .rasa/
    ├── rasa.lock.json              every installed Element: pin, repo, overrides (Spec §10)
    ├── deployment.md               what this project is, for whom (project-owned)
    ├── identity/<element>.md       per-Element identity, regenerated every install
    ├── kit/<repo>/                 pinned upstream clone per Element (gitignored)
    └── .gitignore                  kit/
```

### How the pieces fit

- **Lockfile.** `.rasa/rasa.lock.json` has one `elements[]` entry per
  installed Element. Each install **upserts** its own entry and never touches
  the others. Recorded overrides survive reinstalls, and `bin/init` won't
  overwrite an overridden file (or its `.agents/` twin).
- **Identity by role.** The tenant, or failing that the domain, speaks for
  the project. Modules and `rasa.core` are listed as capabilities and never
  claim to be the project.
- **Every runtime.** Skills are written once in the shared `SKILL.md` format
  (`name` + `description` frontmatter) and installed to both
  `.claude/skills/` and `.agents/skills/`.
- **Migration.** Older installers wrote `.claude/rasa.lock.json`,
  `.claude/rasa-identity.md`, `.claude/rasa-deployment.md` and `kit/<repo>/`.
  `bin/init` folds these into `.rasa/`. It deletes nothing the project wrote:
  a filled deployment file is moved, and a `kit/` clone is moved only if its
  origin matches a lockfile entry.

## Install

```sh
/path/to/core/bin/init [target-dir]
```

## Layout of this repo

```
core/
├── rasa.json · VERSION · README.md · CLAUDE.md · CHANGELOG.md · LICENSE
├── bin/init                 reference installer (SA-036 SC-006)
├── bin/check-manifest       every tracked content/ + seed/ file is registered
├── content/BRAIN.md · content/bin/rasa
├── content/skills/{sync,promote,whoami,scaffold,codify,flow}/SKILL.md
├── content/flows/grow-skill/FLOW.md
├── content/functions/snapshot/{function.json,run}
├── content/rules/           structure · authoring · script · stamp · hook · flow · function · output
├── content/templates/       the skeletons `rasa new` copies
├── content/stamps/          decision · handoff · flow-run
├── content/hooks/           session-start · pre-commit
├── content/agents/          reserved (empty)
└── seed/{AGENTS.md,CLAUDE.md,deployment.md}.template
```

## Next: Phase 2, the universal rules and skills

The remaining universal layer still ships inside the templates
(`domain-core`, `module-core`) and `rasa.domain.code`. It moves here together,
because the pieces depend on each other:

- skills `handoff`, `resume`, `onboard`, `update-docs` (`codify` and
  `new-skill` → `/scaffold` landed in 0.3.0, as did the authoring and output
  rules, the templates, and `rasa check`, which replaces `bin/check-shape`)
- `contract-rules`
- from `domain-code`, after a per-file read: `craft-rules`, `stamps`,
  `vocabulary`, `output-styles`, `autonomy-rules`, `secrets-rules`, and skills
  such as `save`, `audit`, `lessons`, `decision`

After that, the templates drop their copies of `sync`, `promote` and `whoami`
and declare:

```json
"requires": { "elements": [ { "name": "rasa.core", "version": ">=0.2.0" } ] }
```

Under SA-036 SC-001, no other Element may ship a skill whose name collides with
a core skill.

## See also

- Canon `tasks/done/SA-036-core-owns-the-brain-layer.md`: the amendment.
- Canon Spec §6 (the `core` kind) and §10 (lockfile).
- `RasaOS/rasa-tenant` `docs/audits/2026-12-09-rasa-core/`: the audit that led here.

## License

Apache 2.0.

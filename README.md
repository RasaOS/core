# RasaOS · Core

**Canonical name:** `rasa.core`
**Repo / folder:** `core`
**Kind:** `core` (canon Spec §6 — singleton)
**Contract:** Element Contract v1.4.0 (canon SA-036)
**Version:** 0.2.0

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
├── content/skills/{sync,promote,whoami}/SKILL.md
├── content/rules/           Phase 2 (empty)
├── content/agents/          Phase 2 (empty)
└── seed/{AGENTS.md,CLAUDE.md,deployment.md}.template
```

## Next: Phase 2, the universal rules and skills

The remaining universal layer still ships inside the templates
(`domain-core`, `module-core`) and `rasa.domain.code`. It moves here together,
because the pieces depend on each other:

- skills `handoff`, `resume`, `codify`, `onboard`, `new-skill`, `update-docs`
- rules `output-rules`, `authoring-rules`, `contract-rules`, plus the
  `SKILL.md` template and `bin/check-shape` that `new-skill` relies on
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

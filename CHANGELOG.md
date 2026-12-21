# CHANGELOG — `rasa.core`

Reverse-chronological. Each entry is a version bump.

---

## 0.7.0 — 2026-12-20

### Convergence on core: more universal content, `rasa check` CV rules, `rasa adopt`

- **Universal skills and a rule move in.** `/handoff`, `/resume`, `/onboard` and
  `/update-docs`, and `content/rules/contract-rules.md`, are now core's —
  byte-identical to the copies in `domain-core` and `module-core`, so those
  Elements can drop theirs. All are registered in `rasa.json`.
- **`rasa check` convergence rules (Element mode, core exempt).** Stable ids:
  CV-001 a skill core also ships (error), CV-002 `bin/init` ≠ core's (error),
  CV-003 `requires.elements` lacks `rasa.core` (warn), CV-004 `contract_version`
  < 1.4.0 (error), CV-005 legacy seed files (warn). CV-001/002 compare against the
  pinned core clone in `.rasa/kit/`. Table in `structure-rules.md`.
- **Fix: flows in an Element resolve core's skills.** `installed_skills()` in
  Element mode now includes skills from the pinned kit clones, so a fork's flow
  citing `/codify` no longer fails "isn't installed".
- **`rasa adopt [--apply] [--bump minor|major|none] [--nature brain|code]`.**
  Dry run by default. Fixes only what is deterministic: deletes a copied core
  skill only when it is core's own or an unedited copy of a known template
  release (`KNOWN_TEMPLATE_COPIES`: hashes of every tag of domain-core,
  module-core and tenant-core), unregisters it and stages the deletion with
  `git rm`; deletes the two legacy seeds the same way; replaces
  `bin/init`, adds `rasa.core` to `requires`, adds the empty `rasa.corpora` slot,
  sets `nature` (behind `--nature`), bumps the version. Skill deletions are
  refused when the pinned core is older than 0.7.0. Fork edits and the
  contract version are reported as manual. Never commits, tags
  or pushes; ends by running `rasa check`. Smoke test: `test/adopt-smoke.sh`.
- **Handoff pointer moves to `.rasa/local/HANDOFF.md`** (SA-036 SC-002: substrate
  state lives in `.rasa/`, not a runtime folder). `/handoff` writes it there;
  `/resume` reads it there and reads a leftover `.claude/HANDOFF.md` once as a
  fallback. These two skills no longer match `domain-core`/`module-core`'s copies,
  which `rasa adopt` still removes (their hashes are in the known-template table).
- **Known follow-up.** `rasa adopt` removes only colliding skills and the two legacy
  seeds. The templates' copies of `authoring-rules.md`, `output-rules.md` and their
  `*.template` files are not checked or removed yet; no CV check covers them.
- README and `CLAUDE.md` version lag fixed. `contract_version` stays 1.4.0.

---

## 0.6.0 — 2026-12-11

### Corpora and `nature` (canon SA-038)

A brain is what it knows how to do; a corpus is the data it works on. Every
tenant, domain, role and module is corpus-ready, and core gives them one way to
set a corpus up, find its data and cite it.

- **`rasa new corpus <name>`.** In a project: a project-local corpus at
  `.rasa/local/corpora/<name>/` (`corpus.json` + `entries/`). In a brain Element:
  declares the use in `rasa.corpora` (the data ships as `rasa.corpus.<name>`).
  Refused in a corpus or code Element.
- **`rasa corpus list | show <name> | path <name> [<store>]`.** Lists installed
  and project-local corpora, plus any an installed brain declares but the
  project lacks. `path` gives a store's location (`env:<NAME>` for an external
  database), so no skill hard-codes it.
- **`bin/init` installs corpus Elements (CO-004).** `read` stores go to
  `.rasa/corpora/<name>/` (gitignored, replaced on each install); `write` stores
  are seeded once into `corpora/<name>/`, and a reinstall keeps your edits.
  External stores are never copied: init reports whether the named secret is set.
  The lockfile entry records `nature`.
- **`rasa check`.**
  - In an Element: `nature` must match `kind`; a missing `nature` is a warning
    and a mismatch is an error.
  - The tenant, domain, role and module kinds need a `rasa.corpora` slot
    (warning if absent) with no TODO purposes.
  - A corpus needs a valid `corpus.json` whose `read` store paths exist.
  - In a project: every corpus validates, and a corpus a brain uses but that is
    missing is a warning. The `corpus.json` rules mirror `RasaOS/schema`
    `rasa.corpus.v1.json`, without depending on jsonschema.
- **`rasa status`** (session start) names the corpora and any missing ones.
- New `corpus-rules.md` (inline or corpus, shapes, using one, making one) and
  `corpus.json.template`. BRAIN.md, structure-rules and the templates README
  are updated.
- `rasa.json`: `"nature": "brain"`.

Tested by hand end to end: a fake `rasa.corpus.proverbs` with files, sqlite,
write and postgres stores, plus a fake domain declaring two corpora, installed
into a fresh project. Results: correct homes, gitignore, path resolution and
missing-corpus warning; a write store survived a reinstall; Element-mode
nature/slot/TODO checks fire; core's own `rasa check` is clean.

## 0.5.0 — 2026-12-09

### Functions: deterministic automations with no AI, for CLI, hooks and canvas

- **`function.json` + `run`** in `.rasa/local/functions/<name>/` (Elements:
  `content/functions/` → `.rasa/functions/<repo>/`). `function.json` holds
  `name`, `description`, `label`, `run`, typed `args` (`string`, `int`, `bool`,
  `enum`), `timeout`, `triggers`, `gate`, `expose.canvas`.
  `rasa new function <name>` scaffolds it.
- **`rasa fn list | show | run | trigger | hooks | canvas`.**
  - `run` validates args, then executes with `RASA_ARG_*` + JSON stdin and a
    timeout, and logs to `.rasa/log/functions.jsonl` (gitignored).
    `--json` / `--stdin` is the machine contract for the kernel and other
    callers.
  - `trigger <Event>` runs every function for that event. Only `gate`
    functions can block.
  - `hooks` writes one wrapper per event, registers it for Claude Code, Codex
    or git, and removes stale ones. It never removes core's pre-commit hook.
  - `canvas` prints the `fn:<name>` button and `html-embed` snippet, and
    refuses functions not exposed to canvas.
- Core's `pre-commit` hook now also runs `rasa fn trigger git:pre-commit`.
- **`snapshot`** (core function): the working tree, untracked files included,
  saved to `refs/rasa/snapshots/<stamp>` through a private index. Skips when
  unchanged, adds a suffix when two land in the same second, prunes to `keep`,
  and is triggered on `Stop`.
- `function-rules.md`; templates `function.json.template` and
  `function-run.template`; `rasa check` validates functions and duplicates;
  `rasa status` lists them.
- Verified in scratch repos:
  - `snapshot`: save, unchanged, same-second, prune, list; tree, index and
    branch left untouched.
  - Arg refusals: bad enum, unknown arg, bad int.
  - The JSON stdin/stdout contract.
  - Canvas exposure refusal; a TODO template flagged.
  - Hooks: `post-commit` and `Stop` (through Claude's command form) firing
    functions; a `gate` function blocking a commit while a clean one passes.
  - Timeout kill; stale-wrapper removal that keeps core's pre-commit hook.

## 0.4.0 — 2026-12-09

### Flows: ordered, gated sequences of skills

- **`FLOW.md`**: steps are `### <n>. <id>` headings with `skill`, `needs`
  (default: the previous step), `done when`, `evidence`
  (`required`/`optional`), `approval` (`none`/`person`), `optional`. New
  template `FLOW.md.template`; `rasa new flow <name>`.
- **`rasa flow`** `list | show | start | status | done | skip | abandon`. A run
  is a `flow-run` stamped record at `.rasa/local/runs/<flow>-<slug>.md`; its
  log table is the state.
  - `done` refuses (exit 3) when a prerequisite isn't closed, required
    evidence is missing, or an approval step lacks `--approved-by`.
  - `skip` is allowed for optional steps; any other step needs `--override`,
    and every override is logged.
- **`rasa check`** validates flows (name = folder, description, unique ids,
  prerequisites that point to earlier steps, installed skills, no TODO gates)
  and reports a flow defined twice.
- **`rasa status` / session-start** list the available flows and every active
  run with its next step.
- **`/flow`** skill (run, resume, list); **`flow-rules.md`**; **`flow-run`**
  stamp model; core flow **`grow-skill`** (design → scaffold → script → check
  → record). Element flows install to `.rasa/flows/<repo>/`.
- Verified in scratch projects:
  - a full `grow-skill` run, including out-of-order and missing-evidence
    refusals, parallel next steps, skip rules and completion;
  - an approval step refused without `--approved-by`, and an override logged;
  - an invalid flow caught by `check` and refused by `start`;
  - the session-start line showing the active run.

## 0.3.0 — 2026-12-09

### The authoring layer: how any agent grows a RasaOS brain

- **`rasa` CLI** (`content/bin/rasa` → `.rasa/bin/rasa`). `new
  skill|script|rule|agent|stamp|record|hook` scaffolds from a template into the
  right home: project skills go to both `.agents/skills/` and `.claude/skills/`;
  project-owned rules, stamps, templates and hooks go under `.rasa/local/`. In
  an Element repo it writes under `content/` and registers the entry in
  `rasa.json`, putting rules, stamps and hooks in a per-Element subfolder so
  two Elements can't overwrite each other. Other commands:
  - `check`: skills, both runtime copies in sync, rules, agents, hooks, stamp
    models, every record against its model; also `bin/check-manifest` in an
    Element repo.
  - `mirror`: copies `.agents/skills/` → `.claude/skills/`; refuses if the
    `.claude/` copy is newer.
  - `hooks install|list|remove`: Claude Code `.claude/settings.json`, Codex
    `.codex/hooks.json`, git `pre-commit`; idempotent.
  - `status`: the session orientation.
- **Rules** (→ `.rasa/rules/`): `structure` (where everything lives, who owns
  it), `authoring` (scaffold → split → stamp → automate → check → record),
  `script`, `stamp`, `hook`, `output`.
- **Templates** (→ `.rasa/templates/`): SKILL, script, rule, agent, stamp
  model, record, hook. A same-named file in `.rasa/local/templates/` overrides
  one. Literal `TODO-kebab-case-name` placeholders from older Element templates
  are also filled in.
- **Stamp models** (→ `.rasa/stamps/`): `decision`, `handoff`. JSON fields with
  types `string`, `date`, `enum`, `list` and `bool`.
- **Hooks** (→ `.rasa/hooks/`): `session-start` (Claude Code + Codex, prints
  `rasa status`) and `pre-commit` (`rasa check`). Installed only on request.
- **`.rasa/BRAIN.md`**: the always-read map. `AGENTS.md` seed points to it;
  `CLAUDE.md` seed imports it.
- **Skills:** `/scaffold` (supersedes the templates' `new-skill`) and `/codify`
  (now targets `AGENTS.md` / `.rasa/local/rules/` and offers a script or hook
  for mechanical rules).
- **`rasa check` judges only what the project owns.** It shape-checks project
  skills (`.agents/skills/`) and project rules (`.rasa/local/rules/`). Skills
  shipped by an installed Element, which the check finds through its kit
  clone, belong to that Element's own release gate. Skills that exist only in
  `.claude/skills/` (from an Element whose installer predates 0.2) get one
  summary warning. Without this, a project using `domain-code` failed the
  check with 280 errors and its pre-commit hook would have blocked every
  commit.
- Verified in scratch projects and a scratch `module-core` copy:
  - every `rasa new` kind, plus the refusals (exit 3) and usage errors (exit 2);
  - the check failing on TODO skills, unfilled records and copy drift;
  - mirror, and its refusal when the `.claude/` copy is newer;
  - hook install run twice, then removal; the Claude hook run through a shell
    with `CLAUDE_PROJECT_DIR`, the Codex hook as a plain path;
  - a commit with a bad record blocked by `pre-commit`, a clean one allowed;
  - Element-mode registration.
  - `rasa check` + `check-manifest` + schema validate pass on core itself.

## 0.2.0 — 2026-12-09

### Core owns the universal brain layer (canon SA-036)

- **Multi-Element lockfile.** `bin/init` upserts this Element's entry in
  `.rasa/rasa.lock.json` (Spec §10 `elements[]`, `lock_version: 2`) and never
  replaces another's. Before this, every install overwrote a single-entry
  `.claude/rasa.lock.json`, so `/sync` saw only the last Element installed.
- **`.rasa/` substrate state:** lockfile, `kit/<repo>/` (gitignored, named by
  repo rather than checkout folder), `identity/<element>.md`, `deployment.md`.
- **Identity by role.** One identity file per Element, generated for every
  lockfile entry with a kit clone. `/whoami` speaks from the tenant, or else
  the domain. Modules and core never claim to be the project. Before this,
  the last install owned `.claude/rasa-identity.md`.
- **Every agent runtime.** Skills install to `.claude/skills/` and
  `.agents/skills/`. New `AGENTS.md` seed (runtime-neutral contract). The
  `CLAUDE.md` seed now imports `@AGENTS.md`.
- **Overrides are honored on reinstall.** `bin/init` skips overridden files,
  including the `.agents/` copy of an overridden skill.
- **Migration** from pre-SA-036 installs: legacy lockfile folded in; legacy
  identity removed; filled deployment file moved (unfilled re-seeds dropped);
  `kit/<repo>/` clones moved only when their origin matches a lockfile entry.
- `/sync`, `/promote`, `/whoami` rewritten to iterate the lockfile, map files
  to their owning Element, and report skill-name collisions. The dangling
  `contract-rules.md` reference was removed.
- `seed/rasa.lock.json.template` removed; `seed/rasa-deployment.md.template` →
  `seed/deployment.md.template`. `contract_version` 1.3.0 → 1.4.0.
- Verified: `bin/check-manifest` OK (9 files); schema `bin/validate` OK;
  fresh install, legacy migration (domain-core + module-core old installers),
  idempotent rerun and override preservation, each run against a scratch project.

## 0.1.2 — 2026-07-09

### Element identity layer (canon SA-025)

- Added `rasa.identity` ("the RasaOS L1 shared foundation every Element depends on"); `bin/init` generates `.claude/rasa-identity.md` from it every install + stamps project-owned `.claude/rasa-deployment.md`; ships `/whoami`; CLAUDE.md "Who you are" header.

## 0.1.1 — 2026-07-09

### Added generic `/sync` + `/promote` + `/kit`-aware `bin/init` (canon SA-024)

- `bin/init` now clones the Element source into `<project>/kit/<element>/`; `/sync` smart-pulls upstream, `/promote` smart-pushes local edits back upstream (both directory-mirror → installed into consumers).

## 0.1.0 — 2026-05-24 — Phase 1 shell (canon-shaped, content empty)

Initial commit. Closes the longest-running Tier 1 dependency hole
in the substrate (`rasa.core` had been a README-only stub since
the workspace was scaffolded).

### Origin

User direction during 2026-05-24 workspace-dogfood session, in
response to the macro-level gaps audit: "Author rasa.core Element
(Tier 1 — biggest dependency hole)."

`rasa.core` is one of two canon singletons (the other is
`rasa.kernel`), per Spec §6: "Exactly one — `core` (dotted name
`rasa.core`). The shared bones every domain and orchestrator
depends on. Vocabulary, output styles, stamp definitions, common
rules. First-party-only." Spec §3's name regex has the
singleton exception clause for `rasa.core` / `rasa.kernel`.

### Phase 1 vs Phase 2

This release (v0.1.0) is **Phase 1** — the canon-required-files
shell so the Element exists, is discoverable, and validates against
`bin/check-manifest`. **Content/ subdirs are empty scaffolds** —
they're registered in rasa.json#element.files[] as opt-in for
check-manifest coverage, but ship no actual files yet.

**Phase 2** (separate dedicated session, not started) will:

1. Extract universal content from `rasa.domain.code/content/`
   (vocabulary, output-styles, stamps, craft-rules,
   environment-rules, and audit/save/handoff/glossary skills — case
   by case) into this Element's content/.
   **NOTE (2026-06-18):** `task-rules` was REMOVED from this list — task
   management shipped instead as the opt-in Element `rasa.module.tasks`
   (first `module`-kind Element). It is not core content: core is
   mandatory-for-all; task management is opt-in per parent via
   `requires.elements[]`. See `elements/module-tasks/`.
2. Bump rasa.json#element.files[] policies from `opt-in` to
   `directory-mirror` for populated subdirs
3. Bump rasa.core → v0.2.0 (minor — new content categories)
4. Update `rasa.domain.code` to declare `requires.elements: [{name: "rasa.core", version: ">=0.2.0"}]` and remove the extracted files from domain-code's own manifest (domain-code bumps minor)
5. Same for `rasa.domain.legal`
6. Same for any future Element that wants to inherit the universal content

Phase 2 needs careful per-file judgment ("is this genuinely universal
or engineering-specific?") + careful coordination across multiple
Elements + dependency declaration semantics. Justifies a fresh
focused session.

### Required files (canon §4)

All present:

- `rasa.json` — kind=core, contract_version=1.3.0, singleton name `rasa.core` (no `.identifier` suffix), `rasa.singleton: true`, `rasa.role: "L1-shared-foundation-singleton"`, `rasa.conforms_to: "rasa.domain.core@v1.0.0"` (declares the template used as structural baseline)
- `VERSION` (0.1.0)
- `README.md` — full description + Phase 2 extraction plan
- `CLAUDE.md` — per-repo session contract; Phase 2 plan; don'ts
- `CHANGELOG.md` — this file
- `LICENSE` — Apache-2.0 (matches domain-core + domain-code + domain-legal lineage)
- `.gitignore` — macOS + editor cruft + `.claude/rasa.lock.json`

### Reused from `rasa.domain.core v1.0.0`

- `bin/init` (canonical installer, ~130 lines pure-python)
- `bin/check-manifest` (cross-platform pure-python validator)
- `seed/CLAUDE.md.template` (placeholder-free per-project contract)
- `seed/rasa.lock.json.template` (substitution-placeholder lockfile)
- `LICENSE` (Apache-2.0 full text)
- `.gitignore`

`rasa.core` structurally resembles a domain Element (per Spec §6
kind-specific shape variation: "core: same shape as
domain/orchestrator, no `requires.elements` — it depends on
nothing"). `rasa.domain.core` v1.0 was the template; this Element's
`rasa.json#rasa.conforms_to: "rasa.domain.core@v1.0.0"` declares the
inheritance. Future divergences (if core ever needs different
structure than a domain) will fork that relationship.

### Smoke-tested

- `python3 -c "import json; json.load(open('rasa.json'))"` → valid JSON
- `bin/check-manifest` → expected to pass (0 tracked files in content/+seed/ at first commit; check-manifest's coverage check passes when all element.files[] entries match tracked files)

### Why singleton, why content-empty for v0.1.0

**Singleton:** canon-locked. There's exactly one `rasa.core`. Every
domain + orchestrator declares it as a dependency. Multi-instance
(SA-015) doesn't apply — there is no "kernel-wide vs project-embedded
rasa.core" distinction.

**Content-empty for v0.1.0:** the Element existing matters
independently of the content being populated. Future canon Recipes
will reference `rasa.core` as a dependency; that reference resolves
once this Element is published to `RasaOS/core` with a v0.1.0 tag.
The content extraction is the larger work; doing it under a fresh
dedicated session (Phase 2) avoids cramming a careful judgment
exercise into the substrate-orchestration session that authored
the shell.

### What's deliberately NOT shipped here

- No skills/rules/agents (Phase 2 extraction)
- No `requires.elements[]` — core depends on nothing (canon §6 lock)
- No multi-instance support (singleton)
- No `bin/lint` (domain-code-specific tooling)
- No tasks/ folder (Element-level concern)
- No docs/ folder (Element-level concern)

### Surfaced gap (flagged in canon AUDIT, not blocking)

`bin/new-element` (in orchestrator-workspace v0.3.0) doesn't yet
support `kind=core` — only `kind=domain` and `kind=orchestrator`.
This Element was scaffolded manually (not via `bin/new-element`)
because of that gap. Extending `new-element` to handle `core` +
`frontend` + `recipe` kinds is a future orchestrator-workspace
enhancement (probably v0.3.1 or v0.4.0).

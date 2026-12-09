---
name: sync
description: Smart-sync every installed RasaOS Element (or one named Element) against its upstream source. Reads .rasa/rasa.lock.json (one entry per installed Element — pin, repo, overrides), fetches each Element's pinned clone under .rasa/kit/<folder>/, three-way diffs every Element-managed file (pinned vs upstream HEAD vs local), classifies drift, and proposes per-file pulls. Never auto-commits, never overwrites a recorded override without approval, never touches project-owned files. Advances each Element's pinned_sha only after its pulls are applied. Triggered when the user wants Element updates — e.g. "/sync", "/sync rasa.domain.code", "pull latest from the domain", "am I up to date", "update the installed Elements".
---

# /sync — Smart-pull upstream Element changes

Bring a project's installed Element content up to date with its sources. One
direction only: **upstream → here**. Pushing a change back is `/promote`.

A project usually has several Elements installed (a tenant or domain, modules,
`rasa.core`). Each has its own entry in `.rasa/rasa.lock.json` and its own
pinned reference clone at `.rasa/kit/<folder>/`. `/sync` works through them
one Element at a time. Honest about conflicts: surface drift, don't silently
merge.

## Behavior contract

- **Read `.rasa/rasa.lock.json` first.** `elements[]` has one entry per
  installed Element: `name`, `kind`, `repo`, `branch`, `pinned_sha`,
  `overrides[]`. With an argument, sync only that Element; without one, all of
  them, in lockfile order.
- **Fold in a legacy lockfile.** If `.claude/rasa.lock.json` exists, an Element
  that predates SA-036 wrote it. Convert its entry (`element.{name,kind,repo,branch}`
  + `pinned_sha` + `overrides`) into `elements[]` if that name is absent, delete
  the legacy file, and say so. If neither file exists, this project wasn't
  installed from a RasaOS Element — stop and explain.
- **The kit clone is the reference.** `.rasa/kit/<folder>/` (folder = the
  repo name, e.g. `domain-code`). If absent, clone it from the entry's `repo`.
  Always `git -C .rasa/kit/<folder> fetch origin` first; never trust it to be
  current.
- **Three-way diff every Element-managed file.** The file list comes from the
  Element's `rasa.json#element.files[]` *at upstream HEAD* (read it from the kit
  clone), resolved through each policy (`opt-in` entries are skipped unless the
  project installed them). Per file compare **pinned**
  (`git show <pinned_sha>:<from>`), **upstream** (`git show origin/<branch>:<from>`)
  and **local** (the installed `<to>` path). Skills installed under
  `.claude/skills/` have a twin under `.agents/skills/`; treat the pair as one
  file and keep them identical.
  - Upstream changed, local unchanged → safe pull; propose.
  - Local changed, upstream unchanged → local edit. In `overrides[]` → respect
    it. Not recorded → flag it as unmanaged drift; offer to record it as an
    override or `/promote` it.
  - Both changed → conflict; show both diffs against pinned; the user chooses.
  - New upstream file → propose adding.
  - Removed upstream → propose removing; deletes need explicit confirmation and
    a backup to `.rasa/archive/<path>.<date>` first.
- **Project-owned files are off-limits:** `AGENTS.md`, `CLAUDE.md`,
  `.rasa/deployment.md`, every `seed.files[]` target, and the project's own docs.
- **Respect recorded overrides.** Never overwrite one without explicit approval.
- **Never auto-commit.** Apply to the working tree; the user reviews with `git diff`.
- **Advance a pin only after applying.** When an Element's pulls are applied,
  set its `pinned_sha` to the fetched upstream SHA, `installed_at` to today, and
  check out that SHA in its kit clone. A pin that moves without the diff applied
  is a lie.
- **A skill-name collision is a finding.** If two Elements both ship a skill
  with the same name (canon SA-036 SC-001 forbids it), report which Elements
  and which file won; don't pick silently.

## Process

1. Read `.rasa/rasa.lock.json`; fold in `.claude/rasa.lock.json` if present.
   Bail clearly if neither exists.
2. Choose the Elements: the named one, or every entry.
3. For each Element: ensure `.rasa/kit/<folder>/`, `git fetch origin`, build the
   file list from upstream `rasa.json`, three-way diff and classify.
4. Present one plan, grouped by Element and then by classification. Show the
   CHANGELOG delta between `pinned_sha` and upstream HEAD when it helps.
5. Apply the approved changes (back up before any overwrite or delete).
6. Advance each applied Element's pin and kit checkout. Leave everything
   uncommitted.
7. Summarize per Element: pulled, skipped, conflicted, overridden, pin moved
   from → to.

## When NOT to use this skill

- You improved something and want it upstream → `/promote`.
- Installing a new Element → run that Element's `bin/init`.

## What NOT to do

- Don't merge silently or resolve a conflict without the user.
- Don't overwrite a recorded override or any project-owned file.
- Don't advance a pin without applying its diff. Don't auto-commit.
- Don't edit a kit clone except to check out the new pin; writes to it belong
  to `/promote`.
- Don't replace another Element's lockfile entry while updating one.

## Done when

Every selected Element's installed files reflect the approved pulls, each
`pinned_sha` matches what was applied, each kit clone is checked out at its
pin, overrides are intact, `.claude/skills/` and `.agents/skills/` agree, and
the user has a per-Element summary.

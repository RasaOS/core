---
name: promote
description: Smart-promote local improvements to installed Element content back to that Element's upstream repo. Reads .rasa/rasa.lock.json, works out which installed Element owns each edited file, detects drift against that Element's pin, classifies each edit as portable improvement / project-specific override / mistaken edit, stages the portable ones on a branch in the Element's .rasa/kit/<folder>/ clone, and opens a PR (or prints exact manual steps). Never pushes without confirmation; never auto-commits in the project. Triggered when the user improved installed content and wants it upstream — e.g. "/promote", "push this back to the element", "this fix belongs upstream", "contribute this skill".
---

# /promote — Smart-push local improvements back upstream

Turn a local edit to an Element-managed file into a PR on the Element that
owns it. Elements only improve when real-world fixes flow back; this is the
path. The reverse of `/sync`.

The staging ground is that Element's pinned clone at `.rasa/kit/<folder>/`.
`/promote` applies the edit there on a branch and pushes from there; the
project itself is never what gets pushed.

Blunt about portability: some edits belong in the project's `AGENTS.md`
forever, not upstream.

## Behavior contract

- **Read `.rasa/rasa.lock.json` first** (fold in a legacy
  `.claude/rasa.lock.json` exactly as `/sync` does). No lockfile → not a RasaOS
  install; stop.
- **Find the owner of each file.** For every installed Element, map its
  `rasa.json#element.files[]` (`from` → `to`, read from its kit clone at
  `pinned_sha`) onto the project. A drifted file belongs to the Element whose
  entry installs it. A skill under `.agents/skills/` maps through its
  `.claude/skills/` twin. A path claimed by two Elements is a SC-001 collision:
  report it and promote nothing for that path until the user picks the owner.
- **Detect drift, don't infer it.** Drift = local bytes differ from
  `git -C .rasa/kit/<folder> show <pinned_sha>:<from>`. Skip paths in that
  Element's `overrides[]`.
- **Classify every drifted file with the user:**
  - Portable improvement → promote upstream.
  - Project-specific → add `{ path, reason, sha_at_override }` to that
    Element's `overrides[]`; leave it; don't push.
  - Mistaken edit → revert locally.
  - Both diverged (local ≠ pinned and upstream ≠ pinned) → `/sync` first;
    `/promote` doesn't merge.
- **One theme per PR, one Element per PR.** Ask before splitting.
- **Never push without confirmation.** Show the repo, branch, PR title, body
  and file list; push and open the PR only on an explicit go. No `gh` → print
  the exact manual steps.
- **Never auto-commit in the project.** Override additions to the lockfile are
  left uncommitted.

## Process

1. Read the lockfile (fold in the legacy one if present).
2. For each Element: ensure `.rasa/kit/<folder>/`, `git fetch origin`, map its
   managed files, and collect drifted ones not in `overrides[]`.
3. Classify each drifted file with the user. Route both-diverged files to `/sync`.
4. Group the portable edits by Element and theme; confirm the grouping.
5. For each PR: in that Element's kit clone, branch off `origin/<branch>`, copy
   the local file to its `from` path, commit, draft title + body (summary,
   files, how it came up in this project).
6. On explicit go: push and open the PR (or print the steps). Then check the
   kit clone back out at `pinned_sha`.
7. Summarize per Element: promoted (PR links), recorded as override, reverted,
   deferred.

## When NOT to use this skill

- You want upstream's changes → `/sync`.
- The edit is project-specific → record an override; don't push it.

## What NOT to do

- Don't push or open a PR without explicit confirmation.
- Don't promote a project-owned file (`AGENTS.md`, `CLAUDE.md`,
  `.rasa/deployment.md`, any `seed.files[]` target).
- Don't push one Element's file to another Element's repo.
- Don't auto-commit in the project.

## Done when

Every drifted file is adjudicated, each portable change is an open PR on its
owning Element's repo (or exact manual steps are printed), overrides record
what stays local, each kit clone is back at its pin, and the user has a
per-Element summary with PR links.

# CLAUDE.md — `rasa.core`

> **Who you are (SA-036).** `rasa.core` — the RasaOS foundation and sole owner of the universal brain layer (`/sync`, `/promote`, `/whoami`, the reference `bin/init`, `.rasa/` state, the `AGENTS.md` contract). On install `bin/init` writes `.rasa/identity/rasa.core.md`; core is a capability and never speaks for a project.

Per-repo working contract for Claude sessions opened inside this
folder. Extends `~/.claude/CLAUDE.md` and the workspace
`~/rAI/rasa-os/CLAUDE.md` (the `rasa.tenant.rasaos` tenant contract);
does not override them.

## What you are when you're in this folder

You are working on **`rasa.core`** — the singleton L1 shared
foundation every domain + orchestrator Element depends on. One of
two canon singletons (the other is `rasa.kernel`); has no
`.identifier` suffix in the name.

Two distinct levels:

- **This Element** (this folder) — the source of universal content
  that downstream Elements pull from. Authoring + version bumps +
  CHANGELOG happen here.
- **Downstream Elements** (rasa.domain.code, rasa.domain.legal,
  future orchestrator-firm/clinic, etc.) — declare
  `requires.elements: [rasa.core]` and inherit universal content.
  Their work isn't this Element's concern.

## Where it stands (v0.6.0)

v0.2.0 shipped the sync / identity / runtime layer under canon SA-036: the
multi-Element lockfile, `.rasa/` state, per-Element identity, skills mirrored
to `.agents/skills/`, and the `AGENTS.md` + `CLAUDE.md` seeds. Since then:
the authoring layer (0.3.0), flows (0.4.0), functions (0.5.0) and corpora
(0.6.0). See `README.md`.

**Next, Phase 2:** the universal skills `handoff`, `resume`, `onboard` and
`update-docs` and `contract-rules` have moved in from the templates;
`new-skill`, `output-rules`, `authoring-rules`, the SKILL template and
`bin/check-shape` are still to reconcile. Then read `domain-code`'s rules file
by file. After that, the templates drop their `sync`/`promote`/`whoami`
copies and `require` `rasa.core`.

## The authoring layer (v0.3.0)

`content/bin/rasa` is the plumbing behind every structural change (`new`,
`check`, `mirror`, `hooks`, `status`); `content/BRAIN.md` and `content/rules/`
are the doctrine. Change them together: a new artifact kind (flows were the first, in 0.4.0) needs a template,
a `rasa new` branch, a `rasa check` rule, a row in `BRAIN.md` and
`structure-rules.md`. When working in this repo, use
`content/bin/rasa new … --element` to add core's own skills, and run
`content/bin/rasa check` + `bin/check-manifest` before tagging.

## Runtime neutrality

Everything here serves every agent runtime, not just Claude Code. Skills use
the shared `SKILL.md` format (`name` + `description` frontmatter) and install
to both `.claude/skills/` and `.agents/skills/`. Substrate state goes in
`.rasa/`, never in a runtime's folder. Project rules go in `AGENTS.md`;
`CLAUDE.md` only imports it.

## Source of truth

- **`~/rAI/rasa-os/canon/`** — authoritative. Spec §6 defines `core`
  kind as a singleton. Spec §3 name regex has the singleton exception.
- **`~/rAI/rasa-os/CLAUDE.md`** — workspace orientation; role-split
  is locked there.
- **This folder's `README.md`** — full description + Phase 2 plan.
- **This folder's `rasa.json`** — formal declaration with singleton
  metadata (`rasa.singleton: true`).

## Don'ts

- **Don't add a `.identifier` suffix to the name.** It's `rasa.core`,
  not `rasa.core.something`. Singleton per canon. The name regex
  Spec §3 explicitly carves an exception for this.
- **Don't add `requires.elements[]`** to rasa.core itself. Per canon
  §6 kind-specific shape variation: "core: no `requires.elements`
  (it depends on nothing)." `rasa.core` is the dependency floor.
- **Don't ship content/ files without registering them in rasa.json.**
  Per the manifest-driven install discipline (canon ELEMENT_CONTRACT
  §7) + `bin/check-manifest` validation. Every file under content/
  + seed/ MUST be registered.
- **Don't let another Element ship a core skill name** (SA-036 SC-001). If a
  fork needs different `/sync` behavior, it gets a different name.
- **Don't write substrate state into `.claude/`.** It goes in `.rasa/` so
  every runtime can see it.
- **Keep `bin/init` generic.** It is copied byte-for-byte into other
  Elements (SC-006). No core-specific logic.
- **Don't conflate with `rasa.domain.core`.** Different kind (core
  vs domain); different role (singleton dependency vs domain
  template). They're sisters by naming coincidence only.
- **Don't ship engineering-specific content here.** Phase 2 extraction
  is a careful "is this universal or vertical-specific?" judgment.
  When in doubt, leave it in domain-code or domain-legal. The bar
  for entering rasa.core is HIGH (gets pulled into every domain
  Element via dependency).
- **Don't bump major version casually.** v0.x is "establishing the
  Element." v1.0.0 is the lock-down (probably after Phase 2 lands +
  the universal content set stabilizes after one or two refinements).

## How a version bump works

Per orchestrator-core's general orchestrator versioning rules (this
Element follows the same pattern since it's structurally similar):

- **Patch (0.1.x)** — bug fix in shipped content; README clarification;
  bin tool fix. No structural change.
- **Minor (0.1.x → 0.2.0)** — new content extraction batch, new
  capability, new universal rule. Forks may adopt opportunistically;
  bumping their `requires.elements[].version` constraint.
- **Major (0.x.x → 1.0.0)** — first stable lock-down of the universal
  content surface (probably after Phase 2 + first review pass). Forks
  REQUIRED to migrate.

Each bump: edit VERSION, update rasa.json#version, write CHANGELOG
entry. Commit + tag + push. Update `~/rAI/rasa-os/elements/REGISTRY.md`
+ `elements/CHANGELOG.md`.

## What success looks like for this Element

- Phase 2 lands: real universal content shipped (vocabulary, output
  styles, stamps, common rules). domain-code and domain-legal both
  declare `requires.elements: [rasa.core]` and pull the universal
  content automatically.
- Adding a new domain Element (e.g., `rasa.domain.health`) gets the
  universal content for free — no per-vertical re-derivation of
  vocabulary, stamps, output styles.
- The universal content set stabilizes (v0.x → v1.0.0). After v1.0,
  bumps are surgical and non-breaking.
- No engineering-specific or legal-specific content leaks in. The
  Element stays universal.

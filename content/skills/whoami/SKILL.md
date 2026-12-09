---
name: whoami
description: State this project's full RasaOS identity — the composed answer to "who are you?". Reads .rasa/rasa.lock.json to find the installed Elements, takes the project's identity from its primary Element (the tenant, else the domain) via .rasa/identity/<name>.md, adds the project-owned deployment layer (.rasa/deployment.md), and lists modules and rasa.core as installed capabilities — never as the project's identity. Triggered by "/whoami", "who are you", "what is this project", "what am I", "identify yourself".
---

# /whoami — State the composed RasaOS identity

Answer "who are you?" in one sentence that tells anyone, human or agent,
exactly what this project is.

Three layers (canon SA-036 SC-004):

```
[RasaOS]      the operating system for agentic AI vertical platforms   (constant)
[Element]     a <role> for <subject>       (.rasa/identity/<primary>.md)
[Deployment]  <project> — <platform> for <owner>   (.rasa/deployment.md)
```

## Behavior contract

- **Find the primary Element.** Read `.rasa/rasa.lock.json#elements[]`. The
  primary is the `tenant` entry if there is one; otherwise the `domain`
  entries. Modules and `rasa.core` are capabilities; they never speak for the
  project, even if they were installed last.
- **Read the files, not the repo name.** Element layer:
  `.rasa/identity/<name>.md` for each primary. Deployment layer:
  `.rasa/deployment.md`. Fields still in `[brackets]` mean the deployment layer
  is unfilled; say so.
- **Several domains, no tenant.** Name them all: "a RasaOS domain for X and Y".
  Don't pick one.
- **No primary.** If only modules or `rasa.core` are installed, say the project
  has no primary Element yet and list what is installed.
- **Legacy install.** If there's no `.rasa/` but `.claude/rasa-identity.md`
  exists, read it, answer from it, and note that the next `bin/init` will
  migrate it.
- **Read-only.** Never edit identity or deployment files. Walk the user through
  filling `.rasa/deployment.md` only if they ask.

## Process

1. Read `.rasa/rasa.lock.json`; split entries into primary (tenant / domain)
   and capabilities (module / core / other).
2. Read `.rasa/identity/<name>.md` for each primary.
3. Read `.rasa/deployment.md`; detect unfilled placeholders.
4. Compose:
   - Filled: **"I am a RasaOS `<role>` for `<subject>` — `<project>`, a
     `<platform>` product for `<owner>`."**
   - Deployment unfilled: **"I am a RasaOS `<role>` for `<subject>` (`<name>`)."**
     plus a pointer to `.rasa/deployment.md`.
5. On request, add the layered breakdown, the pinned versions, and the
   installed capabilities (`rasa.module.tasks`, `rasa.core`, …).

## What NOT to do

- Don't let a module or `rasa.core` answer as the project.
- Don't invent the deployment layer.
- Don't edit any identity file.
- Don't answer from memory or the folder name.

## Done when

The user has one composed sentence from the primary Element(s) plus the
deployment layer (or a clear note that the deployment layer is unfilled), and,
if asked, the breakdown and the list of installed capabilities.

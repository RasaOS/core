# Corpus rules

A **corpus** is data a brain uses, kept apart from what teaches the brain
(canon SA-038, ELEMENT_CONTRACT §6a). Every tenant, domain, role and module is
corpus-ready: it has a `rasa.corpora` slot and knows how to set up and use the
corpora it declares.

## Inline or corpus

Keep it **inline** (in the brain's own rules, framework, vocabulary, references)
when it teaches: how to think, what words mean, a handful of key documents.

Put it in a **corpus** when any of these is true:

- it is large: roughly 100+ files or 10+ MB;
- it is tabular or queried (SQL, a vector index);
- it grows on its own schedule (a body of work, records, a dataset);
- it has its own provenance or versioning;
- several brains share it.

Blending is fine. A brain may keep a short, curated digest inline that cites
corpus entries, while the full material stays in the corpus.

## Shapes

| Where | What |
|---|---|
| `rasa.corpus.<name>` Element | a shipped corpus: `corpus.json`, its data, its skills |
| `.rasa/corpora/<name>/` | an installed corpus's `read` stores (managed, gitignored, replaced on install) |
| `corpora/<name>/` | an installed corpus's `write` stores (project-owned, seeded once) |
| `.rasa/local/corpora/<name>/` | a project-local corpus (`rasa new corpus <name>`) |
| `rasa.corpora[]` in a brain's `rasa.json` | the corpora that brain uses: `{ "name", "purpose" }` |

`corpus.json` lists `stores[]`, each with an `id`, a `type` (`files`, `sqlite`,
`postgres` or `vector`), a `path` inside the corpus *or* a `connection`, plus
`access` (`read` by default, or `write`) and a `description`.

## Using one

- Find data with `.rasa/bin/rasa corpus path <name> <store>`. Never hard-code
  where a corpus lives.
- Cite entries as `corpus:<name>/<entry-id>`, in the shape of the corpus's `entry_id`.
- A `connection` is the **name** of a secret, such as `PROVERBS_DB_URL`. It is
  never a URL or credential. External databases are never copied; reach them
  through a function or a plugin that reads the named secret.
- Writes go only to `write` stores. Treat `read` stores as pinned: improve them
  upstream with `/promote`.
- If `rasa status` lists a corpus a brain uses but the project lacks, offer to
  install it or create it. Don't work around the gap silently.

## Making one

- **In a project:** `.rasa/bin/rasa new corpus <name>`. Fill the TODOs and run `rasa check`.
- **In a brain Element:** `rasa new corpus <name>` declares the use in
  `rasa.corpora`. The data itself ships as its own `rasa.corpus.<name>` Element.
- **Graduate** a project-local corpus to an Element when a second project needs it.

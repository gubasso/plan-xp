# 042 — The Method Teaches the Name

## Goal

An adopting project learns to mint an id with nothing but a shell — the title it already wrote, plus
four hex characters — so an agent that never reads this repository still produces a name no parallel
session can take.

## Example

```console
$ printf '%s-%s\n' rate-limit-the-search-endpoint \
    "$(head -c 2 /dev/urandom | od -An -tx1 | tr -d ' \n')"
rate-limit-the-search-endpoint-a7f3
```

Today the method tells a reader to find the next free number, which is an instruction two sessions
cannot both follow.

## Core

The mint needs nothing the linter's own dependency budget does not already name. A method that told a
reader to install a tool would be a method that assumed a host, and the one assumption this project
makes is a documentation directory.

The method says plainly that a collision is reported rather than prevented. Four hex characters is a
small space, a reader will notice, and a document that lets them wonder has taught the mechanism
badly.

## In scope

- The method document an adopting project receives: the id grammar, the mint, the retirement of the
  `slug` field, the filename agreement becoming an identity, and the worked lane entry.
- The three templates, whose title lines carry the id.
- The reference pages that state the field table, the zone layout, the heading shapes, the diagnostic
  list, the review checklist, and the glossary terms defined in terms of ids.
- The two explanation pages: the rule stated as a rule, and what the two halves of validation check.
- The three guides that walk a reader through writing a story, adopting the method, and running an
  epic.
- The manual page entries that describe ids.

## Out of scope

- A verb that mints. The incantation is taught here; a program that performs it is a later judgment.
- Any change to the schema, the linter, or a record. This story moves prose only.
- A second explanation of the grammar. `ADR-0031` owns it and every page links rather than restates.
- Teaching a specific version control. The mint is a shell command and assumes nothing about how the
  result is committed.

## Governed by

- `docs/decisions/ADR-0030-a-counter-is-forbidden-where-allocation-is-concurrent.md` — the rule the
  explanation page states, and the case it excludes.
- `docs/decisions/ADR-0031-a-plan-entry-is-named-by-its-filename-stem.md` — the grammar every page
  now describes.
- `docs/explanation/host-integration.md` — the single assumption, which bounds what the mint may
  require.
- `docs/explanation/validation.md` — the dependency budget the incantation stays inside.
- `docs/decisions/ADR-0021-the-method-travels-with-the-zone.md` — why the payload has to be
  self-sufficient rather than pointing at this repository.
- `docs/guides/writing-a-story.md` — the step that currently sends a reader looking for a number.

## Amends

- `share/init/AGENTS.md` — the id grammar, the mint, and the worked entry.
- `share/init/templates/story.md` — the title line.
- `share/init/templates/epic.md` — the title line.
- `share/init/templates/question.md` — the question id and the `Blocks:` grammar.
- `docs/reference/lane-entry.md` — the field table and the quoting note.
- `docs/reference/plan-zone-layout.md` — the shapes under `stories/` and `epics/`.
- `docs/reference/story-headings.md` — the filename agreement becomes an identity.
- `docs/reference/diagnostics.md` — the uniqueness and filename checks.
- `docs/reference/review-checklist.md` — how a reviewer confirms an id was minted.
- `docs/reference/glossary.md` — the terms defined in terms of ids.
- `docs/explanation/plan-record.md` — the rule, stated as a rule.
- `docs/explanation/validation.md` — what each half checks about an id.
- `docs/guides/writing-a-story.md` — the mint replaces the search.
- `docs/guides/adopting-plan-xp.md` — the first story an adopting project writes.
- `docs/guides/running-an-epic.md` — the epic document's name and the member search.
- `man/plan.1.scd` — the entries that describe ids.

## Acceptance

- No placeholder survives into an emitted zone — `method::no_placeholder_survives`.
- A zone scaffolded from the payload still passes the shipped linter — `method::zone_still_validates`.
- The mint uses only tools the declared runtime already names —
  `method::the_mint_needs_nothing_the_linter_lacks`.
- The adoption journey writes its story with a minted id and the linter accepts it —
  `journey::the_taught_story_passes`.
- The payload still names no relative link and indexes no filesystem —
  `method::links_are_absolute_or_absent`, `method::teaches_no_filesystem_index`.

## Tasks

- [ ] Rewrite the method document's id sections and its worked entry.
- [ ] Fix the three template title lines.
- [ ] Rewrite the six reference pages and the two explanation pages.
- [ ] Rewrite the three guides and the manual page.
- [ ] Add the case that pins the mint to the declared runtime.

## Rabbit holes

- Reaching for `uuidgen`, `openssl`, or a Python one-liner because it reads more cleanly — escape:
  the runtime is bash, coreutils, grep, sed, and awk, and the case enforces it.
- Explaining the grammar again on every page that mentions an id — escape: `ADR-0031` owns it and the
  pages link.
- Teaching the mint as a ceremony with steps — escape: it is one line a reader can paste.

## Done when

An agent working from the payload alone mints an id that this project's linter accepts, no page
describes a three-digit counter, and the reason a counter was retired is stated once and linked
everywhere else.

## Revisions

None.

# 041 — The Record Takes Its New Names

## Goal

This project's own record and its worked example carry the new names: every story, every epic, every
artifact directory, every lane entry, and every reference between them — and no gate names a single
story any more.

## Example

```text
docs/plan/stories/the-record-library-answers-eligibility-and-order-4c1a.md
docs/plan/epics/an-epic-resolves-to-its-execution-plan-9f02.md
docs/plan/stories/plan-graph-2b7d/graph-ladder
```

Today the last of those three is written into a hook's file selector by name, so renaming the story
that owns it would stop the hook selecting it and the prototype would go unlinted, which reads
exactly like passing.

## Core

The renames are mechanical and the references are not. A missed `needs`, `epic`, `succeeded_by`, or
`Blocks:` target is a dangling edge the graph no longer carries, so the proof this story owes is that
the edge set survives — the same graph, under the renaming, before and after.

A gate that names one artifact is coupled to that artifact's name. The one selector that does becomes
a shape, so the coupling cannot come back the next time something is renamed.

## In scope

- Every document under `docs/plan/stories/` and `docs/plan/epics/`, and the two artifact directories
  beside their stories.
- Every entry in the five lane files, and every `needs`, `epic`, and `succeeded_by` value in them.
- Every `Blocks:` line in `docs/plan/open-questions.md`.
- Every prose mention of an id inside a story, an epic, or a document under `docs/`.
- The whole of `share/example`, which is a second corpus under the same widened schema.
- The shellcheck selector that names one story's artifact directory, which becomes a shape.

## Out of scope

- Removing the `slug` keys. They stay until story 043, because deleting them alongside a rename would
  put a schema change and a corpus edit in one review.
- The payload and the guides. They teach the counter until story 042.
- Rewriting any story's content. A rename changes a name and a heading, and nothing else.
- The closed log's history. Its entries take their new names and nothing else about them moves.

## Governed by

- `docs/decisions/ADR-0033-the-record-widens-its-grammar-before-it-narrows-it.md` — the window this
  story moves inside, and the rule that the corpora move before the schema narrows.
- `docs/decisions/ADR-0031-a-plan-entry-is-named-by-its-filename-stem.md` — the grammar each new name
  takes.
- `docs/explanation/plan-record.md` — one-way membership, which is why a rename touches entries rather
  than a back-index in the epic document.
- `docs/reference/story-headings.md` — the title line and the optional sibling directory, both of
  which move with the story.
- `AGENTS.md` — the rule that a shipped artifact is proven by a gate, which is why a selector that
  can silently stop selecting is a defect in this story's scope.

## Amends

- `.pre-commit-config.yaml` — the shellcheck selector becomes a shape rather than a path.

## Acceptance

- The topological order and the eligible set are the same graph before and after, under the renaming
  — `record::the_edge_set_survives_the_rename`.
- The worked example still passes every content rule — `check_plan_content::smoke`.
- The epic rollup still renders against the renamed example — `plan_epics::the_example_renders`.
- The adoption journey is unaffected, because the payload has not moved — `journey::the_taught_story_passes`.
- This project's own zone passes its own linter — the `plan-linter-self` hook.
- The shellcheck selector still selects the artifact it did before the rename, by shape —
  `gates::the_selector_names_no_single_story`.

## Tasks

- [ ] Rename the story and epic documents and their sibling directories, and fix each title line.
- [ ] Rewrite the lane entries, including every `needs`, `epic`, and `succeeded_by` value.
- [ ] Rewrite the `Blocks:` lines and every prose mention of an id.
- [ ] Do the same for `share/example` as a separate commit.
- [ ] Turn the shellcheck selector into a shape and prove it still selects.

## Rabbit holes

- Renaming by hand and trusting a reading of the diff — escape: the edge-set case is the proof, and
  it is written before the renames start.
- Deleting the `slug` keys because they now read as noise — escape: story 043 owns that.
- Treating the two corpora as one commit — escape: they are independent under the widened schema and
  read far better apart.

## Done when

No three-digit id names a document or an entry in this repository's own record or its worked example,
the graph is provably the same graph, and no gate in the configuration names a single story.

## Revisions

None.

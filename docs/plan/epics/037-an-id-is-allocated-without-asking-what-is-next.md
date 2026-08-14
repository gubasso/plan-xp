# 037 — An Id Is Allocated Without Asking What Is Next

## Goal

Two sessions capture work at the same moment, in two clones, with no shared state, and neither can
take the name the other took — because no session ever asks the record what the next number is. The
id a session allocates is the title it already wrote plus four random hex characters, that id is the
filename, and a person completes it with the Tab key.

## Example

Today both sessions read the record, both conclude the next free id is `037`, and the second one to
finish discovers it on a merge.

```console
$ plan ids | tail -2
the-record-library-answers-eligibility-and-order-4c1a
the-render-toolkit-9f02

$ plan move the-rec<TAB>
$ plan move the-record-library-answers-eligibility-and-order-4c1a
```

Neither session consulted the other, and the completion offered exactly what the record holds.

## Core

One id names one thing, and nothing derives meaning from its interior. The grammar lives in one place
that the schema, the linter, the library, and the completion all read; no consumer parses an id into
parts; and the id carries no order, no date, and no rank, because a machine that reads sequence out
of an identifier has invented a priority nobody stated.

Allocation is unobservable. A session that mints an id reads nothing, locks nothing, and waits for
nothing, so two sessions that never meet cannot collide. A collision is reported by the gate rather
than prevented by the mint, which is the only arrangement that survives two clones.

## Out of scope

- The decision-record numbering. `ADR-NNNN` keeps its counter, because an ADR is decided one at a
  time by a person and allocation is serial by construction. A rule that cannot say where it does
  not apply is a preference.
- Any registry, lock, or allocation file. That is the second store this end state exists to avoid,
  and no lock spans two clones.
- A verb that mints an id. The method teaches the incantation here; a verb that performs it is a
  separate judgment under a different end state.
- A per-project id length or alphabet. One grammar ships, and a project that wants another has forked
  the method rather than configured it.
- Rewriting what the closed log records. Its entries take their new names and nothing else about them
  changes.

## Governed by

- `docs/explanation/plan-record.md` — why membership is the filename and ranking is the sequence
  position, which is the reason an id may carry no order of its own.
- `docs/explanation/validation.md` — the split between what the schema owns and what the linter owns,
  and the dependency budget any mint incantation has to stay inside.
- `docs/reference/lane-entry.md` — the field table the schema half of this end state rewrites, and
  the rule that an unknown field is a typo rather than an extension point.
- `docs/reference/story-headings.md` — the filename agreement in both directions, which is what the
  id becoming the stem collapses into an identity.
- `docs/plan/charter.md` — the no-go against a second store of anything the record or the filesystem
  already holds, which is what rules out a `next-id` file.
- `docs/decisions/ADR-0002-the-plan-record-is-lane-files.md` — the record as plain files a reader
  opens before a project has a toolchain, which bounds how clever an identifier may be.

## Amends

- `share/schema/plan-lane.schema.json` — the id grammar, and the removal of the `slug` field.
- `docs/explanation/plan-record.md` — the rule stated as a rule, rather than as the shape of one
  format.
- `docs/explanation/validation.md` — what the two halves check about an id.
- `docs/reference/lane-entry.md` — the field table and the quoting note.
- `docs/reference/story-headings.md` — the filename agreement becomes an identity.
- `docs/reference/plan-zone-layout.md` — the shapes under `stories/` and `epics/`.
- `docs/reference/diagnostics.md` — the uniqueness and filename checks.
- `docs/reference/review-checklist.md` — how a reviewer confirms an id was minted rather than chosen.
- `docs/reference/glossary.md` — the terms defined in terms of ids.
- `docs/guides/writing-a-story.md` — the mint replaces the search for the next number.
- `docs/guides/adopting-plan-xp.md` — the first story an adopting project writes.
- `docs/guides/running-an-epic.md` — the epic document's name and the search for its members.
- `man/plan.1.scd` — the command entries that describe ids.
- `share/init/AGENTS.md` — the method an adopting project reads without this repository.

## Done when

No counter appears in the schema, the linter, the library, the payload, or any record this project
ships; the `slug` field does not exist and a lane entry carrying one is a reported typo; `plan ids`
answers from the record and the completion offers exactly what it answers and nothing when it cannot
reach one; two sessions minting at the same moment produce different ids without consulting anything;
and `docs/explanation/plan-record.md` states the governing rule as a rule, naming the one case where
it does not apply.

## Revisions

None.

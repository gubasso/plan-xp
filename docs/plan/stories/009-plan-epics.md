# 009 — `plan epics`

## Goal

The epic rollup exists as text, so points closed against points total is answerable without a
dashboard being the only place that number lives.

## Example

```console
$ plan epics docs/plan
001  the-plan-record-answers-questions   ███████████▎············   12/30   6 open
002  the-dashboard-answers-four-questions ····················      0/4    2 open
```

Today the only way to get this is to grep for an id and add the points by hand.

## Core

The arithmetic, stated once: `done` delivers, `cut` counts in the denominator alone, and closed out
is not the same as done.

## In scope

- One row per document under `epics/`, including one no entry has yet joined.
- Points closed over points total, and the count of entries not yet in `closed.yml`.
- Membership found by searching the lane files for the id, which is the only direction it runs.
- An epic whose every member is closed is reported as finished, not as stale.

## Out of scope

- A completion status stored anywhere. Completion is derived on every read.
- A back-index in the epic document. Membership runs one way.
- Judging whether an epic should be retired. That is a review responsibility with no threshold a
  tool can pick.

## Governed by

- `docs/decisions/ADR-0005-an-epic-is-a-field-and-a-document.md` — one-way membership, derived
  completion, and why an epic is not a sequencing fact.
- `docs/explanation/plan-record.md` — closed out is not done, and a `cut` member closes without
  delivering.
- `docs/explanation/stories-and-estimation.md` — which outcomes count, and how `reshaped` counts
  through its successor.
- `docs/explanation/terminal-rendering.md` — the bar this panel draws is row-read, so the value is in
  the glyph.

## Amends

- `docs/explanation/command-surface.md` — the shipped verb list.
- `docs/reference/diagnostics.md` — the verb and its exit behaviour on an empty `epics/`.
- `man/plan.1.scd` — one verb leaves the unimplemented list.

## Acceptance

- An epic with no members renders at zero rather than being omitted — `plan_epics::empty_epic`.
- A `cut` member counts in the denominator and not the numerator — `plan_epics::cut_arithmetic`.
- A `reshaped` member counts through its successor — `plan_epics::reshaped_arithmetic`.
- An epic whose every member is closed is not reported as stale — `plan_epics::finished_is_quiet`.
- An empty `epics/` directory exits 0 and prints nothing — `plan_epics::no_epics_is_zero`.

## Tasks

- [ ] Implement the search and the arithmetic.
- [ ] Draw the row through the toolkit from 007.
- [ ] Write the four arithmetic cases.

## Rabbit holes

- Reading the epic document for a member list — escape: it has none, by design.
- Inventing a percentage-complete for an epic with a `cut` member — escape: report closed over
  total and let `Done when` answer the rest.

## Done when

The rollup is answerable from the command line, and the arithmetic exists in one place rather than
inside a dashboard panel.

## Revisions

- Inherited from draft id 018.

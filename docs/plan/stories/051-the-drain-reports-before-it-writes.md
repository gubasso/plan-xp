# 051 — The Drain Reports Before It Writes

## Goal

The drain reads every pending fragment, resolves the order, reports where each entry would land and
every way the record moved underneath it, and writes nothing at all.

## Example

```console
$ plan land --report docs/plan
backlog  rate-limit-the-search-endpoint-a7f3   bottom
todo     drop-the-legacy-header-9b21           after audit-the-headers-4c88
plan: drift: drop-the-legacy-header-9b21 needs audit-the-headers-4c88, which closed
plan: drift: drop-the-legacy-header-9b21 epic retired-work-0f31 has no document
2 pending, 2 drifts
```

Today a person reconciles a captured idea against a moved record by reading both and remembering
what changed.

## Core

The order is the instant each capture stated, ascending, with ties broken on the uid so two runs
against the same fragments agree. Nothing reads repository history: an order derived from history
would produce a different record on a shallow clone than on a full one, from the same inputs, and
that is not a degraded rendering but a non-deterministic write.

Drift is reported and never repaired. Every way the world can move under a waiting fragment resolves
to a dependency or a rank, and both are claims a person makes.

## In scope

- Reading the fragments through the record library, in report mode only.
- The resolved order, printed before anything about landing is decided.
- The drift vocabulary: a dependency that has since closed, an epic whose document is gone, a
  position target that changed lane or closed.
- A fragment whose position target is gone lands at the bottom of its claimed lane, reported.
- An empty pending directory, and an absent one, both succeed and say so.

## Out of scope

- Writing. The lane files and the fragments are untouched by this story.
- Repairing any drift. Naming it is the whole of the answer.
- Reading a clock, a commit, or a reflog. The instant comes from the fragment.
- Choosing between two fragments that claim the same position. That question is open and named.

## Governed by

- `docs/decisions/ADR-0035-the-drain-orders-by-the-instant-the-capture-stated.md` — the ordering rule
  and the tiebreak.
- `docs/decisions/ADR-0022-a-lane-transition-is-a-recorded-event.md` — the precedent that keeps
  repository history out of a derived answer.
- `docs/plan/charter.md` — the no-go that names repository history as an external store this method
  may not lean on.
- `docs/plan/stories/016-plan-fix.md` — the precedent for proving a writing verb's reporting mode
  before its writing mode.
- `docs/explanation/command-surface.md` — zone resolution and the sink a caller supplies.
- `docs/reference/diagnostics.md` — the modes table and the exit codes.

## Amends

- `docs/explanation/command-surface.md` — the shipped verb list.
- `docs/reference/diagnostics.md` — the modes table and the drift classes.
- `man/plan.1.scd` — the synopsis and a command entry.

## Acceptance

- Two fragments with known instants report in instant order — `plan_land::orders_by_the_stated_instant`.
- Equal instants break on the uid, identically across runs — `plan_land::ties_break_on_the_uid`.
- The report is identical in a shallow clone and a full one — `plan_land::a_shallow_clone_reports_the_same`.
- No version control subprocess runs — `plan_land::reads_no_repository_history`.
- Each drift class is named with its fragment and its field — `plan_land::reports_a_closed_need`,
  `plan_land::reports_a_vanished_epic`, `plan_land::reports_a_moved_position_target`.
- The zone is byte-for-byte unchanged, fragments included — `plan_land::the_report_writes_nothing`.
- An empty and an absent pending directory both succeed — `plan_land::nothing_to_land`.

## Tasks

- [ ] Add the command file in report mode, reading through the record library.
- [ ] Resolve the order and print it before the drift.
- [ ] Implement the three drift classes.
- [ ] Write the case that proves no history is read, using a version control that refuses to run.
- [ ] Add the manual page entry.

## Rabbit holes

- Ordering by the commit that added the fragment because the exemplar does — escape: that exemplar
  assumes a review flow over full clones, and the charter names history as a store this method may not
  lean on.
- Repairing a closed dependency by dropping the edge — escape: report it; a dependency is a claim.
- Landing while the report is being written because both halves are obvious — escape: the writing half
  is the next story, and the split is what makes it reviewable.

## Done when

A person can see the whole of what a drain would do, in order, with every drift named, and can prove
by inspection that nothing was written and no history was read.

## Revisions

None.

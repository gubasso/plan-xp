# 027 — The Gate Requires an Event for Every Lane State

## Goal

A lane change made by editing a file instead of by running the verb fails the gate, which is the
strongest claim a tool can actually make about how the record was written.

## Example

```console
$ git diff --stat
 docs/plan/lanes/todo.yml   | 8 --------
 docs/plan/lanes/doing.yml  | 8 ++++++++

$ plan validate
docs/plan/lanes/doing.yml   failure  013 sits in doing; its last event says todo
                                     use `plan move`, or append the event that happened
$ echo $?
1
```

Today the record cannot tell a transition that was performed from a block somebody dragged between
two files.

## Core

The invariant, and only the invariant: no accepted record contains an entry whose journal disagrees
with the lane it sits in. Whether the CLI produced the bytes is unprovable and is not claimed.

An entry with no journal at all predates the journal and passes. Half a history is the one state the
gate refuses to invent its way out of.

## In scope

- The promotion: the disagreement 024 reports as a warning becomes a failure, in the class that
  already means the record cannot express something correctly and no tool can decide it.
- The grandfathering rule, stated once and gated: an entry with no journal file is accepted, an entry
  with a journal is held to it, and there is nothing in between. That is what lets this project's
  eight closed entries and every already-adopted record survive the commit that turns the gate on.
- The closing agreement: when an entry in `closed.yml` has a journal, its last event names `closed`
  and carries the same date as the `closed` field.
- The diagnostic says both sides — the lane the entry sits in and the lane its last event names — and
  offers the two repairs, because the tool cannot know which of the two is the truth.
- The hole, written down where the other uncheckable things are: deleting a journal file returns an
  entry to grandfathered, and no gate can distinguish that from an entry that never moved. It is
  visible in a diff, which makes it a review responsibility, and it is stated as one.
- `plan doctor`, when it exists, is not involved. This is a record check, not an environment check.

## Out of scope

- Repairing a disagreement. The writer would have to invent an instant, and an invented instant is
  the number this whole epic exists to avoid.
- Backfilling this project's closed entries so the gate applies to everything. There is no honest
  source for those five dates, and a plausible one would be indistinguishable from a measured one.
- Proving the verb was used. `--no-commit`, a hand-appended event, and a scripted append all produce
  a record this gate accepts, and that is correct: the invariant is about the record, not about the
  keystrokes.
- Checking that the journal agrees with git. Corroboration is optional by design, and a check that
  requires history would reintroduce the shallow-clone problem through the back door.
- A second lane-derived check. Ranking is already gated, and this story adds one invariant.

## Governed by

- `docs/decisions/ADR-0022-a-lane-transition-is-a-recorded-event.md` — the decision, and the reason
  the enforceable claim is about the record rather than about the writer.
- `docs/explanation/validation.md` — the three diagnostic classes, and the argument for which facts
  warn and which fail.
- `docs/reference/transition-journal.md` — the shape the last event is read out of.
- `docs/reference/diagnostics.md` — the exit codes, and the wording convention for a failure that
  names two sides.
- `docs/explanation/plan-record.md` — lane membership as the workflow state, which is the fact this
  invariant binds to the journal.

## Amends

- `docs/explanation/validation.md` — the invariant, its class, and why it cannot be repaired.
- `docs/reference/diagnostics.md` — the failure, its message, and the two repairs it offers.
- `docs/explanation/plan-record.md` — an entry's lane and its journal are one fact checked in two
  places.

## Acceptance

- An entry whose last event names its lane passes — `plan_gate::agreement_passes`.
- An entry moved by hand fails, naming both lanes — `plan_gate::hand_move_fails`.
- An entry with no journal file passes — `plan_gate::grandfathered_passes`.
- A closed entry whose last event is not `closed` fails — `plan_gate::closing_event_required`.
- A `closed` field disagreeing with its closing event's date fails —
  `plan_gate::close_date_agreement`.
- The failure exits 1, and the record is unmodified afterwards — `plan_gate::never_repairs`.
- This project's own record passes with its eight grandfathered entries — the `plan-linter-self`
  hook.
- The worked example carries an entry with a journal and one without, and passes — the
  `plan-linter-example` hook.

## Tasks

- [ ] Promote the check to the failure class.
- [ ] Implement the grandfathering rule as one condition, not as a list of exempt ids.
- [ ] Implement the closing agreement check.
- [ ] Write the diagnostic naming both sides and both repairs.
- [ ] Give the worked example one journal, so the gate has something to pass on.
- [ ] Write the cases, including the grandfathered one.

## Rabbit holes

- Exempting ids by listing them — escape: a list is a second store of which entries are old, and it
  is wrong the day somebody adds an entry to it.
- Adding a repair mode because the failure is annoying during the transition period — escape: the
  repair would guess an instant, and grandfathering already covers the only legitimate case.
- Making the check consult git to decide who is right — escape: that is the design this epic
  replaced, arriving as a tiebreaker.
- Failing an entry that has a journal file with zero lines — escape: an empty file is a defect 024
  already reports as malformed, not a grandfathered entry.

## Done when

A lane change that did not record an event fails the gate with a message naming both sides, an entry
that predates the journal still passes, no failure in this class is repairable, and the one way
around it is written down where a reviewer will read it.

## Revisions

None.

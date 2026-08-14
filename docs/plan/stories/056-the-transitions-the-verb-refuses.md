# 056 — The Transitions the Verb Refuses

## Goal

Every change to an entry that is not a lane move has a stated answer, so a caller meets a decision
rather than a refusal nobody wrote down.

## Example

```console
$ plan move 003 --to todo
plan: error: move: 003 is closed, and reopening is not a transition this verb performs
$ echo $?
2
```

Today that refusal is correct and unexplained: no document says whether reopening is unsupported,
deferred, or forbidden, and a reader cannot tell which.

## Core

An issue tracker's operations are the survey: open, close, reopen, retitle, re-estimate, relabel,
transfer, delete. This method performs one of them and refuses the rest silently. Each needs an
answer — performed, refused with a reason, or a hand edit the record accepts — and the answers
belong together because a reader asks the question as a set.

## In scope

- Reopening: what a closed entry becomes when work resumes, and what happens to `outcome`, `closed`,
  and the closing event already in the journal. The three cannot all be right at once, which is what
  makes this a decision rather than a gap.
- The operations `move` does not perform, each stated once with its answer: retitling, re-estimating,
  relabelling, changing `needs`, and changing `epic`. A hand edit the gate accepts is a legitimate
  answer and is written down as one.
- Deletion, and why it is not a transition. An entry that should never have existed and an entry that
  was cut are different, and `cut` already answers the second.
- Transfer between projects, refused with the reason: an id is unique to one record, and a second
  record's ids are not knowable from here.
- The refusals `move` already performs, gathered where a reader looks — the reopen among them — so
  the verb's boundary is one list rather than a discovery per error message.
- `docs/reference/entry-operations.md` — the table a reader consults, one row per operation.

## Out of scope

- Implementing reopening. This story decides what it means; a verb that performs it is separate work
  and may turn out not to be wanted.
- A general edit verb. Every field a hand edit changes is already gated, and a verb that wrapped one
  would be a second way to do what an editor does well.
- Changing what `cut` and `reshaped` mean. Both are settled and neither is a deletion.
- Deriving any of this from an issue tracker's model. The survey is evidence for what a reader will
  expect, not a specification to copy.

## Governed by

- `docs/decisions/ADR-0004-the-linter-may-write-the-record.md` — the line a writer may not cross, and
  why lane membership is a human decision.
- `docs/decisions/ADR-0022-a-lane-transition-is-a-recorded-event.md` — why an instant is stated
  rather than derived, which is what makes a discarded close date a lie rather than a gap.
- `docs/explanation/transition-journal.md` — the two halves that must agree, and the grandfathering
  rule a reopened entry would have to satisfy.
- `docs/explanation/plan-record.md` — what the lanes mean and why `closed` is terminal.
- `docs/explanation/stories-and-estimation.md` — `cut` and `reshaped`, and what each delivers.

## Amends

- `docs/reference/entry-operations.md` — new: one row per operation, with its answer.
- `docs/explanation/command-surface.md` — `move`'s boundary, stated rather than discovered.
- `docs/reference/diagnostics.md` — the refusals and the class each belongs to.
- `share/init/AGENTS.md` — an adopting project learns which changes are verbs and which are edits.

## Acceptance

- Every operation in the reference table has an answer, and none says "not yet decided" —
  `entry_operations::every_row_is_answered`.
- The refusals the verb performs match the table — `plan_move::refusals_match_the_reference`.
- A reopened entry's stated meaning is consistent with the journal invariant, or the table says
  reopening is refused and why — reviewed, and stated as a review responsibility.
- The shipped method names which changes are verbs and which are edits —
  `method::names_the_edit_boundary`.

## Tasks

- [ ] Survey the operations an issue tracker exposes and reduce them to the ones this record can have.
- [ ] Decide reopening, including what happens to the closing event.
- [ ] Write the reference table.
- [ ] Gather the verb's refusals and gate them against the table.
- [ ] Teach the boundary in the shipped method.

## Rabbit holes

- Designing a general edit verb because the table has several rows saying "edit the file" — escape:
  that is the answer, and a verb that wrapped an editor would be a second way to do one thing.
- Copying an issue tracker's state machine because it is familiar — escape: this record has five
  lanes and an outcome, and a model built for assignees and milestones answers questions nobody here
  is asking.

## Done when

A reader can look up any change to an entry and find what the method says about it, and every
refusal the verb performs is one the reference already stated.

## Revisions

None.

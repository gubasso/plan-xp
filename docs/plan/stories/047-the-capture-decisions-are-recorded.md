# 047 — The Capture Decisions Are Recorded

## Goal

Three decisions are on the record before the code that assumes them: that a concurrent capture is a
lane delta rather than a copy of the record, that the drain orders by an instant the capture stated
rather than by repository history, and that the program mints the identity.

## Example

```text
docs/decisions/ADR-0034-a-concurrent-capture-is-a-lane-delta.md
docs/decisions/ADR-0035-the-drain-orders-by-the-instant-the-capture-stated.md
docs/decisions/ADR-0036-the-program-mints-the-identity.md
```

Today the obvious reading of the prior art points at repository history for the ordering, and nothing
on the record says why this project may not follow it.

## Core

Each record carries the options it beat and the reason each lost. Two of them lost to a rule this
project already accepted, so the records cite it rather than re-deriving it, and the one option that
is genuinely attractive is argued rather than dismissed.

The prior art comes in as substance with its citations beside it. A reader who never opens a link
still learns what the borrowed idea was.

## In scope

- `ADR-0034`, the shape: a capture is a lane delta, not a copy. Beaten — a parallel snapshot of the
  plan directory, because only the lane files, the open questions, and the id counter are contested
  and everything else is already additive; git worktrees, which isolate a whole tree over one
  contested file and cannot be seen in one place; a merge driver, because one that resolves a rank is
  a machine choosing priority. Carries the three exemplars: per-fragment news files deleted at build,
  an addition phase separated from a consumption phase, and per-note files written so that many
  developers can target one branch without merge conflicts.
- Two bounds fixed in the same record: the pending directory is created on demand and its absence is
  legal, and a fragment may target the two planning lanes only, because landing into a work lane is a
  transition that owes a journal event no capture can honestly write.
- `ADR-0035`, the ordering: the drain orders by an instant the capture stated. Beaten — the
  topological-history rule, on the premise mismatch and on the charter no-go; filesystem timestamps,
  which a checkout does not preserve; a counter file, which is both a second store and the contested
  file this end state exists to remove; and fractional indexing, which converges concurrent inserts
  automatically and arbitrarily while this record's rank is a claim. The clock-skew cost is stated.
- `ADR-0036`, the minting: the program writes both files. Beaten — a documented convention plus a
  template copy, which is the status quo and is what makes agreement a person's duty; a hook that
  repairs a filename after the fact.

## Out of scope

- Any schema, verb, or gate. This story writes decisions and nothing that depends on them.
- The optional companion decision. That is a separate record under a separate story, because it is a
  boundary rule rather than a capture mechanism.
- Naming the drain verb as a decision. A name is not hard to reverse while the verb is unshipped.

## Governed by

- `docs/decisions/template.md` — the five sections and the one-status rule.
- `docs/decisions/ADR-0022-a-lane-transition-is-a-recorded-event.md` — the precedent that decides the
  ordering: the record states an act and git witnesses it.
- `docs/decisions/ADR-0024-a-transition-journal-is-one-stream-per-entry.md` — what a lane change owes,
  which is why a fragment may not target a work lane.
- `docs/plan/charter.md` — the two no-gos this design has to argue itself inside.
- `docs/explanation/plan-record.md` — ranking as a claim, which is what rules out an automatic
  convergence.
- `docs/decisions/ADR-0016-the-repository-is-self-contained.md` — how borrowed knowledge arrives.

## Amends

- `docs/decisions/ADR-0034-a-concurrent-capture-is-a-lane-delta.md` — new: the shape and its two
  bounds.
- `docs/decisions/ADR-0035-the-drain-orders-by-the-instant-the-capture-stated.md` — new: the ordering
  and its stated cost.
- `docs/decisions/ADR-0036-the-program-mints-the-identity.md` — new: why a program writes both files.

## Acceptance

- Each record carries exactly one `Status` — `decisions::one_status`.
- Each is at or below 350 words — `decisions::within_budget`.
- Each names at least two considered options — `decisions::alternatives_recorded`.
- No record instructs a reader or a program to consult repository history —
  `decisions::the_drain_reads_no_history`.
- Every link resolves — the `lychee-system` hook at `pre-push`.

## Tasks

- [ ] Write `ADR-0034`, carrying the three exemplars as substance with citations.
- [ ] Fix the two bounds in that record rather than leaving them to the schema.
- [ ] Write `ADR-0035` and argue the convergent-ordering option rather than dismissing it.
- [ ] Write `ADR-0036`.
- [ ] Add the case that proves no record sends anybody to the history.

## Rabbit holes

- Following the exemplar's ordering rule because it is the obvious answer — escape: its premise is a
  review flow over full clones, and this method assumes a documentation directory and nothing else.
- Hiding the clock-skew cost because it weakens the record — escape: state it, and state why the
  record's non-canonical-order rule absorbs it.
- Deciding the verb name here — escape: the story that ships the verb names it.

## Done when

Three records are accepted, a reader can tell why the history-derived ordering was refused by this
project specifically, and no code in this repository yet assumes any of it.

## Revisions

None.

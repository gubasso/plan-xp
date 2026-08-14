# 046 — Two Sessions Capture Without Waiting

## Goal

Two sessions, or two people, each add work to the plan without either one waiting on the other, and a
later act reconciles what they wrote into one ranked record — with every conflict that mattered
reported rather than silently merged.

## Example

Today both sessions edit the same lane file, and the second to finish resolves a conflict by hand in
a file whose order is a claim somebody made.

```console
$ plan new story "rate limit the search endpoint" --epic hardening-c4d1 --points 2
docs/plan/stories/rate-limit-the-search-endpoint-a7f3.md
docs/plan/pending/rate-limit-the-search-endpoint-a7f3.yml

$ plan land
backlog  rate-limit-the-search-endpoint-a7f3   bottom
todo     drop-the-legacy-header-9b21           after audit-the-headers-4c88
plan: drift: drop-the-legacy-header-9b21 needs audit-the-headers-4c88, which closed
2 landed, 2 fragments removed
```

Neither capture touched a lane file, and the drift was reported to a person rather than resolved by a
program.

## Core

A capture states a delta, never a copy. The fragment carries where an entry wants to land and nothing
the lane files already hold, so two captures cannot contradict each other about anything except a
position — and a position is the one thing a person decides.

The drain reports before it writes, and what it cannot resolve it names. An ordering nobody chose is
worse than a landing that stops, because a rank in this record is a claim and a program that invents
one has put words in a reviewer's mouth.

## Out of scope

- Automatic conflict resolution of any kind. Every conflict this end state can encounter is a rank or
  a dependency, and both are human claims.
- A rank a machine computes. The drain appends legally; making the result good is a separate act a
  person performs and reads the diff of.
- A second copy of the record under any name. A fragment holds a delta and is deleted when it lands.
- A fragment that moves an entry between lanes. That is a transition, it owes a journal event, and
  the verb that performs it already exists.
- Any invocation of the operator's version control by the program. The drain reads the record and
  nothing else.
- Reporting unlanded work through the verbs that answer what to start. Those answer from a record
  somebody ranked, and a fragment has not been ranked by anyone.

## Governed by

- `docs/explanation/plan-record.md` — ranking as a claim rather than a computation, and the rule that
  a legal order somebody chose is never normalised.
- `docs/explanation/validation.md` — the writer's four guarantees, which the drain inherits as the
  third verb that writes a record a person maintains.
- `docs/decisions/ADR-0022-a-lane-transition-is-a-recorded-event.md` — the record states an act and
  git witnesses it, which is why the drain may not order by repository history.
- `docs/decisions/ADR-0004-the-linter-may-write-the-record.md` — the terms a program writes under.
- `docs/plan/charter.md` — the no-go against a second store, and the explicit exclusion of repository
  history from what this method may lean on.
- `docs/explanation/host-integration.md` — the single assumption, which is what keeps a version
  control choice outside the method.
- `docs/decisions/ADR-0016-the-repository-is-self-contained.md` — how the prior art behind this design
  is carried, and what an outbound link may be relied on for.

## Amends

- `docs/explanation/plan-record.md` — why a delta is not a second store, and where a pending capture
  sits in the record.
- `docs/explanation/validation.md` — the third writing verb, and why the pending gate is shaped
  unlike the lane gate.
- `docs/explanation/command-surface.md` — the shipped verb list and the split between the drain's two
  halves.
- `docs/reference/plan-zone-layout.md` — the pending directory, created on demand.
- `docs/reference/diagnostics.md` — the drift classes and the modes table.
- `docs/AGENTS.md` — the rule-ownership row for the new guide.
- `share/init/AGENTS.md` — the method an adopting project reads.
- `AGENTS.md` — the rule that an implementation ends at a gate, however it was committed.

## Done when

A capture writes a story document and a fragment whose id no person typed; the drain orders, reports
drift, appends, and deletes, and a record with nothing to land comes out byte-for-byte unchanged; the
linter passes a story document that only a fragment claims and fails one that nothing claims; the
pending schema is gated by a hook, by the test recipe, and by a fragment in the worked example; this
project's own record carries the state; and an adopting project's method document teaches capture and
drain with no checkout of this repository.

## Revisions

None.

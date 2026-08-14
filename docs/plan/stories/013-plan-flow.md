# 013 — `plan flow`

## Goal

Three diagnostics the lane files cannot hold — story age, review dwell, and rework rounds — become
readable from the transition journal.

## Example

```console
$ plan flow
id   age    dwell   rework
004  12d    —       0
006  31d    4d      2

$ plan flow --lane review
id   dwell
006  4d
```

Today none of the three exists, because a lane file says where an entry is and not when it arrived.

## Core

Each measure is a fold over one entry's event stream. An entry whose journal starts later than its
first move reports what the journal holds and says from when, rather than inventing the part that
predates it.

## In scope

- Story age, from the first event entering `doing`.
- Review dwell, from entry and exit pairs on `review`.
- Rework rounds, from entries into `doing` beyond the first.
- An entry with no journal reported as unmeasured with that reason, not as zero.
- `--lane`, restricting the report to one lane's measure.
- Read-only and local. The verb touches no remote and reads no commit.

## Out of scope

- Storing any of the three. They are derived on every call.
- Gating on any of them. A slow story is information, not a failure.
- Reading commit metadata for any purpose. A squash collapses the transitions this measures, so a
  number taken from history is wrong and looks right.
- A fourth measure. Each one lands with a reason to read it.

## Governed by

- `docs/decisions/ADR-0022-a-lane-transition-is-a-recorded-event.md` — why the source is the journal
  and not the log.
- `docs/decisions/ADR-0024-a-transition-journal-is-one-stream-per-entry.md` — the per-entry stream
  each measure folds over.
- `docs/explanation/plan-record.md` — the unresolved item naming these three, and why the lane files
  hold none of them.
- `docs/reference/glossary.md` — the definition of each measure, so the verb and the glossary cannot
  disagree.
- `docs/reference/diagnostics.md` — a view never gates, and unmeasured is a report rather than an
  error.

## Amends

- `docs/explanation/command-surface.md` — the shipped verb list.
- `docs/explanation/plan-record.md` — the unresolved item saying no verb reads history.
- `docs/reference/diagnostics.md` — the verb, and its unmeasured behaviour.
- `man/plan.1.scd` — one verb leaves the unimplemented list.

## Acceptance

- Age is measured from the first event entering `doing` — `plan_flow::age_from_first_doing`.
- Rework counts entries into `doing` beyond the first — `plan_flow::rework_counts_returns`.
- Dwell pairs entry and exit on `review` — `plan_flow::dwell_pairs`.
- An entry with no journal is unmeasured with its reason, never zero —
  `plan_flow::no_journal_is_unmeasured`.
- The numbers are identical in a `--depth 1` clone — `plan_flow::survives_a_shallow_clone`.
- No measure changes the exit code — `plan_flow::never_gates`.

## Tasks

- [ ] Fold the three measures over the journal.
- [ ] Add `--lane` and the unmeasured report.
- [ ] Write the shallow-clone case that proves the numbers do not move.

## Rabbit holes

- Falling back to the close date when a journal is short — escape: that is a number that is wrong and
  looks right, and the unmeasured report exists to avoid it.
- Reaching for commit dates to fill a gap — escape: the journal is the source, and a gap in it is a
  fact about the record rather than a prompt to guess.

## Done when

The three measures read from the journal alone, a shallow clone reports the same numbers as a full
one, and none of them affects an exit code.

## Revisions

- 2026-08-14: rewritten onto the transition journal when ADR-0022 made a lane change a recorded
  event, so the three measures no longer degrade on a shallow clone and the per-measure unknown they
  needed is gone.

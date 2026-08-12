# 013 — `plan flow`

## Goal

Three diagnostics the record cannot hold — story age, review dwell, and rework rounds — become
readable from repository history.

## Example

```console
$ plan flow docs/plan
id   age    dwell   rework
004  12d    —       0
006  31d    4d      2

$ plan flow docs/plan          # shallow clone
age:    unknown — history truncated at 2026-08-01
dwell:  unknown — history truncated at 2026-08-01
rework: unknown — history truncated at 2026-08-01
```

Today none of the three exists, and the record cannot hold them because each is a fact about when a
line moved rather than about what it says.

## Core

Each measure degrades to unknown with its reason on a shallow clone, rather than inventing a number
from truncated history. None of them gates anything.

## In scope

- Story age, from the first entry into `doing.yml`.
- Review dwell, from entry and exit pairs on `review.yml`.
- Rework rounds, from entries into `doing.yml` beyond the first.
- Shallow-clone detection, and a per-measure unknown carrying the truncation date.
- Read-only and local. The verb touches no remote.

## Out of scope

- Storing any of the three. They are derived, and a stored copy would be a second history.
- Gating on any of them. A slow story is information, not a failure.
- A fourth measure. Each one lands with a reason to read it.

## Governed by

- `docs/explanation/plan-record.md` — the unresolved item naming these three, and why the record
  holds none of them.
- `docs/reference/glossary.md` — the definition of each measure, so the verb and the glossary cannot
  disagree.
- `docs/reference/diagnostics.md` — a view never gates, and unknown is a report rather than an error.

## Amends

- `docs/explanation/command-surface.md` — the shipped verb list.
- `docs/explanation/plan-record.md` — the unresolved item saying no verb reads history.
- `docs/reference/diagnostics.md` — the verb, and its unknown behaviour.
- `man/plan.1.scd` — one verb leaves the unimplemented list.

## Acceptance

- Age is measured from the first entry into `doing` — `plan_flow::age_from_first_doing`.
- Rework counts entries into `doing` beyond the first — `plan_flow::rework_counts_returns`.
- Dwell pairs entry and exit on `review` — `plan_flow::dwell_pairs`.
- A shallow clone reports unknown per measure with the truncation date —
  `plan_flow::shallow_is_unknown`.
- No measure changes the exit code — `plan_flow::never_gates`.

## Tasks

- [ ] Implement the three history reads.
- [ ] Add shallow detection and the per-measure unknown.
- [ ] Build a shallow fixture and write the degradation case.

## Rabbit holes

- Inferring age from the close date when history is short — escape: that is a number that is wrong
  and looks right.
- Reporting one unknown for the whole verb — escape: the three degrade differently, which is what
  Q-002 established.

## Done when

The three measures read from history, each degrades independently and says why, and none of them
affects an exit code.

## Revisions

- Inherited from draft id 013.

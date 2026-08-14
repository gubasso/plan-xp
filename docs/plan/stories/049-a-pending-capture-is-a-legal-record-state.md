# 049 — A Pending Capture Is a Legal Record State

## Goal

The record library reads the pending fragments and the linter judges them, so a story document
waiting on a drain passes the gate while one that nothing claims still fails.

## Example

```console
$ plan validate docs/plan
plan: docs/plan/stories/audit-the-headers-4c88.md: no entry and no fragment names this document
plan: docs/plan/pending/drop-the-legacy-header-9b21.yml: epic 'retired-epic-0f31' has no document
plan: 41 entries, 3 pending, 2 failures
```

Today the first of those is the only outcome available: a story document with no lane entry is a
failure, whether or not a capture is waiting to land it.

## Core

One library reads the record, and the pending directory is part of the record. A second parse would
be a second opinion about the same files, and the whole reason the library exists is that a verb and
the linter cannot be allowed to disagree.

A fragment is a claim on a document, checked in both directions the way the filename agreement
already is. What it may not do is become visible to the verbs that answer what to start, because
those answer from an order somebody chose and nobody has ranked a fragment.

## In scope

- The pending scan in the record library, reporting through the sink the caller supplies.
- A story document with no lane entry becomes a failure only if no fragment claims its id.
- An id appearing in both a fragment and a lane file is a duplicate.
- A fragment whose entry id matches no story document is a failure.
- A fragment's epic, needs, and position targets must each resolve, and a position naming an entry in
  a different lane than the fragment claims is reported.
- The census counts fragments and says so.

## Out of scope

- Landing anything. This story reads and judges; the drain is two stories away.
- Making a pending entry eligible, or visible to the verbs that answer what to start or what an epic
  contains. A verb reporting unlanded work would answer from a record nobody ranked.
- Ranking rules over fragments. A fragment has no position in a lane until it lands.
- Counting a pending entry's points toward an epic's arithmetic.

## Governed by

- `docs/plan/stories/031-the-record-library-answers-eligibility-and-order.md` — the library as the
  single reader, and the sink that lets a caller decide what a defect means.
- `docs/decisions/ADR-0034-a-concurrent-capture-is-a-lane-delta.md` — what a fragment is, and the two
  bounds the judgments enforce.
- `docs/explanation/validation.md` — the three diagnostic classes a new failure joins, and the
  parsing budget the scan stays inside.
- `docs/explanation/plan-record.md` — eligibility as a predicate over the record, which a fragment
  may not enter.
- `docs/reference/diagnostics.md` — the check list a reader consults.

## Amends

- `docs/explanation/plan-record.md` — where a pending capture sits, and why it is not a second store.
- `docs/explanation/validation.md` — the new cross-file facts and which half owns each.
- `docs/reference/diagnostics.md` — the new checks and the census line.

## Acceptance

- A story document claimed only by a fragment passes — `check_plan_content::pending_claims_a_document`.
- A story document nothing claims still fails — `check_plan_content::orphan_story_still_fails`.
- An id in both a fragment and a lane file is reported once — `check_plan_content::pending_id_collides`.
- A fragment naming no document fails — `check_plan_content::pending_names_a_document`.
- A dangling epic or position target is reported —
  `check_plan_content::pending_references_resolve`.
- The library answers the pending set to any caller, not only to the gate —
  `record::pending_reaches_every_reader`.
- No pending entry is eligible — `record::pending_is_not_eligible`.
- The census reports the count — `plan_validate::reports_a_census`.

## Tasks

- [ ] Add the pending scan to the record library, reporting through the sink.
- [ ] Rewrite the orphan-document judgment to consult the fragments.
- [ ] Add the duplicate, dangling-reference, and both-directions checks.
- [ ] Extend the census.
- [ ] Write the case that proves a fragment never reaches the eligible set.

## Rabbit holes

- Parsing the fragments in the linter because that is where the judgments are — escape: the library
  parses and the caller judges, which is the split that already exists.
- Letting a fragment carry a position into a lane it does not claim — escape: report it; the drain
  cannot honour it and a silent reinterpretation is a rank nobody chose.
- Showing pending work in the verb that answers what to start, because it seems helpful — escape:
  that verb's value is that its answer is already legal.

## Done when

The linter accepts a record whose story documents are partly pending, fails one whose documents are
orphaned, reports every dangling reference a fragment carries, and no verb that answers from the
record has learned about fragments at all.

## Revisions

None.

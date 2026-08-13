# 032 — `plan epic`

## Goal

Naming one epic prints its execution plan: what serves it, what the edges require, what is startable
now, and where each story document is.

## Example

```console
$ plan epic 029
029  an-epic-resolves-to-its-execution-plan   0/17 pts   7 open

eligible now
  030  chore  2  backlog  docs/plan/stories/030-the-machine-format-and-the-cached-plan.md
  031  story  3  backlog  docs/plan/stories/031-the-record-library-answers-eligibility-and-order.md

blocked
  032  story  3  backlog  needs 007 030 031        007 serves 001
  033  story  3  backlog  needs 032

$ plan epic
001  the-plan-record-answers-questions
002  the-dashboard-answers-four-questions
029  an-epic-resolves-to-its-execution-plan
```

Today the same answer is a grep for the id, a read of five lane files, and arithmetic by hand.

## Core

Membership is searched from the entries and never read from the document. The order is the graph's
under a filter, so an entry the edges leave free keeps its record position, and the epic contributes
selection and nothing else.

A prerequisite that serves another epic or none appears in the plan, marked by what it serves. A plan
that hides an entry the work waits on cannot be executed.

## In scope

- One epic id as the argument, resolved against `epics/`, with an unknown id a usage error.
- Members by search, their transitive prerequisites, and a mark on each saying which epic it serves.
- Eligible and blocked as two groups, with each blocked entry naming the ids it waits on.
- Points closed over points total, counting `done` only, `cut` in the denominator alone, and
  `reshaped` through its successor.
- The story document path for every entry in the plan.
- A bare invocation listing the epic ids and their slugs.
- `--help` naming the verb that answers the other question, so the near-identical name is a signpost
  rather than a trap.

## Out of scope

- Inlining a story document. The plan names paths.
- A recommendation of which eligible entry to take. That is the caller's judgment.
- Reading the epic document for a member list. It has none.
- An epic's own completion status. Closed out is derived on every read, and done is what the
  document's `Done when` answers.
- A machine format. The flag is 033, and shipping half of it here would freeze a shape no schema has
  judged.
- Writing anything. This verb is a read.

## Governed by

- `docs/decisions/ADR-0005-an-epic-is-a-field-and-a-document.md` — one-way membership, ids shared
  across stories and epics, and the rule that an epic is not a sequencing fact.
- `docs/decisions/ADR-0029-one-verb-resolves-one-epic-and-another-summarises-them-all.md` — the split
  this verb sits on, and what the bare invocation may do without becoming the other verb.
- `docs/explanation/plan-record.md` — eligibility, the ranking rules, and why closed out is not done.
- `docs/explanation/stories-and-estimation.md` — which outcomes deliver, and how `reshaped` counts.
- `docs/explanation/command-surface.md` — the verb frame, zone resolution, and the three exit codes.
- `docs/explanation/terminal-rendering.md` — the toolkit this output draws through, and the rule that
  the structure survives a pipe.

## Amends

- `docs/explanation/command-surface.md` — the shipped verb list, and what this verb does not do.
- `docs/explanation/plan-record.md` — the cost of one-way membership is now paid by a verb.
- `docs/guides/running-an-epic.md` — the grep becomes the verb.
- `docs/reference/diagnostics.md` — the modes table and the verb's exit behaviour.
- `man/plan.1.scd` — the synopsis and one command entry.

## Acceptance

- A member's prerequisite outside the epic appears, marked — `plan_epic::outside_prerequisites`.
- Eligible and blocked partition the plan, and each blocked entry names its unclosed ids —
  `plan_epic::eligible_and_blocked`.
- A `cut` member counts in the denominator alone — `plan_epic::cut_arithmetic`.
- A `reshaped` member counts through its successor — `plan_epic::reshaped_arithmetic`.
- An epic with no members exits 0 and reports zero — `plan_epic::empty_epic`.
- An entry blocked by an open question is not reported as eligible — `plan_epic::question_blocking`.
- Entries the edges leave unordered keep record position — `plan_epic::ties_keep_position`.
- An unknown id exits 2 and names the directory searched — `plan_epic::unknown_id_is_usage`.
- A bare invocation lists the epic ids and exits 0 — `plan_epic::bare_lists_ids`.
- `--help` names the rollup verb — `plan_epic::help_names_the_other_verb`.
- Stripping the escapes leaves the plan readable — `plan_epic::survives_a_pipe`.

## Tasks

- [ ] Parse the verb's own arguments before resolving the zone, which rejects a leading dash.
- [ ] Search the lane files for the id and close over the prerequisites.
- [ ] Draw the groups through the toolkit from 007.
- [ ] Write the arithmetic cases and the outside-prerequisite case.

## Rabbit holes

- Filtering the plan to members because the epic names them — escape: a member's prerequisite is part
  of the work and its absence makes the plan false.
- Ordering by epic membership so members sit together — escape: an order chosen by kinship is
  priority, which the record reserves for a person.
- Reporting an epic whose members are all closed as stale — escape: it is finished, and completion is
  derived.

## Done when

The verb answers against this project's own record and against the worked example by naming its
directory, every number it prints traces to the record it read, and no plan it produces omits an
entry the work waits on.

## Revisions

None.

# 031 — The Record Library Answers Eligibility and Order

## Goal

Every reader of the record gets the same answer to what is blocked, what order the edges impose, and
where a story document is, because one library computes each.

## Example

```console
$ plan next
013  Plan Flow  3pt  docs/plan/stories/013-plan-flow.md
plan: warning: 013 is blocked by Q-002
```

Today `plan::record::eligible` consults `BLOCKED_OF`, which only `check-plan` fills, so a view
outside the linter reports a blocked entry as startable.

## Core

One implementation per derived fact. A consumer that needs the story path, the summary, the blocking
set, or a topological order calls the library rather than building it, so two readers cannot
disagree about the same record.

## In scope

- `SUMMARY_OF`, kept by the scan rather than discarded with `note` and `tags`.
- `BLOCKED_OF`, filled by the scan from the open-questions `Blocks:` lines, so eligibility means the
  same thing everywhere. The linter keeps its own diagnostics about those lines and stops owning the
  parse.
- A story-path helper, replacing the derivation each consumer currently spells out.
- A topological order over the `needs` edges, and the set of entries eligible with no unclosed
  dependency, both offered as library calls.
- Ties broken by record position, never by kinship or by any other invented rank.

## Out of scope

- A new field on a lane entry. Everything here is derived from what the record already carries.
- Moving the linter's diagnostics into the library. The scan reports through the sink the caller
  supplies, and the caller decides whether a defect is a failure or a note.
- A rendering. This story ships no output of its own.
- A cache of any computed order. The record is read on every call.

## Governed by

- `docs/explanation/command-surface.md` — why one library is the single reader, and the sink a caller
  supplies to decide what a defect means.
- `docs/explanation/plan-record.md` — eligibility as a predicate over `needs` and open questions, and
  the rule that blocked is derived rather than stored.
- `docs/explanation/validation.md` — the three diagnostic classes and the dependency-free parsing
  budget the library stays inside.
- `docs/reference/story-headings.md` — the filename agreement in both directions that the path helper
  must reproduce.

## Amends

- `docs/explanation/command-surface.md` — the library's responsibilities, and that eligibility is one
  of them.
- `docs/explanation/plan-record.md` — blocked is derived by the library rather than by whichever
  program happens to parse the questions.

## Acceptance

- A blocked entry is ineligible to a verb, not only to the linter —
  `record::blocking_reaches_every_reader`.
- A summary survives the scan — `record::summary_is_kept`.
- The path helper agrees with the linter's filename check in both directions — `record::story_path`.
- A known graph yields a known topological order — `record::topological_order`.
- Entries the graph leaves unordered keep record position — `record::ties_keep_position`.
- A cycle is reported through the sink rather than looping — `record::cycle_is_reported`.
- The linter's diagnostics about a malformed `Blocks:` line are unchanged —
  `check_plan_content::blocks_grammar`.

## Tasks

- [ ] Keep `summary` in the scan and add the assoc array.
- [ ] Move the `Blocks:` parse into the scan and leave the linter's judgments where they are.
- [ ] Add the path, order, and eligible-set helpers.
- [ ] Repoint `next` and the linter at the helpers rather than their local derivations.
- [ ] Write the cases, including the one that proves a verb now sees a blocked entry.

## Rabbit holes

- Moving the linter's failure decisions into the library along with the parse — escape: the parse
  moves, the judgment stays with the sink.
- Adding a cached order keyed on the record — escape: the scan is already one pass and the record is
  small.

## Done when

A verb and the linter reach the same eligibility answer through one call, no consumer derives a story
path by hand, and the order every later view draws comes from one implementation.

## Revisions

None.

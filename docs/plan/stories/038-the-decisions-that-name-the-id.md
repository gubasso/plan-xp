# 038 — The Decisions That Name the Id

## Goal

Four decisions are on the record before any code assumes them: why a counter is forbidden where
allocation is concurrent, why an entry's id is its filename stem, why a story heading still repeats
it, and why the record widens its grammar before it narrows it.

## Example

```text
docs/decisions/ADR-0030-a-counter-is-forbidden-where-allocation-is-concurrent.md
docs/decisions/ADR-0031-a-plan-entry-is-named-by-its-filename-stem.md
docs/decisions/ADR-0032-a-story-heading-repeats-its-id.md
docs/decisions/ADR-0033-the-record-widens-its-grammar-before-it-narrows-it.md
```

Today the three-digit id is a convention the schema asserts and no record explains, so the next
reader cannot tell whether it was chosen or inherited.

## Core

Each record carries the options it beat, and the reasons those options lost are the ones that
actually decided it rather than the ones that read best afterwards. The governing rule names the case
where it does not apply, because a rule that cannot state its own boundary will be applied to the
decision records next.

## In scope

- `ADR-0030`, the governing rule: a counter is forbidden where allocation is concurrent. Beaten — a
  lock or a `next-id` file, which is the second store the charter forbids and which no lock spans two
  clones of; a timestamp id, which narrates when an entry was captured; a content hash as git-bug
  uses, which changes when the file changes and rots every edge naming it.
- `ADR-0031`, the grammar: an entry is named by its filename stem, `<slug>-<uid>`, with the uid four
  lowercase hex characters. Beaten — a bare random token, which teaches nothing in a `needs` list; a
  bare slug, under which two sessions naming the same work collide, which is the defect; `<uid>-<slug>`,
  which sorts a directory and a completion by the random half; reno's sixteen hex, on the arithmetic.
- `ADR-0032`, the heading: a story's H1 keeps repeating its id. The cited precedent is the schema's
  own justification for the `lane` key, which must equal the file basename so a pasted fragment stays
  self-describing.
- `ADR-0033`, the migration window: the record widens its grammar before it narrows it, and the
  window closes inside epic 037.

## Out of scope

- Any change to the schema, the linter, the library, or a record. This story writes decisions and
  nothing that depends on them.
- The decision-record numbering itself. `ADR-0030` names it as the case the rule excludes and leaves
  it alone.
- A record for the mint incantation. Which shell command produces four hex characters is a
  documentation choice a later story makes, not a hard-to-reverse decision.

## Governed by

- `docs/decisions/template.md` — the five sections, and the one-status rule every record here obeys.
- `docs/plan/charter.md` — the no-go against a second store, which is the reason a `next-id` file
  loses, and the no-go against leaning on repository history.
- `docs/explanation/plan-record.md` — membership as the filename and ranking as the sequence position,
  which is why an id may carry neither.
- `docs/decisions/ADR-0016-the-repository-is-self-contained.md` — the rule that borrowed knowledge
  arrives with the change and the link stays a citation, which is how the prior art is carried.
- `docs/decisions/ADR-0002-the-plan-record-is-lane-files.md` — the record as plain files, which bounds
  how clever an identifier may be.

## Amends

- `docs/decisions/ADR-0030-a-counter-is-forbidden-where-allocation-is-concurrent.md` — new: the
  governing rule and the case it excludes.
- `docs/decisions/ADR-0031-a-plan-entry-is-named-by-its-filename-stem.md` — new: the grammar and the
  retirement of the `slug` field.
- `docs/decisions/ADR-0032-a-story-heading-repeats-its-id.md` — new: the admitted redundancy.
- `docs/decisions/ADR-0033-the-record-widens-its-grammar-before-it-narrows-it.md` — new: the bounded
  migration window.

## Acceptance

- Each record carries exactly one `Status` — `decisions::one_status`.
- Each is at or below 350 words — `decisions::within_budget`.
- Each names at least two considered options — `decisions::alternatives_recorded`.
- `ADR-0030` names the decision records as the case its rule excludes —
  `decisions::the_counter_rule_names_its_exception`.
- Every link in the four records resolves — the `lychee-system` hook at `pre-push`.

## Tasks

- [ ] Write `ADR-0030` and state the exception in the same record as the rule.
- [ ] Write `ADR-0031`, including why the `slug` field goes with the grammar.
- [ ] Write `ADR-0032` against the `lane` key precedent.
- [ ] Write `ADR-0033` and bound the window explicitly.
- [ ] Add the case that proves the rule names its exception.

## Rabbit holes

- Arguing the uid length from first principles — escape: four hex is a guard against a collision the
  linter already reports, not a cryptographic claim; state that and stop.
- Extending the rule to the decision records because it reads universally — escape: `ADR-0030` says
  where it stops, and that sentence is the acceptance.
- Rewriting the prior art into the records at length — escape: the claim comes in, the link stays a
  citation.

## Done when

Four records are accepted, the rule reads as a rule rather than as the description of one file
format, a reader can tell which options lost and why, and no code in this repository yet assumes any
of it.

## Revisions

None.

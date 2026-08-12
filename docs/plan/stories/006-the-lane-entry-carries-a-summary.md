# 006 — The Lane Entry Carries a Summary

## Goal

A lane file says what its entries are, so a board renders and an agent triages without opening one
story document per row.

## Example

The entry stops being a row of identifiers.

```yaml
- id: "004"
  slug: plan-next-and-validate
  type: story
  points: 2
  needs: ["003"]
  epic: "001"
  summary: "Builds the verb frame — one entry point, one plan directory argument, three exit codes — and the first two verbs. next answers what to start in one parseable line, validate answers whether the record is coherent, and neither writes anything."
```

Today the same entry says `004`, `story`, `2`, and nothing a reader can act on.

## Core

One capped paragraph per entry, bounded by the schema, so the record answers on its own without the
summary growing into a second story document.

## In scope

- `share/schema/plan-lane.schema.json` gains `summary`: required on every entry, `minLength` 60,
  `maxLength` 400, and a pattern forbidding newlines and edge whitespace.
- `note`'s description is narrowed so the two fields divide by subject rather than by habit.
- `bin/check-plan` stops rejecting the field. It joins the `note | tags` skip case, because the
  schema owns every bound and an overlong summary breaks nothing at runtime.
- Every entry in the worked example, in `share/init/`, and in this project's own record gains one.
- ADR-0010 moves from `Proposed` to `Accepted`.

## Out of scope

- A title field. It restates the H1 and earns nothing, and it was rejected once already.
- Any linter check on the summary's content. The schema owns both bounds.
- Removing the summary from the story document. The story file stays the source of truth.

## Governed by

- `docs/decisions/ADR-0010-a-lane-entry-carries-a-capped-summary.md` — the cap, the floor, and the
  division from `note`.
- `docs/decisions/ADR-0002-the-plan-record-is-lane-files.md` — what the record is for, and why it
  holds ids rather than prose.
- `docs/decisions/ADR-0001-the-unit-is-a-story-in-one-file.md` — the story document stays the source
  of truth, which is what bounds this field to a restatement.
- `docs/explanation/validation.md` — the schema-owns-local-shape split that puts both bounds in the
  schema and none in the linter.

## Amends

- `docs/decisions/ADR-0010-a-lane-entry-carries-a-capped-summary.md` — status becomes `Accepted`.
- `share/schema/plan-lane.schema.json` — the field, its bounds, and the narrowed `note`.
- `docs/reference/lane-entry.md` — the field table gains a required row.
- `docs/reference/review-checklist.md` — writing a story includes writing its summary.

## Acceptance

- An entry with no summary fails — `check_plan_content::summary_required`.
- A summary of 401 characters fails and one of 400 passes — `check_plan_content::summary_cap`.
- A summary spanning two lines fails — `check_plan_content::summary_single_line`.
- The linter reports no unknown-field error for it — `check_plan_content::summary_accepted`.
- Every entry in every record this repository carries has one — `just test-schema`.

## Tasks

- [ ] Add the schema field and narrow `note`.
- [ ] Add `summary` to the linter's skip case.
- [ ] Backfill every entry in the example, the init payload, and this project's record.
- [ ] State the field and its division from `note` in the reference and the checklist.

## Rabbit holes

- Letting the summary be a folded YAML scalar so it wraps — escape: the linter parses a flat
  canonical subset, and a multi-line value would need a new parser for a cosmetic gain.
- Writing an unquoted summary — escape: a colon in an unquoted scalar is valid to the linter's awk
  and invalid to YAML, so the reference requires a double-quoted string.
- Growing the field into a specification because 400 characters felt tight — escape: the cap is the
  decision, and a story that needs more prose already has a file for it.

## Done when

Every lane file in this repository answers what its entries are without a file read, and the bounds
are proven by three cases rather than asserted.

## Revisions

- Inherited from draft id 017.

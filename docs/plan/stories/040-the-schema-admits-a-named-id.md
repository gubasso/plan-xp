# 040 — The Schema Admits a Named Id

## Goal

The shipped lane schema accepts an id that is a slug and four hex characters alongside the counter it
already accepts, `slug` stops being required, and the linter learns the same grammar in one place, so
the two halves of validation cannot disagree about what an id is.

## Example

```console
$ check-jsonschema --schemafile share/schema/plan-lane.schema.json /tmp/todo.yml
ok -- validation done

$ plan validate /tmp/zone
plan: /tmp/zone/lanes/todo.yml:9: id 'rate-limit-the-search-a7f' is not a name and four hex
plan: 1 failure
```

Today the first call rejects any id a parallel session could safely mint, and the second has no
opinion about the shape at all.

## Core

One grammar, written once, read by both halves. The schema states what an id may look like and the
linter states what a malformed one means, and neither invents a second answer — a uid of three
characters is a defect the reader is told about, never a slug the parser silently absorbs.

The window is deliberate and bounded. Both shapes are legal only for as long as it takes the corpora
to move, because this project's own record is validated on every commit and a grammar that changed in
one step would force a corpus migration into the same change as a schema.

## In scope

- The id definition becomes the union of the three-digit counter and `<slug>-<uid>`, with the uid
  four lowercase hex characters.
- `slug` leaves the required list, and its description states that the window closes inside this
  epic.
- The epic field's description stops encoding a filename shape and names the stem.
- The linter's epic filename check takes the same grammar, and its message stops saying three digits.
- A malformed uid is reported rather than absorbed, which is the one place the union is genuinely
  ambiguous and the linter has to be more specific than the schema.
- The question-id grammar is checked over the open-questions headings.

## Out of scope

- Renaming anything. No record takes a new id here; the schema only stops refusing one.
- Removing `slug`. It is optional now and gone in story 043.
- The payload and the documentation. They still teach the counter until story 042.
- A configurable uid length. One grammar ships.

## Governed by

- `docs/decisions/ADR-0031-a-plan-entry-is-named-by-its-filename-stem.md` — the grammar this story
  implements, including the uid alphabet and length.
- `docs/decisions/ADR-0033-the-record-widens-its-grammar-before-it-narrows-it.md` — the window, its
  bound, and the rule that no new entry may be minted with a counter while it is open.
- `docs/explanation/validation.md` — which half owns what, and why a fact the schema can express does
  not also live in the linter.
- `docs/reference/lane-entry.md` — the field table, and the rule that an unknown field is a typo.
- `docs/reference/diagnostics.md` — the diagnostic classes a new failure has to join.

## Amends

- `share/schema/plan-lane.schema.json` — the id definition, the required list, and two descriptions.
- `docs/explanation/validation.md` — the union, and why the linter is more specific than the schema
  about a uid.
- `docs/reference/diagnostics.md` — the malformed-uid failure.

## Acceptance

- An id that is a name and a uid validates — `check_plan_content::an_id_may_be_a_name_and_a_uid`.
- A three-digit id still validates while the window is open —
  `check_plan_content::a_counter_is_still_accepted`.
- A uid of the wrong length or case is reported — `check_plan_content::a_malformed_uid_is_reported`.
- An epic filename takes the same grammar — `check_plan_content::an_epic_file_takes_the_same_grammar`.
- A question id carries the grammar with its prefix —
  `check_plan_content::a_question_id_carries_the_grammar`.
- The shipped schema accepts both shapes through `check-jsonschema` rather than through the linter —
  `plan_validate::the_shipped_schema_accepts_both_shapes`.

## Tasks

- [ ] Widen the id definition and drop `slug` from the required list.
- [ ] Rewrite the two descriptions that encode a filename shape.
- [ ] Teach the linter the grammar and the malformed-uid diagnostic.
- [ ] Extend the epic filename check and its message.
- [ ] Add the case that drives the schema directly, so the halves cannot drift.

## Rabbit holes

- Letting the union's ambiguity stand because the schema accepts the string anyway — escape: a
  three-character uid reads as part of the slug, and only the linter can say so.
- Deleting `slug` here because it is no longer required — escape: that is story 043, and deleting it
  now puts a schema change and a corpus edit in one review.
- Adding a configuration key for the uid length — escape: one grammar ships.

## Done when

Both shapes validate through the shipped schema and through the linter, a malformed uid is a named
failure rather than a silent parse, and no record in this repository has moved.

## Revisions

None.

# 050 — `plan new` Mints the Identity

## Goal

One command writes the story document and the pending fragment, minting the id from the title it was
given, so no person types a filename and no person picks a uid.

## Example

```console
$ plan new story "rate limit the search endpoint" --epic session-hardening-c4d1 --points 2
docs/plan/stories/rate-limit-the-search-endpoint-a7f3.md
docs/plan/pending/rate-limit-the-search-endpoint-a7f3.yml
```

Today the method teaches the mint as a shell incantation, which means the id, the filename, and the
entry agree only for as long as the person doing it is careful.

## Core

A uid is a collision guard only if no person picks it, and an id and a filename can agree only if no
person types the filename. The verb owns both, which is what turns a documented convention into a
property of the record.

This verb writes into a record somebody maintains, so it inherits the narrowest write rule the
program already has: every destination is checked before the first byte, an existing path is reported
and left alone, and there is no flag that overwrites.

## In scope

- The command file and its one public function, which is the whole act of adding a verb.
- The type as a positional, the title as a positional, and optional flags for the epic, the points,
  and the target lane.
- The mint: a slug from the title and four lowercase hex characters, from what the declared runtime
  already carries.
- The story document written from the shipped template, and the fragment written beside it.
- The pending directory created when absent.
- The captured instant, stamped from the system clock — the only clock anything in this end state
  reads.
- A missing points value written as absent, so the schema tells the operator rather than the verb
  guessing a number.

## Out of scope

- Landing. The verb captures; the drain lands.
- Editing an existing document or fragment. Every path is create-only.
- Interpreting the title beyond slugifying it. No inference of type, epic, or points from the words.
- A dry-run flag. The verb writes two files and prints both paths, and a caller that wants to know
  what it would do can read them.
- Any invocation of a version control.

## Governed by

- `docs/decisions/ADR-0036-the-program-mints-the-identity.md` — why the program writes both files.
- `docs/decisions/ADR-0031-a-plan-entry-is-named-by-its-filename-stem.md` — the grammar the mint
  produces.
- `docs/decisions/ADR-0034-a-concurrent-capture-is-a-lane-delta.md` — what the fragment carries and
  which lanes it may claim.
- `docs/explanation/command-surface.md` — one entry point, source-on-dispatch, and zone resolution.
- `docs/plan/stories/018-plan-init.md` — the write discipline this verb inherits: every refusal before
  the first byte.
- `docs/reference/story-headings.md` — the shape the emitted document has to satisfy.
- `docs/plan/charter.md` — the no-go against a default for a value a project must declare.

## Amends

- `docs/explanation/command-surface.md` — the shipped verb list.
- `docs/reference/diagnostics.md` — the modes table and the refusals.
- `man/plan.1.scd` — the synopsis and a command entry.

## Acceptance

- Both written paths are printed and nothing else is — `plan_new::prints_both_paths`.
- The fragment's id equals the story filename stem, in both directions —
  `plan_new::id_and_filename_agree`.
- The emitted document carries every heading in order and passes the shape gate —
  `plan_new::the_document_passes_the_shape_gate`.
- A second call with the same title mints a different uid and overwrites nothing —
  `plan_new::a_repeat_collides_with_nothing`.
- A title with punctuation, capitals, and runs of spaces slugifies to lowercase kebab —
  `plan_new::slugifies`.
- A dangling epic is refused before anything is written — `plan_new::refuses_a_dangling_epic`.
- The zone still validates afterwards — `plan_new::the_zone_still_validates`.
- The verb is listed and dispatchable — `plan_cli::help_matches_build`.

## Tasks

- [ ] Add the command file, the argument parse, and the refusals.
- [ ] Implement the mint inside the declared runtime.
- [ ] Emit the document from the template and the fragment beside it.
- [ ] Write the cases, including the repeat and the shape gate.
- [ ] Add the manual page entry and the command-surface line.

## Rabbit holes

- Guessing a points value when the flag is absent — escape: write it absent and let the schema say so;
  a guessed value is one nobody can be wrong about.
- Adding an interactive prompt because a title alone feels thin — escape: the verb takes arguments and
  refuses what it cannot resolve.
- Retrying a uid collision by incrementing it — escape: mint again; an incremented uid is a counter.

## Done when

One command produces a story document and a fragment whose names agree by construction, refuses
everything it cannot resolve before writing a byte, and leaves a zone that passes the linter.

## Revisions

None.

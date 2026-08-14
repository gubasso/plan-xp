# 039 — An Id Is Opaque to Every Reader

## Goal

No consumer of the record parses an id into parts. The story path is the stem, an epic is found by
its file rather than by a prefix split, and the writer that rewrites a lane file fails loudly on a
file it cannot segment instead of silently writing back a header.

## Example

```console
$ plan fix --rank-fix docs/plan
plan: docs/plan/lanes/todo.yml: segmented 0 entries, the scan read 11
plan: refusing to rewrite a lane file this writer cannot read
```

Today that file is rewritten to its header alone and the entries are gone, because the segmentation
regex has no failure mode.

## Core

An id is a token, not a structure. Every derivation that reads its interior is replaced by one that
takes it whole, and the record does not change while that happens — the refactor is provably
behaviour-preserving against the corpus that exists today, which is the only window in which it can
be proved at all.

A writer that cannot read what it is about to overwrite writes nothing. That guard lands before
anything makes the regex fail, because it is the one defect in this end state that destroys a
person's record rather than reporting a problem.

## In scope

- `plan::record::story_path` becomes the stem, with no second component to look up.
- `plan::record::epic_ids` reads the basename whole rather than the text before its first hyphen.
- `plan::record::epic_slug` is replaced by a path helper. With the id as the stem there is no suffix
  to return, so the consumers in the epic verbs take the stem they already hold.
- `plan::record::title_of` strips the id it was handed rather than a three-character prefix.
- The linter's filename agreement compares the stem against the id instead of splitting it.
- `first_id` in `test/test_helper/common-setup.bash` stops filtering its answer to digits.
- The segmentation guard in the rank writer, and its case.

## Out of scope

- The schema. It still says three digits when this story lands, which is what makes the refactor
  provable against the existing record.
- Renaming anything. No story, epic, entry, or reference moves here.
- The `slug` field. It is still read and still required; only the derivations that split an id change.
- Any new verb or flag.

## Governed by

- `docs/plan/stories/031-the-record-library-answers-eligibility-and-order.md` — the library as the
  single reader, whose helpers this story rewrites rather than duplicates.
- `docs/explanation/validation.md` — the writer's four guarantees, which the segmentation guard
  protects rather than extends, and the diagnostic classes the new failure joins.
- `docs/explanation/command-surface.md` — the sink a caller supplies, which decides whether the new
  failure is fatal or a note.
- `docs/reference/story-headings.md` — the filename agreement in both directions that the path helper
  must keep reproducing.
- `docs/decisions/ADR-0004-the-linter-may-write-the-record.md` — the terms under which a program is
  allowed to rewrite a record a person maintains.

## Amends

- `docs/explanation/validation.md` — the writer refuses a file it cannot segment, and what that
  diagnostic means.
- `docs/reference/diagnostics.md` — the new failure and its exit status.

## Acceptance

- The path helper resolves a story whose id contains hyphens and no digits —
  `record::story_path_is_the_stem`.
- An epic id survives as a non-numeric stem — `record::an_epic_is_found_by_its_file`.
- The title helper yields the title alone for both a three-digit and a hyphenated id —
  `record::title_strips_the_id_it_was_given`.
- A lane file the writer cannot segment is left byte-identical and the run exits non-zero —
  `check_plan_rank::a_lane_it_cannot_segment_is_not_rewritten`.
- A legal lane file is still rewritten byte-identically — `check_plan_rank::identity`.
- The line an agent reads first still names the story file — `plan_next::line_names_the_story_file`.
- The record's own zone and the worked example both still validate — the `plan-linter-self` and
  `plan-linter-example` hooks.

## Tasks

- [ ] Add the segmentation guard and its case first, before any derivation changes.
- [ ] Rewrite the four record-library helpers to take an id whole.
- [ ] Replace the epic slug helper and repoint the epic verbs at the stem.
- [ ] Collapse the linter's filename split into a comparison.
- [ ] Fix the test helper that filtered ids to digits.

## Rabbit holes

- Changing the schema in the same session because the refactor looks finished — escape: the schema is
  story 040, and this one is only provable while the corpus is unchanged.
- Keeping `epic_slug` alive as a deprecated alias — escape: it has no referent after this story; a
  helper that returns an empty string is worse than a missing one.
- Making the writer repair a file it could not segment — escape: it writes nothing and says so.

## Done when

No shell in this repository derives meaning from an id's interior, the rank writer refuses a file it
cannot read, and every existing case passes unchanged against a record that has not moved.

## Revisions

None.

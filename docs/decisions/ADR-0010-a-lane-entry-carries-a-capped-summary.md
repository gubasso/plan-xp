# ADR-0010: A lane entry carries a capped summary

## Context and Problem Statement

The lane record holds ids, not meaning. Reading what a lane contains means opening one story file per
entry, and a board, a dashboard, or an agent triaging work pays that cost on every row.

The record holds no title for a good reason: a duplicated title drifts silently and buys one line. So
the gap is real and the obvious fix was already rejected once.

## Considered Options

- Keep the record meaning-free and read titles and content from the story files.
- Add a title field.
- Add one capped paragraph, required on every entry.

## Decision Outcome

Chosen option: every entry carries a required `summary` — one paragraph, at least 60 and at most 400
characters, on a single line.

A title is rejected for the reason it was rejected before: it restates the H1 and earns nothing. A
paragraph differs in kind. It is what makes a lane file answerable on its own, and what a board cell,
a dashboard row, and an agent choosing work all need.

The cap is the whole design. 400 characters is roughly sixty words: enough to say what a story
delivers and why, too little to become a second story document. The floor stops a placeholder.

The schema owns both bounds and the single-line shape; the linter only stops rejecting the field,
since an overlong summary breaks nothing at runtime.

`summary` and `note` divide by subject. The summary says what the story is; the note says something
about this entry's situation in its lane. A note must not restate a summary.

This duplicates the story document and nothing gates the agreement, which is the same trade ADR-0006
accepted for the cadence. The story file stays the source of truth.

## Consequences

- Good: a lane file is readable on its own, and a board needs no file reads to render.
- Bad: every entry restates its story, and a rewritten story can leave a stale summary that only
  review catches.

## Status

Proposed

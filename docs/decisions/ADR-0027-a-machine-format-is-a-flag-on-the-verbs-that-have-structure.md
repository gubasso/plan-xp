# ADR-0027: A machine format is a flag on the verbs whose answer has structure

## Context and Problem Statement

An agent consuming a plan needs a parseable answer, and the frame handles no machine format at all.
`docs/explanation/command-surface.md` records the shape of the question: adding a global `--json`
after several verbs exist is harder than adding it before, so the choice is due now rather than at
the first verb that wants one.

## Considered Options

- A global `--json` in the frame, honoured by every verb.
- A verb-local `--json`, on the verbs whose answer has structure to lose.
- No machine format, leaving a consumer to parse the record.

## Decision Outcome

Chosen option: a verb-local flag, because a flag in the frame is a promise every verb has to keep and
some of them cannot.

`plan graph` draws a ladder. Its answer is the drawing, and the honest JSON for it is either a
re-encoding of the edges the record already states or a refusal — a global flag that fails on a verb
is worse than no global flag. `plan next` prints one line of fields already separated for a caller,
so a second format there is two encodings of one answer and a second thing to keep true.

A verb-local flag inverts the obligation: a verb offers the format only when it has a shape worth
fixing, and offering it means shipping a schema and a gate for that shape. `share/schema/` is where
that lands, beside the two schemas a consumer already validates against.

No format at all was rejected because it leaves the search, the transitive closure, and the
arithmetic to every caller, and a fact recomputed per consumer is the duplication this method exists
to refuse.

## Consequences

- Good: every machine format this project ships is specified and gated, never asserted.
- Good: a verb with no stable shape is not forced to invent one.
- Bad: `--json` is not uniformly available, so a caller reads `--help` rather than assuming.

## Status

Accepted

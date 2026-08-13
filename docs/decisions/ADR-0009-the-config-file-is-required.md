# ADR-0009: The config file is required, and its absence is a linter failure

## Context and Problem Statement

ADR-0006 and ADR-0018 make the config file the home of three parameters no tool can derive, and the
schema requires all three — but only on a file that exists. Today the linter warns on an absent file
and guesses the project root two levels up.

That costs two things. Every reader carries an absent-file branch, and velocity degrades to unknown
on a record that passed every gate. An iteration anchor is a decision, not a fact the record holds.

## Considered Options

- Keep the file optional and let each reader degrade on its own.
- Require the file, and let the linter fail on its absence.
- Infer the cadence from the first close date in `closed.yml`.

## Decision Outcome

Chosen option: the file is required at the project root, and its absence is a linter failure.

Inference is rejected for the reason ADR-0006 rejected parsing charter prose: a derived anchor
produces a series that is wrong and looks right. Per-reader degradation is rejected because it
spreads one missing decision across every consumer.

Absence is a failure rather than a warning: a warning is reserved for what the writer can repair, and
no tool can supply an anchor or a plan directory. ADR-0019 splits which failure it is — a zone named
on the command line with no config above it is a check that did not hold, and a bare verb that finds
no config at all is a usage error, because nothing was named for it to judge.

The ownership split holds. The linter owns presence — of the file and of the three keys, all flat
mappings inside the subset it already parses. The schema keeps owning types, the date format, and the
path patterns, so a zone with no schema runner still fails on a missing anchor rather than reporting
a skipped check.

Views still never gate: a velocity view reports unknown with its reason, and validation is what
fails.

## Consequences

- Good: one fewer degraded path per reader, and the project root is always declared rather than
  guessed.
- Bad: an existing zone without the file starts failing, and a zone indifferent to velocity still
  states an anchor.

## Status

Proposed

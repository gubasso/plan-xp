# ADR-0004: The linter may write the record, under four guarantees

## Context and Problem Statement

Two orders in the record are derivable: a legal ranking in `backlog` and `todo`, and close-date
sequence in `closed`. Gating on a fact a tool can compute makes a person fix by hand what a machine
could fix exactly, and they learn nothing by doing it.

## Considered Options

- Gate on order and never write.
- Normalise the record to one canonical order on every run.
- Repair on explicit request, under guarantees that make the write safe.

## Decision Outcome

Chosen option: repair on explicit request, as `--rank-fix`, bound by four guarantees.

Deterministic, so two runs on one input agree. Identity-preserving on legal input, so a legal record
comes out byte-identical including the presence or absence of a final newline. Idempotent, so a
second run has nothing left to do. Non-canonical, so a different legal permutation is also a fixed
point.

It moves original line blocks and never re-serialises YAML, which preserves comments, modelines,
blank lines, and notes. It never moves an entry between lanes: lane membership is a human decision,
and a tool that could promote work would be a tool that plans.

It refuses to write when any content check fails or the graph is cyclic.

No hook invokes it. Validation must stay falsifiable, so a close ceremony runs the repair explicitly
and then validates read-only.

Canonicalising was rejected because it would overwrite a legal order a person chose on purpose, and
the machine owns legality rather than priority.

The same guarantees cover `closed.yml`, whose order is its close dates ascending with one day's
closes stable. A date out of sequence warns rather than fails, for the reason above.

## Consequences

- Good: the top of `todo.yml` can be trusted, and repair is exact.
- Bad: a linter that writes is a surprising object, and the guarantees are only as good as the tests
  that falsify them.

## Status

Accepted

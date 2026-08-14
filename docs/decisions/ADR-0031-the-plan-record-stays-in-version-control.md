# ADR-0031: The plan record stays in version control

## Context and Problem Statement

The record carries a good deal of validation: uniqueness, a dependency graph, ranking rules, and an
invariant spanning the lane files and the journal. A database offers constraints, transactions, and
an event table native to what the journal is written by hand. The question is whether lane state
should leave the repository for a store the program owns.

## Considered Options

- A SQLite database, local or hosted, holding lane state, with the lane files removed from the
  repository.
- The database authoritative and the lane files exported from it as a rendered snapshot.
- The record stays in version control, and any database is derived from it.

## Decision Outcome

Chosen option: the record stays in version control.

A branch is the record's proposal mechanism, and no store outside version control has one. A closure
written to a database is true the moment the command runs rather than when the work is accepted, and
it survives a branch that is rejected — so the store and the codebase disagree about what was
delivered, which is the drift the charter's second-store no-go exists to prevent.

The store would also hold the least of it. The lane files are a fraction of a record that is mostly
documents, and every check about a story file, an `Amends` path, or a `Blocks` line stays where it
is. The reference from an entry to its story document would then cross a boundary no constraint
spans and no commit makes atomic, which is integrity work traded for integrity work.

The clean-clone test settles the rest: a fresh clone would carry no plan, and the dogfooding gate
would have nothing in the commit to check.

A database derived on every call, read back by nothing and gating nothing, is permitted by ADR-0028
and is not what this record decides.

## Consequences

- Good: plan state and the work it describes share one lifecycle, one review, and one merge.
- Bad: concurrent writers are the program's problem rather than a store's, and a query needs a
  derived artifact rather than a connection.

## Status

Accepted

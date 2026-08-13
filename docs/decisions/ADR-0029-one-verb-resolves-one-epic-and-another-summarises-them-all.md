# ADR-0029: One verb resolves one epic and another summarises them all

## Context and Problem Statement

The record already plans a rollup that renders every epic with what remains. Resolving a single epic
into its execution plan is a different answer: it partitions into eligible and blocked, and it
includes prerequisites that serve another epic or none. Two verbs one letter apart is a surface that
reads as an accident unless the split is written down.

## Considered Options

- One verb whose behaviour changes with an argument: bare is the rollup, an id is the plan.
- Two verbs, `plan epic` for one and `plan epics` for all.
- A filter on the graph, `plan graph --epic <id>`.

## Decision Outcome

Chosen option: two verbs, because they return different things and a name that returns two things
cannot be specified once.

The rollup is one row per epic and holds no membership. The resolution is a partitioned plan whose
entries are frequently not members at all. Under ADR-0027 each shipped format carries a schema, so
one verb with two answers is one name with two schemas, and a consumer branching on which it got is
doing the dispatch the program declined to do.

The graph filter was rejected because a plan is not a drawing. `plan graph` says which edges exist;
the plan says what to start, and filtering a ladder answers neither question well.

Bare `plan epic` lists the epic ids rather than falling back to the rollup, which keeps the near-name
a signpost instead of a trap. Each verb's `--help` names the other.

## Consequences

- Good: each verb has one answer, one schema, and one set of acceptance cases.
- Good: a caller that mistypes gets a listing, not a different report that looks plausible.
- Bad: two names one letter apart is a real cost, paid down only by the help text pointing across.

## Status

Accepted

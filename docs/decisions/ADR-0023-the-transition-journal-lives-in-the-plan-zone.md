# ADR-0023: The transition journal is committed inside the plan zone

## Context and Problem Statement

ADR-0022 makes a transition a fact the record states, which raises where that fact is kept. The
events describe the record, so they can travel with it, or sit beside the repository in a per-user
location, or go to a service.

## Considered Options

- Inside the plan zone, committed with the lane files.
- Under a per-user directory, XDG or otherwise.
- In a service the project reports to.

## Decision Outcome

Chosen option: inside the plan zone.

ADR-0016's test decides it. A per-user store fails a clone onto a clean machine: the contributor does
not receive it, CI cannot reproduce a measurement from it, and two people accumulate different
histories of one project with no way to tell which is right. A service fails the same test harder,
and adds a network dependency to reading a project's own record.

Inside the zone, the events are reviewable in the same diff as the move that wrote them, they survive
`--depth 1`, and a fork carries the project's history of itself.

This does not close XDG off entirely. A path there may hold a disposable cache — something rewritten
on every call and read back by nothing — or deliberately personal telemetry. What it may never hold
is a fact a gate consults, because that makes validity depend on which machine ran the check.

Fossil is the precedent for keeping the history in the repository rather than beside it: ticket
change artifacts are ordinary objects in the same file format as everything else it stores
([file format](https://fossil-scm.org/home/doc/trunk/www/fileformat.wiki)).

## Consequences

- Good: a clone is the whole record, including how it got here, and CI measures what a person does.
- Bad: the zone grows a directory that only tools write, and every move now produces a diff a
  reviewer sees whether or not they care about it.

## Status

Accepted

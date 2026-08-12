# ADR-0005: An epic is one field and one document

## Context and Problem Statement

Work above three points splits, so a feature worth building is almost never one story. The pieces
then carry their own goals and none carries the goal they share, which becomes invisible.

## Considered Options

- A tag, and nothing else.
- A parent entry in the record, with children pointing at it.
- One document under `epics/`, and one optional `epic` field naming it by id.

## Decision Outcome

Chosen option: one document, one field.

Ids are shared with stories, so one id names one thing anywhere in the zone. A three-digit token in
any field resolves to exactly one artifact, and renaming an epic's slug never touches the entries
that serve it.

Membership runs one way, from the entry to the document. The document names no members, because a
member list is an index of the record and goes stale on the next entry that joins or leaves. Finding
one epic's members is a search of the lane files, which is always right where a list would only
sometimes be.

The field is a gated reference, unlike a tag: a mistyped epic id fails the record, where a mistyped
tag makes a second label nobody notices.

An epic is not a dependency. `needs` keeps sole ownership of sequencing, so epics never enter the
ranking rules and the repair never groups members together.

An epic has no parent and names no epic. Nothing enforces that because an epic has no lane entry, so
there is no field in which a second level could be written.

Completion is derived: an epic is closed out when every entry carrying its id is closed. Closed out
is not done, which is why the document carries `Done when`.

## Consequences

- Good: a shared end state has a home, and nothing about it can go stale.
- Bad: seeing an epic's members costs a search, and an epic nobody is pursuing is reported by
  nothing.

## Status

Accepted

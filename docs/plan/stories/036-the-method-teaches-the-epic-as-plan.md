# 036 — The Method Teaches the Epic as a Plan

## Goal

An agent in an adopting project learns to plan by writing an epic and its stories, and to execute by
being pointed at that epic, from the method document beside the record.

## Example

```console
$ grep -A3 'planning a change' docs/plan/AGENTS.md
Planning a change writes an epic and the stories that serve it. The record is
the plan: it is gated, it survives the session, and a later reader can see what
was agreed. Executing one starts with:

    plan epic <id>
```

Today the method document teaches how to write a story and move an entry, and says nothing about how
a session receives the work.

## Core

Both halves of the loop, stated where the record is. Planning produces entries the gate accepts;
executing takes one entry, and the plan is asked again once it closes, because closing may change
what is eligible.

## In scope

- The planning half: an epic and its members are the plan, and the reason is that the record is
  gated, diffable, and outlives the session.
- The execution half: name the epic, take one eligible entry, work its story document, close it, ask
  again.
- What the plan is authoritative for, and what it is not: the epic's guarantees and each story's
  contract bind, while ordering past the currently eligible set is the graph's reading and not a
  schedule.
- Why a held plan goes stale: closing an entry can make another eligible and can move the ranking
  underneath a plan a session is still holding.
- Verb names substituted at emission from what the build carries, so a document already in someone
  else's repository never names a command their build lacks.
- The line an adopting project may place in its own agent file, printed for a person to place.

## Out of scope

- Writing into a host agent file, or creating one. The line is printed and placing it is the
  project's decision.
- Teaching the whole verb surface. Enough to plan and to execute; the rest is `plan help`.
- A rule about the host's code, tests, commits, or review process.
- Any relative link, which would resolve into the host's tree and point at nothing.
- A second copy of what the schemas or the linter already state.
- Restating the guide. The zone document is self-sufficient in the host, and the guide is this
  project's own reasoning.

## Governed by

- `docs/decisions/ADR-0021-the-method-travels-with-the-zone.md` — why the method ships into the host
  and what it may assume.
- `docs/decisions/ADR-0005-an-epic-is-a-field-and-a-document.md` — the boundary the execution half is
  taught inside, so a reader does not learn that an epic sequences its members.
- `docs/guides/running-an-epic.md` — the judgment an epic is opened under.
- `docs/explanation/plan-record.md` — eligibility, the ranking rules, and why a held answer goes
  stale.
- `docs/explanation/host-integration.md` — the one assumption plan-xp makes about a host.

## Amends

- `share/init/AGENTS.md` — the method gains the planning and execution loop.
- `docs/guides/running-an-epic.md` — the guide gains the handoff to a working session.
- `docs/explanation/host-integration.md` — what plan-xp teaches inside a zone it created.

## Acceptance

- No placeholder survives emission — `method::no_placeholder_survives`.
- A zone carrying the document passes the gate — `method::zone_still_validates`.
- The payload carries no relative link — `method::links_are_absolute_or_absent`.
- The taught verb names match the verbs the build ships — `method::taught_verbs_are_shipped`.
- An existing method document is reported and left byte-identical —
  `plan_init::keeps_an_existing_method_document`.
- A reader following the document alone reaches an eligible story from an epic id —
  `journey::an_epic_reaches_a_story`.

## Tasks

- [ ] Write the two halves into the payload with the verb placeholders.
- [ ] Extend the journey test from an epic id to the story it should start.
- [ ] Add the handoff to the guide.

## Rabbit holes

- Teaching the ordering as a schedule because a numbered list reads well — escape: eligible is a set,
  and the number would be the priority the record reserves for a person.
- Repeating the guide inside the payload — escape: the payload is self-sufficient in the host, and
  the guide is this project's reasoning about its own method.

## Done when

A reader with no network and no plan-xp checkout can plan a change as an epic with member stories
that pass the gate, and can then be pointed at that epic and reach the story to start.

## Revisions

None.

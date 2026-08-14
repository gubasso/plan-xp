# 053 — The Method Teaches Concurrent Capture

## Goal

An adopting project's method document and a guide teach how two sessions capture at the same time and
reconcile later, so the payload carries the workflow rather than the tooling assuming somebody read
it here.

## Example

```console
$ plan new story "rate limit the search endpoint" --points 2
docs/plan/stories/rate-limit-the-search-endpoint-a7f3.md
docs/plan/pending/rate-limit-the-search-endpoint-a7f3.yml

$ plan land
backlog  rate-limit-the-search-endpoint-a7f3   bottom
1 landed, 1 fragment removed
```

Today the method teaches one session editing one lane file, which is the arrangement that made two
sessions a conflict.

## Core

The payload is self-sufficient. An agent working from it, with no network and no checkout of this
repository, learns why a capture is a delta, when to drain, and what drift means — because the
alternative is a method that works only for readers who found the guide.

The verb names the payload teaches are the verbs the build carries. They are substituted at emission
rather than written in prose, so a payload can never promise a command that is not there.

## In scope

- The method document gains a capture-and-drain section: what a fragment is, which lanes it may claim,
  when to drain, and what a reported drift asks of a reader.
- A new guide addressed to an adopting project, in the numbered-step house style, walking two sessions
  through capture, drift, and one drain.
- The docs digest gains its rule-ownership row.
- The zone layout reference gains the pending directory, with the note that it is created on demand
  and its absence is legal.
- The record explanation gains the paragraph on why a delta is not a second store.

## Out of scope

- Any version control. This story teaches the method; the optional companion is a separate story.
- A second explanation of the ordering rule. The decision record owns it and the guide links.
- Teaching a branching or review workflow. The method assumes a documentation directory and nothing
  else.
- Changing any verb.

## Governed by

- `docs/decisions/ADR-0021-the-method-travels-with-the-zone.md` — why the payload must be
  self-sufficient rather than pointing here.
- `docs/decisions/ADR-0034-a-concurrent-capture-is-a-lane-delta.md` — the shape the method teaches.
- `docs/decisions/ADR-0035-the-drain-orders-by-the-instant-the-capture-stated.md` — the ordering the
  guide describes.
- `docs/explanation/host-integration.md` — the single assumption, which bounds what a guide may
  instruct.
- `docs/guides/adopting-plan-xp.md` — the numbered-step house style the new guide follows.
- `AGENTS.md` — the rule that nothing indexes the filesystem, which binds the new guide.

## Amends

- `share/init/AGENTS.md` — the capture-and-drain section.
- `docs/guides/running-parallel-sessions.md` — new: two sessions, capture, drift, one drain.
- `docs/AGENTS.md` — the rule-ownership row.
- `docs/reference/plan-zone-layout.md` — the pending directory.
- `docs/explanation/plan-record.md` — why a delta is not a second store.

## Acceptance

- No placeholder survives into an emitted zone — `method::no_placeholder_survives`.
- The verbs the payload names are verbs this build carries —
  `method::the_gate_it_names_is_the_gate_this_build_ships`.
- A zone carrying the document and a fragment still validates — `method::zone_still_validates`.
- The payload carries no relative link and indexes no filesystem —
  `method::links_are_absolute_or_absent`, `method::teaches_no_filesystem_index`.
- The adoption journey reaches a capture and drains it against a real installation —
  `journey::a_capture_lands`.
- An existing method document is reported and left alone — `plan_init::keeps_an_existing_method_document`.

## Tasks

- [ ] Write the method document's capture-and-drain section with substituted verb names.
- [ ] Write the guide in the numbered-step style.
- [ ] Add the digest row, the layout entry, and the record paragraph.
- [ ] Extend the journey to capture and drain.

## Rabbit holes

- Writing the verb names literally in the payload because substitution is fiddly — escape: a payload
  that names a verb the build lacks is the failure the substitution exists to prevent.
- Explaining the ordering rule again in the guide — escape: the decision record owns it.
- Listing the pending directory's contents as an example tree — escape: nothing here indexes a
  filesystem.

## Done when

An agent that has only the payload can capture concurrently and drain, the guide walks a person
through the same act with a worked drift, and every claim either one makes is covered by a case.

## Revisions

None.

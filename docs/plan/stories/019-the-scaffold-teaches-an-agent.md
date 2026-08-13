# 019 — The Method Travels With the Zone

## Goal

An agent that opens a host project's plan zone can write a story, move a lane entry, and run the
gate, without a network, a plan-xp checkout, or a person explaining the method.

## Example

The method lands beside the record, so it is found by opening the directory the work is in.

```console
$ plan init --plan-dir docs/plan
wrote   docs/plan/AGENTS.md
...

$ head -4 docs/plan/AGENTS.md
# Plan

How this project plans. The topmost entry of `lanes/doing.yml` — or of `lanes/todo.yml` when that
lane is empty — is the current story.

$ grep -c '<[A-Z_]*>' docs/plan/AGENTS.md
0
```

Today an agent in an adopting project has the record and no statement of the rules it obeys, so its
first story fails the shape gate and it learns the method from diagnostics.

## Core

One document, self-sufficient in the host. Everything it asks a reader to do can be done from inside
the adopting project, and the plan-xp URL appears once, as further reading.

## In scope

- `<plan_dir>/AGENTS.md`, emitted by `init` under the same create-only rule as every other member: an
  existing one is reported and left alone.
- What the directory is, that lane membership is the workflow state, and that nothing derived is
  stored.
- The story heading sequence and the epic heading sequence, each verbatim in a fenced block, with one
  line of meaning per heading and the two things the gate catches: every heading present, and a
  fenced block under `Example` for a `story` and a `spike`.
- The lane entry fields and the canonical YAML subset in one fenced block, with the points scale in
  one line.
- R1 and R2 as rules, and that the rank repair is run explicitly and never from a hook.
- Moving an entry between lanes, and what closing adds.
- `Governed by` against `Amends`, including the part a reader otherwise skips: the acceptance
  assertion is rewritten in present tense into the amended document, in the same change.
- The gate as literal commands with the zone already substituted, and the three exit codes.
- What no gate catches: an empty section passes, a path that resolves is not thereby the right
  document, and the transfer to the durable document is invisible to every tool.
- One citation line: the plan-xp URL, and `plan help` and `man plan` as the local authorities.
- `<GATE_VALIDATE>` and `<GATE_FIX>` placeholders in the payload, substituted by `init` from what the
  installed build carries, so a document already shipped into someone else's repository does not name
  a command their build does not have.

## Out of scope

- Any index of the zone's directory tree. The lane list stays because each lane names a state; the
  tree teaches nothing the filesystem does not already own.
- Any relative link. Every one would resolve into the host's tree and point at nothing.
- A second copy of the linter's checks or of the schemas. Name the three diagnostic classes; the
  linter is the authority and a copy drifts.
- Any rule about the host's code, tests, commits, or review process. plan-xp does not own those.
- Writing into a host agent file, or creating one. `init` prints the line; placing it is the
  project's decision.
- Rendering it through anything but `printf`. The renderers are 007 and no panel is being drawn.

## Governed by

- `docs/decisions/ADR-0021-the-method-travels-with-the-zone.md` — why the method ships into the host
  rather than being linked from it, and where it lands.
- `docs/reference/story-headings.md` — the two sequences this document teaches, and the per-type rule
  the gate enforces.
- `docs/reference/lane-entry.md` — the fields, the canonical subset, and the points scale.
- `docs/explanation/plan-record.md` — R1, R2, eligibility, and why nothing derived is stored.
- `docs/guides/wiring-your-project-docs.md` — the `Governed by` and `Amends` split, and the transfer
  no tool can see.

## Amends

- `docs/reference/plan-zone-layout.md` — the zone gains a member, and what it is for.
- `docs/explanation/host-integration.md` — what plan-xp owns inside a zone it created.

## Acceptance

- No `<...>` placeholder survives emission — `method::no_placeholder_survives`.
- A zone carrying the document passes `check-plan` — `method::zone_still_validates`.
- The taught story heading block equals the MD043 array in the shipped story shape config, and the
  epic block equals the epic one — `shapes::the_taught_shape_matches_the_gated_shape`.
- The payload carries no relative link — `method::links_are_absolute_or_absent`.
- An existing `AGENTS.md` in the zone is reported and left byte-identical —
  `plan_init::keeps_an_existing_method_document`.

## Tasks

- [ ] Write `share/init/AGENTS.md` with both placeholders.
- [ ] Substitute the placeholders in `cmd_init.sh` and emit the document.
- [ ] Extend `test/heading_shapes.bats` with the third comparison, reusing the existing helpers rather
      than adding a file.
- [ ] Write the remaining bats cases.
- [ ] Add the payload sweep to 016's tasks, so its removal of `check-plan` reaches a document that has
      already shipped.
- [ ] Move ADR-0021 from `Proposed` to `Accepted`.

## Rabbit holes

- Teaching the whole method — escape: enough to write a story, move an entry, and run the gate.
  Anything a reader can reach through `plan help` is not this document's job.
- Naming `check-plan` in the prose — escape: the placeholder. 016 deletes that name and cannot sweep
  a file already in someone else's repository.
- Listing the zone's directories to orient a reader — escape: the lane list already orients them, and
  the tree is an index.

## Done when

A reader with no network and no plan-xp checkout can write a story from this document alone that
passes the shape gate on the first attempt, and no placeholder or relative link survives into an
emitted zone.

## Revisions

None.

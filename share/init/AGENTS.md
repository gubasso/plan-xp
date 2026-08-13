# Plan

How this project plans. The topmost entry of `lanes/doing.yml` — or of `lanes/todo.yml` when that
lane is empty — is the current story.

Everything needed to write a story, move an entry, and run the gate is in this file. Nothing here
requires a network or a plan-xp checkout.

## What this directory is

The record. Five lane files, one document per story, one per epic, a charter, and a list of open
questions.

Lane membership is the workflow state. There is no `status` field and no `priority` field, because
membership is the filename and ranking is the sequence position inside it — a second store of either
would be a fact that can disagree with itself.

| Lane          | What membership means                                    |
| ------------- | -------------------------------------------------------- |
| `backlog.yml` | agreed, not scheduled                                    |
| `todo.yml`    | scheduled; the topmost entry is what to start            |
| `doing.yml`   | in flight                                                |
| `review.yml`  | done and awaiting judgment                               |
| `closed.yml`  | finished, append-only, ordered by close date             |

All five files exist even when a lane is empty. A missing lane file is a failure, not an empty lane.

Nothing derived is stored. Boards, graphs, and rollups are rendered on demand and never committed.

## Writing a story

One story per file, `stories/<id>-<slug>.md`. The id is three digits and the slug is lowercase
kebab-case, and both must match the lane entry in both directions.

The heading sequence is fixed and gated. Every heading, in this order:

```text
## Goal
## Example
## Core
## In scope
## Out of scope
## Governed by
## Amends
## Acceptance
## Tasks
## Rabbit holes
## Done when
## Revisions
```

An epic is `epics/<id>-<slug>.md` and has its own fixed sequence:

```text
## Goal
## Example
## Core
## Out of scope
## Governed by
## Amends
## Done when
## Revisions
```

What each heading is for, in one line each: `Goal` is the outcome in a sentence; `Example` shows it
happening; `Core` is the one idea the story turns on; `In scope` and `Out of scope` are the
boundaries, and the second is where a rejected option goes with its reason; `Governed by` and
`Amends` are the two document directions below; `Acceptance` states the behaviour and names the tests
that prove it; `Tasks` is the checklist; `Rabbit holes` names each way the work could sprawl and its
escape; `Done when` is the condition for closing; `Revisions` records changes to the agreement made
after the story's own work began, and is `None.` until one happens.

Two things the shape gate catches: a heading missing or out of order, and — for a `story` or a
`spike` — no fenced block under `Example`. A `chore` needs no fence.

Write `None` rather than leaving a section empty. An empty section is indistinguishable from a
section nobody filled in.

Ids are unique across stories and epics alike, so one id names one thing anywhere in this directory.

## The lane entry

```yaml
lane: todo
stories:
  - id: "009"
    slug: release-readiness
    type: story
    points: 2
    summary: "Fails a release early when the version and the changelog disagree, naming the mismatch and the edit that repairs it."
    needs: ["006"]
    epic: "014"
    tags: [release]
    note: waits on the release gate landing first
```

`id`, `slug`, `type`, `points`, and `summary` are required. `type` is `story`, `spike`, or `chore`.
`summary` is one double-quoted line of 60 to 400 characters saying what the work is; `note` is
optional and says how the entry is being handled instead. In `closed.yml` and nowhere else, `outcome`
is `done`, `cut`, or `reshaped`, `closed` is an ISO date, and `reshaped` also requires
`succeeded_by`.

Points are units of irreducible human judgment, not time: `1` confirmation only, `2` one judgment,
`3` two judgments or one hard to reverse. There is no `4` — split the story along the judgments its
`Acceptance` already names.

The record is parsed by a flat canonical subset: flat mappings, one entry nesting level, flow
sequences on one line for `needs` and `tags`. Anchors, aliases, block scalars, and multi-document
YAML are rejected. Quote the id, because an unquoted `007` is octal 7 under YAML 1.1, and quote the
summary, because an unquoted scalar carrying a colon is invalid YAML.

## Ranking

An entry is eligible when every id in its `needs` is in `closed.yml` and no open question blocks it.

Two rules, both gated:

- R1, in `todo.yml` only: every eligible entry sits above every ineligible one. This is what makes
  the topmost entry a head read rather than a search.
- R2, in `backlog.yml` and `todo.yml`: no entry sits above an entry it needs. Only same-lane edges
  count; a dependency in another lane is not a position.

A blocking question lives in `open-questions.md`, not on the entry:

```text
Blocks: 004, 005 — the storage choice changes both interfaces
```

A comma-separated id list, then an optional em dash and a reason. Every named id must exist, none may
already be in `doing` or `review`, and at least one must still be open — a question whose every target
has closed is stale and is reported.

The rank repair is run explicitly and never from a hook. Validation has to stay falsifiable: a gate
that repairs what it is checking can never fail.

## Moving an entry

Cut the entry's block out of one lane file and paste it into another, then re-rank. Nothing else
changes: the id, slug, type, points, and summary travel with it.

Closing adds two fields and only then: `outcome` and `closed`. `done` delivered the goal, `cut`
delivered nothing, and `reshaped` was replaced by another entry, which `succeeded_by` names.
`closed.yml` is an append-only log ordered by close date, so a new entry goes at the end.

An entry may not sit in `doing` or `review` while anything it needs is still open, or while an open
question names it.

## Governed by, and Amends

`Governed by` is inbound. It names the individual sources the work session must load before it
starts. State the claim each one establishes in the carrying sentence, so a reader knows what the
source contributes without opening it.

`Amends` is outbound, and it is a promise. It names the documents this work must leave changed. Every
path is relative to the project root, must resolve, and is gated. Only the leading inline-code token
of a list item is treated as a path, so an assertion may mention a flag in inline code freely.

A document this work will create is written the same way with `new:` opening its assertion, as in
`` - `docs/reference/rate-limiting.md` — new: the threshold and the window ``. That path is not
required to exist, because an entry is written long before its work runs. Nothing checks that the
document was ever written, which makes the marker a claim you are making to a reviewer.

The part that is easy to skip: in the same change as the behaviour, the story's `Acceptance`
assertions are rewritten in the present tense into the amended document. The story keeps its original
acceptance as the agreement that was made; the amended document says what is true now. That transfer
is the whole point of the two fields, and no tool can see whether it happened.

## The gate

```bash
# validate; writes nothing
<GATE_VALIDATE>

# repair rank order; the one mode that writes
<GATE_FIX>
```

```text
0  the command did what was asked
1  a check it performs did not hold
2  the invocation itself was wrong
```

Diagnostics come in three classes. A failure names something the record cannot express correctly and
no tool can decide, and it exits non-zero. A ranking failure names an order contradicting the
dependency graph, and also exits non-zero. A warning names something the repair can fix on request,
and never reaches an exit code.

Run the validation after every planning change. Run the repair deliberately, look at the diff, and
validate again.

## What no gate catches

- An empty section passes. `None` is a statement; blank is an omission, and only a reader can tell
  them apart.
- A path that resolves is not thereby the right document. The gate proves a file exists, not that it
  governs the work or that the behaviour belongs in it.
- `Governed by` paths are not checked at all, and neither is an `Amends` path marked `new:`.
- Whether the acceptance assertion ever reached the amended document is invisible to every tool. It
  is the one thing this method depends on most and gates least.
- Whether a summary still describes the story it restates.

Each of those is a review responsibility, which is why they are written down here.

## Further reading

The method and the tooling: https://github.com/gubasso/plan-xp — and locally, `plan help` for the
commands this build carries and `man plan` for the full surface.

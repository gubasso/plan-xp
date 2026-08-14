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

A lane change is an act the program performs, never a file edit:

```bash
<GATE_MOVE>
```

The reason is that an edit changes the state and records nothing. Where an entry sits is only half of
what a record can say; when it arrived is the other half, and no lane file holds it. The verb writes
both, so the transition is a fact rather than something a reader has to reconstruct.

It moves the block unchanged, appends the event to `journal/<id>.tsv`, and repairs the ranking — all
of it, or none of it and a message naming the check that stopped it.

Closing adds two fields and only then: `outcome` and `closed`. `done` delivered the goal, `cut`
delivered nothing, and `reshaped` was replaced by another entry, which `succeeded_by` names.
`closed.yml` is an append-only log ordered by close date, so a new entry goes at the end.

An entry may not sit in `doing` or `review` while anything it needs is still open, or while an open
question names it.

The journal directory appears with the first transition. An entry that has never moved has no file,
which is the honest representation rather than a file holding nothing.

## Committing a transition

Optional, and off unless the project turns it on. A `commit` block in the config makes each
transition its own commit:

```yaml
commit:
  type: docs
  scope: plan
```

Both keys are required whenever the block is present, and neither has a default: the commit
convention is the project's. Without the block the record is written, what was written is reported,
and nothing is committed — which is also what `--no-commit` does for a project that has one.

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

The record has two halves and they must agree: an entry's last transition event names the lane it
sits in, and a closed entry's closing event carries the date the entry records. A disagreement is a
failure, and it names both sides — the tool cannot know which is the truth, so the repair is either
moving the entry or appending the event that takes it where it is.

An entry with no journal is held to none of that. A journal or nothing, with nothing in between,
which is what lets a record written before this rule existed keep passing.

Diagnostics come in three classes. A failure names something the record cannot express correctly and
no tool can decide, and it exits non-zero. A ranking failure names an order contradicting the
dependency graph, and also exits non-zero. A warning names something the repair can fix on request,
and never reaches an exit code.

Run the validation after every planning change. Run the repair deliberately, look at the diff, and
validate again.

## Planning with an epic

A planning session writes an epic and the stories that serve it. That is the plan: the entries a gate
accepts, a diff a reviewer can read, and a record that outlives the session that produced it.

An epic holds the end state and nothing operational. It carries no member list, no acceptance
criteria, and no ordering. Each story carries its own goal, acceptance, tasks, and points, because a
story is the unit of work and an epic is not.

Membership runs one way: an entry names its epic, and the document names no entries. Nothing to keep
in sync, and nothing that can go stale.

## Executing an epic

An execution session names the epic and is told what to start:

```bash
<GATE_EPIC>
```

The answer partitions into what is startable now and what is waiting, with each waiting entry naming
what it waits on. Prerequisites that serve another epic or none are in the answer too, marked — they
are part of the work, and a plan that hid them could not be executed.

Take one entry from the eligible group, work its story document, close it, and ask again. Ask again
every time, because closing an entry can make another eligible and can move the ranking underneath a
plan a session is still holding. An answer from ten minutes ago describes a record that no longer
exists.

What the answer is authoritative for: what serves the epic, what each entry waits on, and what is
startable now. What it is not: a schedule. Its ordering past the eligible set is the dependency
graph's reading, and choosing among several eligible entries is a person's call.

An agent that would rather parse than read has a machine format, and a session that can be handed a
path but not a pipe has a file:

```bash
<GATE_EPIC_JSON>
```

That file is a cache. It is rewritten on every call, read back by nothing, and required by no check —
the record is the authority, and a plan on disk is only ever a rendering of it.

## What no gate catches

- An empty section passes. `None` is a statement; blank is an omission, and only a reader can tell
  them apart.
- A path that resolves is not thereby the right document. The gate proves a file exists, not that it
  governs the work or that the behaviour belongs in it.
- `Governed by` paths are not checked at all, and neither is an `Amends` path marked `new:`.
- Whether the acceptance assertion ever reached the amended document is invisible to every tool. It
  is the one thing this method depends on most and gates least.
- Whether a summary still describes the story it restates.
- Deleting a journal file, which returns its entry to being held to nothing and cannot be told from
  an entry that never moved. It is visible in a diff, which makes it a reader's job.
- Whether the instant on an event is when the work actually moved. Nothing can check that.
- Whether an epic's members actually add up to its end state. The gate counts points and checks
  edges; whether the pieces reach the goal is the judgment the epic exists to hold.

Each of those is a review responsibility, which is why they are written down here.

## Further reading

The method and the tooling: https://github.com/gubasso/plan-xp — and locally, `plan help` for the
commands this build carries and `man plan` for the full surface.

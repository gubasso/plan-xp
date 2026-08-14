# The plan record

The subsystem that holds intent over time: five lane files, one document per unit of work, and a set
of rules about order. Two schemas, a linter, and a worked example implement it.

The exact fields are [Lane entry](../reference/lane-entry.md); the exact directory shape is
[Plan zone layout](../reference/plan-zone-layout.md). This page is why they are that way.

## Why a plan is not a documentation zone

Documentation describes what exists. A guide, a reference page, an explanation, and a decision
record all answer a question about a system that is already there.

A project also needs somewhere for what it will build next, what bounds that work, and which
unanswered questions prevent it. That is a different axis, not a fifth reader need: it crosses every
one of them without belonging to any.

```text
what exists:  guides | reference | explanation | decisions
intent:       plan
```

The consequence that matters is asymmetric. A guide becoming false is a defect. A lane entry moving
is the record doing its job. The plan zone is allowed to become false as work moves, which is
exactly why it must not be the home of any durable fact — those leave for the document that owns
them, while the closed story remains a historical account of the bargain that was struck.

## Lanes carry coordination, documents carry the work

Every zone has `backlog.yml`, `todo.yml`, `doing.yml`, `review.yml`, and `closed.yml`, even when one
is empty. The file is the lane, which is why an entry carries neither `status` nor `priority`:
membership is the filename and ranking is the sequence position. A field for either would be a
second store of something the record already holds, and a second store is what drifts.

The split between entry and document is the load-bearing one. The lane entry carries what only the
board needs — type, points, dependencies, epic membership, labels, outcome, close date. The story
document carries what the implementing session must act on — goal, scope, sources, amended
documents, acceptance, tasks, revisions. Neither repeats the other.

## Eligibility, and the two rules that follow from it

An entry is eligible when every id in `needs` is in `closed.yml` and no open question blocks it.
Two rules keep the order consistent with that predicate:

- R1: in `todo.yml`, no ineligible entry sits above an eligible one.
- R2: in `backlog.yml` and `todo.yml`, no entry sits above an entry it needs.

So the first entry in `todo.yml` is the work to start, and nobody has to check whether it is
actually startable. That is the whole return on the rules.

What the rules deliberately do not decide is priority. Promotion from backlog is a human choice, and
so is the order within a set of equally legal entries. The machine owns legality; a legal order a
person or an agent chose is never disturbed. This is why the writer is non-canonical: a different
legal permutation is a fixed point, not something to normalise.

`doing` and `review` need no ranking rules, because the lane gate already requires every dependency
closed and no blocking question. Position still reads top-first: the topmost entry of `doing.yml` is
the work in flight and is the current story whenever that lane is occupied.

## The closed log is not a queue

`closed.yml` is append-only and ordered by close date, ascending, with one day's closes keeping the
order they were written in. It is history.

A date out of sequence is reported and never gated, because the writer can restore it. Gating on a
fact a tool can repair buys friction and no falsifiability.

## Blocked is derived

Blocked is not a lane and not a stored field. Dependency blocking is `needs` on the entry. Decision
blocking is a `Blocks:` line in `open-questions.md`. A board renders both as a badge; nothing writes
one down.

Both edges are read by the record library rather than by whichever program happens to open the
questions file, so every reader answers the same way. That is not a tidiness claim: while only the
gate parsed the second edge, a view could name a blocked entry as the work to start and no test
disagreed with it.

A question cannot block work already in `doing` or `review` — if the work started, the question did
not block it — and it leaves when every target has closed. A question that blocks nothing belongs in
a drafts workspace, and the linter says so rather than letting it sit invisible.

## Epics: a field and a document

Work above three points splits, so a feature worth building is almost never one story. The pieces
then carry their own goals and none carries the goal they share. An epic is where that shared end
state lives: one document under `epics/`, and one `epic` field on the entries that serve it.

Four properties make it work, and each is a deliberate restriction:

Membership runs one way, from the entry to the document. The document names no members, because a
member list is an index of the record and goes stale on the next entry that joins or leaves. The
cost is real: to see one epic's members you search the lane files for its id. That search is always
right, and a list would only sometimes be.

Ids are shared with stories, so one id names one thing anywhere in the zone. A three-digit token in
any field resolves to exactly one artifact, and renaming an epic's slug never touches the entries
that serve it.

An epic is a gated reference, unlike a tag. A tag is a free label and nothing gates it, so a typo
makes a second label nobody notices. A mistyped epic id fails the record.

An epic is not a dependency. `needs` keeps sole ownership of what waits for what, so two members may
be independently eligible and one may close a month before another opens. Epics never enter the
ranking rules, and the repair never groups an epic's members together — an order the machine chose
by kinship would be priority, and the machine owns legality only.

An epic has no parent and names no epic. Nothing enforces that because there is nothing to enforce:
an epic has no lane entry, so there is no field in which a second level could be written.

## Completion is derived, and closed out is not done

An epic is closed out when every entry carrying its id sits in `closed.yml`. Nothing stores that.
There is no status field on an epic, and closing a story writes nothing extra.

Closed out is not the same as done. A `cut` member closes without delivering, so an epic can reach
the derived state with its goal unmet. That is why the document carries `Done when`: the record
knows when the work stopped, and only the document knows what was supposed to become true.

Two consequences follow, both deliberate. An epic whose every member is closed is a finished epic,
never a stale reference, so nothing reports it. And a member that closes as `reshaped` carries its
successor in `succeeded_by`, but that successor may serve a different epic or none — no gate catches
the drift, because re-scoping is exactly what reshaping is for.

An epic with no members yet is legal, and it is the normal way one starts: write the end state, then
decompose it. The cost of allowing that is `epics/` accumulating intent nobody is pursuing, with no
gate to say so. Retiring one is a review responsibility.

## The cost of the shape

A lane move changes two files. Closing a story may make another eligible, so the same change also
runs the repair and may touch `todo.yml`. That extra diff buys a record whose top never contradicts
its own dependency graph, and it is the price the design accepts on purpose.

## Unresolved

- Nothing reports an epic in `epics/` that no entry has served for a long time, and nothing can
  decide the threshold. It stays a review responsibility, which means it is a responsibility that
  will sometimes be skipped.
- Cycle time, review dwell, and rework rounds are named in the glossary and derived from repository
  history, but no verb reads that history yet. Until one does, the record holds no flow measure at
  all and velocity is the only portable one.
- A `reshaped` chain across several successors has no defined reading for velocity: each link counts
  through its successor, and a chain that ends in a `cut` delivers nothing through a series of
  entries that each looked accounted for.

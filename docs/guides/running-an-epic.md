# Running an epic

Decide whether a goal needs an epic, open one, and retire it. The mechanics are
[The plan record](../explanation/plan-record.md); this is the judgment.

## 1. Apply the test

Open an epic when a split produced pieces whose shared end state is invisible from any one of them.

That is the whole test. Work above three points splits, so a feature worth building is almost never
one story; the pieces then carry their own goals and none carries the goal they share. An epic is
where that shared end state lives.

Two stories rarely qualify. A tag is usually enough to find them again.

## 2. Check it against the anti-patterns first

Each of these is an epic that should not exist, and each is common:

- An epic that is a renamed story: it has one member and always will.
- A container opened before the split, holding a goal that would have fit in three points.
- An epic carrying acceptance criteria, which makes every member's own acceptance ambiguous.
- An epic per release or per quarter, which is a tag wearing a document.

If your candidate matches one, use a tag or split the story again.

## 3. Open it

Take the next id from the shared sequence. One id names one thing, so an epic never reuses a story's
id, and the linter rejects one that does.

```bash
PLAN_XP_DATA="$(dirname "$(dirname "$(command -v plan)")")/share/plan-xp"
mkdir -p docs/plan/epics
cp "$PLAN_XP_DATA"/init/templates/epic.md docs/plan/epics/014-session-hardening.md
```

Opening one before any member story exists is legal and is the normal order: write the end state,
then decompose it.

## 4. Write the end state, not a summary

`Goal` names what several stories reach together — not the mechanism, and not any one story's
outcome.

`Core` is the guarantee no member may cut. If the members can deliver everything else and still fail
this, it belongs here.

`Example` is a simulation, because the end state does not exist yet. Say what happens today and what
will happen instead, concretely.

````markdown
## Example

Today a restart recovers the session but the stored value is readable. At the end state both hold.

```console
$ strings /var/lib/sessionctl/demo.state | grep -c token
0
```
````

`Done when` states the objective condition that makes the end state true. It is not "every member
closed" — a `cut` member closes without delivering, so an epic can reach the derived closed-out state
with its goal unmet. That gap is exactly why this heading exists.

Four story headings are deliberately absent. An epic that grows `Acceptance`, `Tasks`, or
`Rabbit holes` has become a story above three points that was never split.

## 5. Carry the membership on the entries

```yaml
- id: "013"
  slug: oauth-hardening
  type: story
  points: 3
  needs: ["009"]
  epic: "014"
```

Membership runs one way. The document names no members, and adding a list to it is the one edit to
avoid: it is an index of the record and goes stale on the next entry that joins or leaves.

To see one epic's members, ask:

```console
$ plan epic 014
014  session-hardening   2/5 pts   1 open

eligible now
  013  story  3  todo  docs/plan/stories/013-oauth-hardening.md
```

The verb performs that search on every call, so its answer is always right. A list in the document
would only sometimes be.

It reports more than membership: the entries a member waits on are in the plan too, marked when they
serve another epic or none. Those are part of the work whether or not they carry this epic's id, and
a plan that hid them could not be executed.

## 6. Do not use it to sequence

An epic is not a dependency. `needs` keeps sole ownership of what waits for what, so two members may
be independently eligible and one may close a month before another opens.

The repair never groups an epic's members together, and that is deliberate: an order the machine
chose by kinship would be priority, and the machine owns legality only. Grouping belongs to the
reader's view, not to the record's order.

`plan epic` is that view. It orders the plan by the graph under a filter, so the epic contributes
selection and nothing else, and what it shows as startable is what the edges already said. Take one
entry from `eligible now` and ask again once it closes — the answer moves because the record did.

## The handoff to a working session

Writing the epic and its stories is the planning session's whole output. That is deliberate: an
ad-hoc plan lives in one session and dies with it, while this one is gated, diffable, reviewable, and
still there next week.

A later session is pointed at the epic and asks:

```console
$ plan epic 014
```

It takes one entry from `eligible now`, works that story document, closes it, and asks again. Asking
again is not optional. Closing an entry can make another eligible and can move the ranking, so a plan
a session has been holding describes a record that no longer exists.

For a session that would rather parse than read, `--json` emits the same answer against the shipped
schema; for one that can be handed a path but not a pipe, `--write` lands it under the user cache and
prints where. Neither is authoritative. The record is, and both are renderings of it.

## 7. Watch for the seam you got wrong

One entry serves one end state. There is no way to write two, and that is the design.

A story that seems to belong to two epics is usually a story that was split along the wrong seam,
and occasionally a story whose second membership was only ever a label. Split it again, or make the
second one a tag.

## 8. Retire it

Nothing reports an epic nobody is pursuing. `epics/` accumulates intent silently, and a directory of
end states the project has quietly abandoned is worse than no directory.

Retiring one is a review responsibility. Ask it at the same time you ask whether the charter is still
true.

An epic whose every member is closed needs no action: it is a finished epic, not a stale reference,
and completion is derived rather than stored.

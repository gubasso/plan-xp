# Transition journal

Why a lane change is written down, and why in this shape. The format itself is
[Transition journal](../reference/transition-journal.md).

## The problem it solves

A lane file says where an entry is now. It cannot say when the entry arrived, and the three flow
measures — age, dwell, rework — are all questions about arrival.

The obvious source is git. It is the wrong one, for three reasons that do not depend on each other: a
commit-per-transition workflow cannot be enforced, since `--no-verify` bypasses a local hook and a
server hook requires owning every receiving server; a squash merge collapses `todo → doing → review →
doing → review` into a single diff reading `todo → review`, and no parser can recover the round trip;
and requiring a git practice of an adopting project is a larger assumption than
[Host integration](./host-integration.md) permits.

So the record states the transition and git witnesses it.
[ADR-0022](../decisions/ADR-0022-a-lane-transition-is-a-recorded-event.md) carries the argument.

## Why a separate stream and not a field

A scalar field on the entry cannot hold a repeated `doing → review` round trip, and an array of them
is an event log embedded in a block that relocates on every rank repair.

Taskwarrior is the worked example: its `entry`, `start`, and `end` fields are single-valued, so
accumulated active time needs a separate log
([task format](https://github.com/GothenburgBitFactory/taskwarrior/blob/develop/doc/devel/rfcs/task.md)).
git-bug reaches the same conclusion from the other direction, putting `Time()` on its operation
interface so an operation carries its own instant rather than reading one off the enclosing commit
([git-bug](https://github.com/git-bug/git-bug)). GitHub keeps timeline events as a resource separate
from the issue, each with its own `created_at`
([timeline API](https://docs.github.com/en/rest/issues/timeline)).

## Why one file per entry

Merge arithmetic decides it. A single shared log takes an append at its end from every concurrent
transition, so any two branches that each moved anything conflict — on unrelated work, in a file no
person wrote. Per-entry streams conflict only when two branches moved the same entry, and that is
precisely the case where a person should look.

towncrier rejects both reading git history and appending to one shared file, in the same breath and
for these two reasons ([towncrier](https://github.com/twisted/towncrier)). Its news fragments are one
file per change, and the merge behaviour is why.

## Why the timestamp is written the one way

RFC 3339, UTC, `Z` suffix, second precision — so lexical order is chronological order. A sort needs
no date parsing, a monotonicity check is a string comparison, and the linter stays inside the
dependency budget [Validation](./validation.md) sets.

Fossil replays ticket change artifacts in the order of the timestamp each artifact carries rather
than in check-in order, and says plainly that this works only while the machine clocks are close to
reality ([bug theory](https://fossil-scm.org/home/doc/tip/www/bugtheory.wiki)). That caveat is why an
event dated after now is a failure here: a clock that is wrong makes every derived measure wrong, and
silently.

## Two halves of one record

The lane files stay authoritative for current state and stay the reviewable diff. The journal is
authoritative for transitions. Neither is derived from the other, so the gate holds them in
agreement: an entry's last event names the lane it sits in, and a closed entry's closing event
carries the date the entry records.

The rule is a journal or nothing. An entry with a journal is held to it entirely; an entry without
one is held to none of it. Nothing sits in between, which is what lets a record written before the
journal existed keep passing rather than needing dates nobody can honestly supply.

Those checks are what make the pair one record rather than two stores. Without them, the journal is a
second place the same fact lives — which is exactly what
[the charter](../plan/charter.md) forbids.

## Unresolved

- Deleting a journal returns its entry to grandfathered, and no gate can tell that from an entry that
  never moved. It is visible in a diff and is a review responsibility, which is the honest limit of
  what a record check can claim.
- Nothing proves the verb was used. A hand-appended event and a scripted one produce a record the
  gate accepts, and that is correct: the invariant is about the record, not about the keystrokes.
- Nothing reads the journal for a measure yet. The format is here and the checks run, but age, dwell,
  and rework are [a story](../plan/stories/013-plan-flow.md).
- A journal cannot be schema-validated, so an editor gives no feedback on a line as it is typed. The
  linter is the only reader that judges the format.
- Nothing records who performed a transition, or why. Each field lands with a measure that reads it,
  and neither has one.

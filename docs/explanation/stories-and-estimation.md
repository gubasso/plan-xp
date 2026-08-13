# Stories and estimation

What a unit of work is, how large it may be, and what the budget means. The field definitions and
the scale itself are [Lane entry](../reference/lane-entry.md); this page is why.

## The unit

A story is one vertical, demonstrable change. It crosses the necessary layers, names an observable
outcome, and is small enough to accept as one conversation.

Three types, and the difference matters to exactly one gate:

- `story` for customer-visible behaviour;
- `spike` for time-boxed research whose result is an answer;
- `chore` for necessary work without a customer-visible outcome.

A story and a spike must show an outcome under `Example`, so both carry a fence the linter checks. A
chore has no customer-visible outcome to show, so it does not.

Stories decompose into tasks, and tasks do not become separate plan records. The story stays the
unit of intent, ranking, acceptance, and history. A task list that has grown into a second record is
a story that should have been split.

## What a point counts

A point is one unit of irreducible human judgment: a decision a test cannot settle and a person must
accept by eye. Only `1`, `2`, and `3` are legal values.

This is the whole argument, and it is a claim about what is scarce. When agents do the implementing,
throughput is not the constraint — more agent capacity produces more diffs, and every diff still
needs a person to accept the judgments inside it. The queue that forms is a review queue. So the
estimate counts reviewer attention, and deliberately does not predict elapsed time, agent effort,
diff size, file count, or task count.

`4` is not a value on purpose. There is no ceiling to raise: work that carries more than three
judgments splits along the judgments its own `Acceptance` section already names, which is usually
the seam that was going to be found in review anyway.

## Core and cuts

Each story names a non-negotiable `Core` and an ordered `In scope` remainder, least valuable last.

When the work exceeds what one story can carry, the least valuable remainder is cut first. Never
cut correctness, tests, review, or security — those are not remainder, they are what makes the
result acceptable at all.

If the core alone requires more than three points, the guarantee splits before work begins. A split
leaves each piece carrying its own goal and none carrying the goal they share, which is precisely
the gap an epic fills; see [The plan record](./plan-record.md).

Cutting planned remainder is the normal response to pressure and needs no revision entry. Changing
the goal, the core, the acceptance, or any other part of the agreement does, and that is what
`Revisions` is for: the agreement changed, and the change stays visible.

## Velocity is a budget, not a score

Velocity is the sum of points from entries with `outcome: done` and a `closed` date inside an
iteration. It is derived on every read and never stored.

`cut` delivers nothing to count. `reshaped` counts through its successor, so a re-scoped piece of
work is not counted twice and not lost.

Read it as the number of judgments one reviewer can absorb per iteration. More agent throughput
raises the review queue rather than this capacity, which is the practical reason the number is worth
having at all.

The charter states the cadence for a reader and `.plan-xp.yml` carries it in the form a tool reads.
Changing either restarts the series, because a window of a different length is a different
measurement.

## What is deliberately not specified

Planning against velocity, and calibrating the scale for a particular team, are separate practices.
This method defines what a point counts and how the number is derived; it does not tell a project
how many to commit to.

## Unresolved

- The scale has no calibration procedure, so two projects using it produce numbers that are not
  comparable — and nothing says so at the point of use.
- Nothing derives velocity yet. The definition is here and the anchor is validated, but the view is
  [a story](../plan/stories/012-plan-velocity.md).
- A `reshaped` chain of more than one link has no defined reading, and a chain ending in a `cut`
  delivers nothing through entries that each looked accounted for.

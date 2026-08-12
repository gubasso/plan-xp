# Writing a story

Write one story that is worth reviewing. Finish this and the story passes the shape gate and gives
its work session everything it needs.

The heading list is [Story and epic headings](../reference/story-headings.md). This is how to fill
it in.

## 1. Take the id and open the file

Ids are three digits and shared with epics, so one id names one thing anywhere in the zone. Take the
next unused one.

```bash
PLAN_XP_DATA="$(dirname "$(dirname "$(command -v check-plan)")")/share/plan-xp"
cp "$PLAN_XP_DATA"/init/templates/story.md docs/plan/stories/007-rate-limit.md
```

The filename is `<id>-<slug>.md` and must agree with the lane entry in both directions.

## 2. Name the outcome, not the mechanism

`Goal` is one sentence about what becomes observably true.

```markdown
## Goal

A caller that exceeds the per-key limit is rejected rather than served.
```

Not: "add a token bucket to the middleware". That is how, and how is the implementing session's
business.

## 3. Show it from the reader's side

`Example` is the heading most often filled in badly, and the gate only proves that an example-shaped
answer exists.

Use concrete values and real output. When the behaviour does not exist yet, say what happens now and
what will happen instead.

````markdown
## Example

The fourth request in one minute is rejected; today it succeeds.

```console
$ for n in 1 2 3 4; do request /search; done
200 200 200 429
```
````

A description of a transcript is not a transcript. "The endpoint returns an error when the limit is
exceeded" is a sentence about an example, not an example.

A `story` and a `spike` need at least one fence here; the linter checks for it. A `chore` does not,
because it has no customer-visible outcome to show.

## 4. Separate the core from the cuts

`Core` is the guarantee that is never cut. `In scope` is the negotiable remainder, most valuable
first and cut from the bottom.

```markdown
## Core

A request over the limit is rejected.

## In scope

- A `Retry-After` header on the rejection.
- A metric counting rejections.

## Out of scope

- Per-route limits.
```

If the core alone needs more than three points, split the guarantee before work begins rather than
writing a four-point story. Never cut correctness, tests, review, or security — those are not
remainder.

## 5. Wire the references

`Governed by` names what the session must load. `Amends` names what the work must leave changed.
Both are covered in [Wiring your project's documents](./wiring-your-project-docs.md).

## 6. Make acceptance falsifiable

Every assertion names the test that proves it.

```markdown
## Acceptance

- The fourth request in one minute is rejected — `limits::burst`.
- A rejection carries `Retry-After` — `limits::retry_after`.
```

An assertion with no named test is a wish. The point value is a count of the judgments in this
section that a test cannot settle, so a vague `Acceptance` also makes the estimate meaningless.

## 7. Pre-authorise the escapes

`Rabbit holes` is where a known trap gets its answer in advance, so the session does not stop to ask.

```markdown
## Rabbit holes

- Distributed counters — escape: single-node only for this story.
- Clock skew — escape: use the monotonic clock and note it.
```

An escape written after the session hit the trap is a revision, not a rabbit hole.

## 8. Write the difference, and nothing else

Lean is placement, not length. A sentence still needed after the story closes belongs to the document
that owns it; the story states only what changes.

The test: delete the sentence. If a durable fact disappeared with it, it was in the wrong file.

## 9. Add the entry and check

```yaml
lane: todo
stories:
  - id: "007"
    slug: rate-limit
    type: story
    points: 2
    needs: []
```

```console
$ check-plan docs/plan
$ echo $?
0
```

## 10. Keep the agreement visible

Once work begins, cutting planned remainder is normal and needs no entry. Changing the goal, the
core, the acceptance, or any other part of the agreement goes in `Revisions`, one line each.

```markdown
## Revisions

- 2026-08-20: dropped `Retry-After`; the client ignores it, so the metric moved to Core.
```

## What no gate will catch

Whether the point value names real judgments, whether the example is concrete, and whether the prose
is lean. All three are review responsibilities; see the
[review checklist](../reference/review-checklist.md).

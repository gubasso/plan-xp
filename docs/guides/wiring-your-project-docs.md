# Wiring your project's documents

Connect a story to the documentation your project already has, in whatever shape it already has it.
Finish this and every reference in your record resolves, and a work session knows what to read
before it starts.

Why the contract is shaped this way is [Host integration](../explanation/host-integration.md).

## 1. Confirm the project root is right

Every reference is relative to your project root, and that root is the directory holding
`.plan-xp.yml`, found by walking up from the directory you hand the linter. So the first thing to
check is that the file is where your project root is, and that `plan_dir` still describes reality.

```console
$ cat .plan-xp.yml
plan_dir: docs/plan
iteration:
  start: "2026-08-17"
  length_days: 14
$ plan validate docs/plan
```

If the declaration is stale you get a named failure rather than a wrong root:

```console
$ plan validate docs/plan
/srv/my-project/.plan-xp.yml: plan_dir 'documentation/work' does not name the plan directory given (docs/plan)
```

If there is no config file anywhere above the zone, there is no root to resolve against and nothing
is guessed:

```console
$ plan validate docs/plan
.plan-xp.yml: required file is absent at or above docs/plan — the plan directory and the iteration anchor are decisions, not facts
```

## 2. Choose the documents, from what you already have

There is no correct answer to look up here. Pick the documents your project actually keeps, in the
form it actually keeps them.

Two projects, both correct:

A project running a documentation method with Diátaxis zones:

```yaml
# .plan-xp.yml
plan_dir: docs/plan
```

```markdown
## Governed by

- `docs/explanation/rate-limiting.md#the-token-bucket` — the bucket is per-key, not per-connection
- `docs/decisions/ADR-0007-limits-are-per-key.md` — why per-key was chosen over per-connection

## Amends

- `docs/reference/rate-limiting.md` — the threshold and the window
- `docs/reference/http-errors.md` — new: the 429 response body
```

A project with a flat directory of notes and a `work/` subdirectory for its plan:

```yaml
# .plan-xp.yml
plan_dir: documentation/work
```

```markdown
## Governed by

- `documentation/limits.md#buckets` — the bucket is per-key, not per-connection
- `NOTES.md#2026-07-limits` — the discussion that settled it

## Amends

- `documentation/limits.md` — the threshold and the window
```

Neither is preferred by the tool. The second names a file at the repository root, outside the
documentation directory entirely, and that is fine: `plan_dir` locates the zone, it is not a fence
around what may be referenced.

## 3. Write Governed by

Inbound. Name the individual sources the work session must load, and state what each one establishes
in the carrying sentence.

```markdown
## Governed by

- `docs/explanation/sessions.md#storage` — the store is opaque at rest
```

State the claim, not the coordinates. A reader must understand what the source contributes without
opening it; the link is for the detail, not for the point. Link to a stable heading anchor rather
than to a line number.

If your project keeps a design page per subsystem, name that page rather than eleven decision
records. That is what a subsystem page is for, and it is the difference between a session loading
one document and a session loading a bibliography.

Write `None.` when a story genuinely has no governing source.

## 4. Write Amends

Outbound, and it is a promise. Name the documents this work must leave changed, and the assertion
each one must end up carrying.

```markdown
## Amends

- `docs/reference/rate-limiting.md` — the threshold and the window
- `docs/reference/http-errors.md` — new: the response body
```

Rules that are actually gated:

- The path is relative to your project root. An absolute path is rejected on its shape alone.
- The path must resolve, unless the assertion opens with `new:`. Mark a document this work will
  create that way, because a story sits in the backlog long before its work runs.
- Only the leading inline-code token of a list item is treated as a path, so an assertion may
  mention a flag or a function in inline code without it being resolved.

Write `None` when the story changes no document — a chore never does, and internal work with
unchanged behaviour has nothing to state. Write the word; an empty section is indistinguishable from
a section nobody filled in.

## 5. Complete the transfer when the story closes

This is the step the whole doctrine depends on, and no tool can see it.

In the same commit as the behaviour, rewrite the story's acceptance assertions into the amended
document in the present tense.

The story said, before the work:

```markdown
## Acceptance

- The fourth request in one minute is rejected — `limits::burst`.
```

The reference page says, after it:

```markdown
## Thresholds

Three requests per key per minute are accepted. The fourth is rejected with 429.
```

The story keeps its original acceptance as history. Later stories change the live document without
rewriting earlier stories, and repository history connects each line to the commit and story id that
produced it — which is why the document carries no inverse list of stories.

## 6. Verify

```console
$ plan validate docs/plan
$ echo $?
0
```

Then prove the check is live rather than vacuous, once:

```console
$ sed -i 's#`docs/reference/rate-limiting.md`#`docs/reference/never-written.md`#' \
    docs/plan/stories/007-rate-limit.md
$ plan validate docs/plan
docs/plan/stories/007-rate-limit.md:31: Amends path does not exist: docs/reference/never-written.md
$ git checkout docs/plan/stories/007-rate-limit.md
```

## What no gate will catch

The linter proves a path resolves. It does not prove the document is the right one, that it genuinely
governs the work, or that the acceptance assertion ever reached it. A path marked `new:` it does not
open at all, so nothing catches a promise nobody kept. `Governed by` paths are not checked at all.

All five are review responsibilities, and they are listed in the
[review checklist](../reference/review-checklist.md) precisely because nothing else will catch them.

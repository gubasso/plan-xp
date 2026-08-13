# Story and epic headings

The two fixed heading shapes, and the on-disk layout of a story. Both shapes are gated by `MD043`
through the configurations in
[`share/init/markdownlint/`](../../share/init/markdownlint/); wiring them is
[Gating heading shapes](../guides/gating-heading-shapes.md).

## Story layout

```text
<plan zone>/stories/
  007-rate-limit.md       the story; always
  007-rate-limit/         traces, fixtures, or diagram sources; only when needed
```

The optional sibling directory never contains a second narrative document. Durable behaviour belongs
in a document the project owns, and a hard-to-reverse choice belongs in the project's decision
record. The story file never moves when artifacts appear, and record references use its stable id.

The filename is `<id>-<slug>.md` and both halves must agree with the lane entry. The linter checks
the agreement in both directions: an entry with no file, and a file with no entry, are each
reported.

## Story headings

Every heading is present, including an empty `Tasks` or `Revisions` section. Empty means the question
was considered and there is nothing to record. `Amends` is the exception: it names paths or the
literal `None`, never nothing.

```text
Goal          one observable outcome, not the mechanism
Example       that outcome shown as a transcript, request and response, or before and after
Core          the guarantee that is never cut
In scope      negotiable remainder, least valuable last
Out of scope  explicit no-gos
Governed by   individual sources the work session must load
Amends        documents the work must leave changed, or None
Acceptance    assertions and the tests that prove them
Tasks         decomposition as a GFM checklist
Rabbit holes  known traps with pre-authorized escapes
Done when     objective completion condition
Revisions     changes to the agreement after work began
```

The linter additionally requires a fenced block under `Example` for a `story` and a `spike`. It is
optional for a `chore`, because a chore has no customer-visible outcome to show.

The template is [`share/init/templates/story.md`](../../share/init/templates/story.md).

## Epic headings

An epic borrows the story's grammar for an end state a set of stories reaches, so a reader learns one
shape rather than two.

```text
Goal          the end state several stories reach, as one observable outcome
Example       that end state shown concretely; a simulated transcript is fine
Core          the guarantee no member story may cut
Out of scope  explicit no-gos binding every member
Governed by   individual sources every member session must load
Amends        documents this end state expects to change, or None
Done when     the objective condition that makes the end state true
Revisions     changes to the agreement after the first member opened
```

Four story headings are deliberately absent:

- `In scope` orders a remainder against a point budget, and an epic has no budget — its remainder is
  which stories exist.
- `Acceptance`, `Tasks`, and `Rabbit holes` are obligations on a work session, and no session
  implements an epic.

An epic that grows them has become a story above three points that was never split.

The title line is `# <id> — <short title>` for both shapes. The template is
[`share/init/templates/epic.md`](../../share/init/templates/epic.md).

## Governed by and Amends

`Governed by` names the individual sources the work session must load, inbound. `Amends` names the
documents the work must leave changed, outbound. Both name paths relative to the project root.

```markdown
## Amends

- `docs/reference/rate-limiting.md` — the threshold and the window
- `docs/reference/http-errors.md` — new: the response body
```

Only the leading inline-code token of a list item is treated as a path. An identifier inside the
assertion that follows is prose and is not resolved, which is what lets an assertion mention a flag
or a function by name.

An assertion opening with `new:` declares a document the work creates. Its path is held to the same
shape rules and is not required to exist.

What the linter checks about those paths, and what it deliberately does not, is
[Host integration](../explanation/host-integration.md).

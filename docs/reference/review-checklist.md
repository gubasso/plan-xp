# Review checklist

The gate for a change to a plan record. Each check is derived from an owning page; the owner wins if
the wording differs.

Items marked `no gate` are the ones a tool cannot decide. They are listed here precisely because
nothing else will catch them.

## Opening a story

Owners: [Stories and estimation](../explanation/stories-and-estimation.md) and
[Story and epic headings](./story-headings.md).

- [ ] The entry uses `story`, `spike`, or `chore`, and `1`, `2`, or `3` points.
- [ ] The point value names the human judgments it counts. No gate.
- [ ] Core is distinct from ordered negotiable scope, and work above three points splits.
- [ ] Every fixed heading is present, and a story or spike carries an Example fence.
- [ ] The Example demonstrates concrete reader-side behaviour. No gate on its quality.
- [ ] Prose describes the change; durable facts live at their owners. No gate on leanness.
- [ ] No sentence narrates history: no `formerly`, no `used to`, no `this replaces`, no provenance
      note. A decision record and this story's own `Revisions` are the only homes for it. No gate.
- [ ] Source references state their claims and link to anchors rather than to line coordinates.
- [ ] `Governed by` names individual sources; `Amends` names the documents the session must change.
- [ ] Every `Amends` path marked `new:` is genuinely a document the work creates. No gate: the linter
      never opens a path a marker exempted.
- [ ] Acceptance assertions name tests, tasks are a checklist, and every known trap has an escape.

## Changing the record

Owners: [The plan record](../explanation/plan-record.md) and
[Validation](../explanation/validation.md).

- [ ] All five lane files exist and match the lane schema, and `.plan-xp.yml` matches its own.
- [ ] Every entry's `summary` says what the work is, and still describes the story document it
      restates.
- [ ] Every id is unique across stories and epics, every entry has one matching story file, and
      dependencies exist without a cycle.
- [ ] Every `epic` names a document that exists, and no entry serves two end states.
- [ ] Work in `doing` or `review` has no open need and no blocking question.
- [ ] `todo` keeps eligible entries first, and backlog and todo respect dependency order.
- [ ] Closing a story records its outcome and close date, appends it to the bottom of `closed.yml`,
      then runs `check-plan --rank-fix` before read-only validation.
- [ ] A `reshaped` entry's successor carries the epic the work actually serves. No gate.
- [ ] A closed story that amends a document leaves its acceptance assertion there in the present
      tense. No gate on this content transfer.
- [ ] Only `--rank-fix` reorders `closed.yml`, and no hook invokes the writer mode.

## Changing an epic

Owner: [The plan record](../explanation/plan-record.md).

- [ ] The epic states an end state no single member delivers, shown as a concrete example.
- [ ] Its id comes from the shared sequence, and the file is named `<id>-<slug>.md`.
- [ ] It lists no member stories, carries no status, and names no parent epic.
- [ ] Every fixed heading is present, and `Amends` names paths that resolve or are marked `new:`, or
      `None`.
- [ ] `Done when` states the condition that makes the end state true, not that every member closed.
- [ ] The epic earns a document: a one-member epic is a story, and a label is a tag.
- [ ] An epic nobody is pursuing is retired. No gate; `epics/` accumulates intent silently.

## Changing the host binding

Owner: [Host integration](../explanation/host-integration.md).

- [ ] `plan_dir` still describes where the zone actually sits.
- [ ] A moved or renamed document has its `Amends` and `Governed by` references updated with it.
- [ ] A reference names a document that genuinely governs or is genuinely changed. No gate: the
      linter proves the path resolves and nothing more.

## Verification

- [ ] Relative links and markdown checks pass.
- [ ] Both schemas, every lane file, every config, and the linter pass.
- [ ] The record passes `check-plan` with no warning it was not meant to carry.

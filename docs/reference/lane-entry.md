# Lane entry

The fields of one entry in a lane file, and the points scale. The shape is owned by
[`share/schema/plan-lane.schema.json`](../../share/schema/plan-lane.schema.json), which sets
`additionalProperties: false`: an unknown field is a typo, not an extension point.

Why these facts live on the entry rather than in the story document, and what that split buys, is
[The plan record](../explanation/plan-record.md).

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
```

## Fields

| Field          | Required             | Type                           | Notes                                                  |
| -------------- | -------------------- | ------------------------------ | ------------------------------------------------------ |
| `id`           | yes                  | three digits, quoted           | unique across stories and epics alike                  |
| `slug`         | yes                  | lowercase kebab                | a cache of the story filename suffix                   |
| `type`         | yes                  | `story`, `spike`, `chore`      | decides the Example-fence gate                         |
| `points`       | yes                  | `1`, `2`, `3`                  | units of irreducible human judgment                    |
| `summary`      | yes                  | quoted string, 60–400 chars    | what the entry is, in one line                         |
| `needs`        | no                   | flow sequence of ids, unique   | ids that must close before this entry is eligible      |
| `epic`         | no                   | one id                         | a gated reference to a document under `epics/`         |
| `tags`         | no                   | flow sequence of slugs, unique | free labels; nothing gates on a tag                    |
| `outcome`      | in `closed.yml` only | `done`, `cut`, `reshaped`      | required there, forbidden elsewhere                    |
| `closed`       | in `closed.yml` only | ISO date                       | required there, forbidden elsewhere                    |
| `succeeded_by` | with `reshaped` only | one id                         | required when `outcome: reshaped`, forbidden otherwise |
| `note`         | no                   | free prose                     | how the entry is being handled                         |

`id` is quoted because an unquoted `007` is octal 7 under YAML 1.1. `needs` and `tags` use flow
style on one line so a complete edge stays greppable.

## Summary against note

They divide by subject. `summary` says what the work is, and every entry has one. `note` says how the
entry is being handled — why it is parked, who is waiting on it, what to know before picking it up —
and most entries have none.

Write the summary double-quoted and on one line. An unquoted scalar carrying a colon is valid to the
linter's parser and invalid to YAML, and a folded scalar that wraps is outside the canonical subset
entirely. The floor is 60 characters because a restatement shorter than that is the title again; the
cap is 400 because a story that needs more prose already has a file for it.

Both bounds are the schema's. The linter records the field and judges none of it, so an overlong
summary is caught where every other local shape is.

There is no `status` field and no `priority` field. Membership is the filename and ranking is the
sequence position, so both would be a second store of a fact the record already holds.

## The points scale

A point is one unit of irreducible human judgment: a decision a test cannot settle and a person must
accept by eye.

```text
1  Confirmation only: named tests settle acceptance, with at most one unchanged contract.
2  One judgment: an interface, name, message, or existing contract needs human reasoning.
3  Two judgments, or one hard-to-reverse judgment such as a schema or a security control.
4+ Not a value. Split the story along the judgments already named in Acceptance.
```

The scale estimates reviewer attention, which is the scarce resource when agents do the
implementing. It does not predict elapsed time, agent effort, diff size, file count, or task count.
Why that is the right thing to count is
[Stories and estimation](../explanation/stories-and-estimation.md).

## The Blocks grammar

A blocking edge from a question is written in `open-questions.md`, not on the entry:

```text
Blocks: 004, 005 — the storage choice changes both interfaces
```

A comma-separated id list, then an optional em dash and a reason. Every named id must exist in some
lane, none may already be in `doing` or `review`, and at least one must still be open — a question
whose every target has closed is stale and is reported.

## The canonical YAML subset

A lane file uses flat mappings, one entry nesting level, and flow sequences for lists. Anchors,
aliases, block scalars, and multi-document YAML are rejected.

This keeps the linter dependency-free — bash, coreutils, grep, sed, awk, and nothing else — and
keeps the record readable without a YAML processor. A plan record should stay human-scannable before
a project's toolchain exists.

# Transition journal

One append-only stream per entry, recording every lane change it has made. The reasoning is
[Transition journal](../explanation/transition-journal.md); this page is the format.

## Location

```text
<plan_dir>/journal/<id>.tsv
```

The id is the filename, so it is never written inside the file — the same reason an entry carries no
`status`. One file per entry is what keeps a merge conflict meaningful:
[ADR-0024](../decisions/ADR-0024-a-transition-journal-is-one-stream-per-entry.md).

A file is created on an entry's first transition and never deleted. An entry that has never moved has
no file, which is the honest representation of an entry with no transitions — not a file holding
zero events.

## The line

Three tab-separated fields, one event per line, appended:

```text
2026-08-13T09:00:00Z	todo	doing
2026-08-14T10:00:00Z	doing	review
2026-08-14T16:00:00Z	review	doing
```

| Field  | Value                                                                                |
| ------ | ------------------------------------------------------------------------------------ |
| `at`   | RFC 3339 in UTC, `Z` suffix, second precision. Lexical order is chronological order. |
| `from` | The lane left. One of `backlog`, `todo`, `doing`, `review`, `closed`.                |
| `to`   | The lane entered. Same five.                                                         |

The instant is written the one way so a sort needs no date parsing, which is what lets the checks
below stay inside the dependency budget [Validation](../explanation/validation.md) sets: `awk -F'\t'`
reads the whole format, and nothing else is required.

An entry that returns to a lane it has already occupied simply appends another line. The stream is
the history, and no line is ever rewritten.

## What is checked

| Condition                                               | Class   |
| ------------------------------------------------------- | ------- |
| a line that is not three non-empty tab-separated fields | failure |
| a lane name outside the five                            | failure |
| an instant not in the canonical form                    | failure |
| an event dated after now                                | failure |
| a journal whose id sits in no lane                      | failure |
| an event older than the line above it                   | warning |
| a last event naming a lane other than the entry's       | failure |
| a closed entry whose last event does not name `closed`  | failure |
| a closing event dated other than the `closed` field     | failure |

A future instant is a failure because a clock that is wrong or a value that was invented makes every
measure derived from the journal wrong. Order is a warning because a person reading two adjacent
lines can repair it and nothing downstream breaks meanwhile.

The last three span both halves of the record, and they are what make the lane files and the journal
one record rather than two stores. The tool cannot know which side of a disagreement is the truth —
the entry may have been moved by hand, or the event may name the wrong lane — so the diagnostic
states both and offers the two repairs rather than picking one.

An entry with no journal is held to none of it. That is the whole grandfathering rule: a journal or
nothing, with no state in between, which is what lets a record written before the journal existed
keep passing.

## What no gate catches

- Whether the instant is when the work actually moved. Nothing can check that, which is why
  [ADR-0022](../decisions/ADR-0022-a-lane-transition-is-a-recorded-event.md) treats git as a witness
  rather than a source.
- Whether an entry with no journal never moved, or moved before the journal existed. Both look the
  same on disk, and that is the price of the grandfathering rule.
- Deleting a journal file, which returns its entry to grandfathered and cannot be told from an entry
  that never moved. It is visible in a diff, which makes it a review responsibility rather than a
  gap nobody can see.
- Any of it by schema. A JSON Schema would need a JSON parser to validate what it describes, and that
  is the dependency the whole format avoids. The cost is that an editor gives no instant feedback on
  a journal line.

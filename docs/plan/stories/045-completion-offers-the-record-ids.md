# 045 — Completion Offers the Record Ids

## Goal

Typing part of an id and pressing Tab completes it from what the program says the record holds, so
the promise the completion already makes about verbs holds for ids too.

## Example

```console
$ plan move the-rec<TAB>
$ plan move the-record-library-answers-eligibility-and-order-4c1a doing
```

Today the same keystroke offers a directory listing, because the completion has no source of ids and
falls through to filenames.

## Core

The completion promises only what the binary carries. Ids come from the verb that answers them, and a
shell that cannot reach the record offers nothing rather than offering a guess — the same rule the
file already applies to the verb list, applied to the other thing it could get wrong.

## In scope

- Id completion in the argument position of the verbs that take one.
- The lane names in the position where a verb takes a lane.
- An empty result when the id source exits non-zero or prints nothing, rather than a fallback to
  files or directories.

## Out of scope

- Completing flags for a verb that has none.
- Caching the id list. A completion that answered from a stale cache would promise an id the record
  no longer holds.
- Fuzzy or subsequence matching. The shell's own prefix behaviour is what a reader expects, and
  ambiguity lists candidates the way every other completion does.
- A completion for any shell other than bash. One is installed today and this story adds no second.

## Governed by

- `docs/plan/stories/044-plan-ids.md` — the verb this completion reads, and the guarantee that it
  never gates.
- `docs/explanation/command-surface.md` — the derived verb set, and the principle the completion file
  already states about promising what the build carries.
- `docs/reference/diagnostics.md` — the exit codes the completion has to treat as an absent answer.

## Amends

- `completions/plan.bash` — id completion and lane completion.

## Acceptance

- An id prefix completes from the record — `plan_cli::completion_offers_record_ids`.
- An unreachable or empty id source yields no candidates and no file fallback —
  `plan_cli::completion_offers_nothing_when_the_record_is_unreadable`.
- The verb list still completes, unchanged — `plan_cli::completion_offers_the_shipped_verbs`.

## Tasks

- [ ] Add the id case to the completion function, sourced from the verb.
- [ ] Add lane completion where a verb takes a lane.
- [ ] Write the two cases against the worked example.

## Rabbit holes

- Falling back to a directory listing when the id source is silent — escape: an empty reply is the
  honest answer, and the file already says why.
- Caching the list because the call looks expensive — escape: the record is small and a stale
  completion is a wrong one.

## Done when

Tab completes an id from the record on every verb that takes one, offers nothing when it cannot reach
the record, and the completion file's stated rule is true of ids as well as verbs.

## Revisions

None.

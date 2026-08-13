# Measurement: the extractable surface of `bin/check-plan`

The spike's output. It answers Q-001 with a number and a recommendation, and changes no shipped file.

Measured against `bin/check-plan` at 641 lines.

## What would move

Each unit is named by what it produces, and by the verbs that would need it. A verb that resolves a
plan directory needs the root; a verb that reads an entry needs the scan; a verb that ranks or
sequences needs the predicate.

```text
unit                          lines   consumed by
----------------------------  -----   ---------------------------------------------
read_config                      22   validate, velocity, and every verb that resolves a root
root walk + presence + agree     44   every verb
parse_lane                       28   validate, next, board, epics, graph, velocity, flow
flow_list                        13   validate, next, board, graph
lane scan loop                   53   validate, next, board, epics, graph, velocity, flow
is_closed                         1   validate, next, board, graph, velocity
eligible                          5   validate, next, board
lane_ids                          6   validate, board, graph
                              -----
                                172   of 641 lines
```

The remaining 469 lines are `validate`'s own work or the writer's: `check_amends` (33), the story and
epic filename scans (60), cycle detection (26), the R1 and R2 checks (20), the closed-date warning
(13), `stable_toposort` (23), `desired_lane_order` (22), `rewrite_lane` (26), and `report_slots` (31).
None of it has a second consumer.

## The finding the line count understates

The largest extractable unit is not a function. The lane scan is a top-level `for` loop over the five
lane files that populates eleven associative arrays — `LANE_OF`, `INDEX_OF`, `NEEDS_OF`, `SLUG_OF`,
`TYPE_OF`, `EPIC_OF`, `OUTCOME_OF`, `CLOSED_OF`, `SUCC_OF`, `LINE_OF`, `BLOCKED_OF` — and calls `fail`
as it goes.

That loop is the state every view needs, and extracting it is not a move. It has to become a function
that populates the same globals and reports through a sink the caller supplies, because `next` wants
to name a bad entry differently from how `validate` names it, and `fail` today writes to stderr and
sets one script-global `status`.

That reshaping is the real cost of extraction, and it is the number the line count does not carry.

## What each option costs

Extraction costs proof. The suite proves `check-plan` whole: every one of its cases runs the program
end to end against a zone, so no case would survive as a unit test of a sourced function. A library
with no cases of its own is a shipped artifact proven only through one consumer, which this project
gates against. The bill is unit cases for `parse_lane`, `flow_list`, `read_config`, and the scan, with
`check-plan` staying the integration case it already is.

Shelling out costs a second parser, and does not avoid the first. A verb that runs `check-plan` learns
one bit — the record is coherent — and still has to read the lane files itself to say anything about
them. `plan next` needs the topmost eligible entry, which means `parse_lane`, `flow_list`, the scan,
and `eligible` all over again in a second implementation, drifting against the one the linter uses.
The verb also cannot see what the linter rejected: it gets an exit code where it needs the reason.

Shelling out is cheaper only for a verb that wants the exit code and nothing else, and `validate` is
the only such verb.

## Recommendation

Extract. 172 of 641 lines move, which is 27 percent, and the alternative does not avoid writing a
parser — it writes a second one and keeps it in step by hand.

Land it as `lib/record.sh`, sourced by the loader the way `lib/core.sh` already is, exposing the scan
as one function that fills the arrays and takes a diagnostic callback. `bin/check-plan` sources it and
keeps every check that has no second consumer.

The reshaping of `fail` into a caller-supplied sink is the one design decision this hands to 004. It
is a small interface and it is the interface every later verb inherits, so 004 should name it in its
own `Core` rather than discover it while writing `next`.

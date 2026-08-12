# 003 — Spike: Share the Record Parser, or Shell Out

## Goal

An answer to whether `plan` extracts a sourced library from `check-plan` or shells out to it, backed
by a measurement rather than a preference.

## Example

The spike reports how much code would actually move, which is the number the decision turns on.

```text
candidate for extraction, by function:
  parse_lane            27 lines   used by: validate, next, board, graph, velocity
  flow_list             13 lines   used by: validate, board, graph
  eligible               5 lines   used by: validate, next, board
  lane_ids               6 lines   used by: validate, board
  read_config           16 lines   used by: validate, velocity
                       ---
                        67 of 570 lines
```

Today the answer is a guess, and the guess decides the shape of every verb after it.

## Core

A number, and a recommendation that follows from it. The spike changes no shipped file.

## In scope

- Measure the extractable surface of `bin/check-plan` by function and by consuming verb, against the
  `lib/` slot the layout already reserves.
- State what extraction costs: the suite currently proves `check-plan` whole, and a sourced library
  needs its own cases or the proof weakens.
- State what shelling out costs: a second parse of the same files, and a view that cannot see what
  the linter rejected.

## Out of scope

- Writing the library. The spike answers; 004 implements.
- Changing `bin/check-plan`.

## Governed by

- `docs/explanation/validation.md` — the linter owns cross-file facts and accepts a canonical YAML
  subset, which is the surface being measured.
- `docs/explanation/command-surface.md` — the `lib/` and `libexec/` split the extraction would land
  in, and what the loader already expects of a library file.
- `docs/reference/diagnostics.md` — the checks that would have to keep passing either way.

## Amends

None.

## Acceptance

- The report gives extractable lines by function and by consuming verb — review.
- The report states the proof cost of each option — review.
- No file outside the spike's own note is modified — `git diff --stat`.

## Tasks

- [ ] Measure and write the note.
- [ ] Record the answer in `open-questions.md`, closing Q-001.

## Rabbit holes

- Starting the extraction because the measurement required reading the code — escape: the spike is
  time-boxed and its output is an answer.

## Done when

Q-001 is closed with a recommendation and the number behind it, and 004 can start without re-opening
the question.

## Revisions

- Inherited from draft id 008.

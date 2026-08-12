# 012 — `plan velocity`

## Goal

Points closed per iteration is answerable from the record, so the review budget is a number rather
than a feeling.

## Example

```console
$ plan velocity docs/plan
2026-07-06..2026-07-19   ████▌      4 pts
2026-07-20..2026-08-02   █████▊     5 pts
2026-08-03..2026-08-16   ██▎        2 pts (partial)
```

Today the anchor is validated and nothing reads it.

## Core

Only a `done` outcome counts. A `cut` story delivered nothing, and a `reshaped` one counts through
its successor.

## In scope

- Join the points in `closed.yml` to the iteration windows the config anchors.
- Mark the current window partial, because a window still open is not a data point.
- A window with no closes renders at zero rather than being omitted, or the series lies by omission.
- Group-by through `datamash` when present, an awk loop otherwise.

## Out of scope

- Forecasting, or any average across windows. The number is a budget, not a prediction.
- Counting anything other than points. Elapsed time and diff size are not what a point measures.
- Reading history. Velocity is the portable committed measure precisely because it is not derived
  from a clone.

## Governed by

- `docs/explanation/stories-and-estimation.md` — what a point counts, which outcomes count, and why
  velocity is read as reviewer capacity.
- `docs/reference/config.md` — the anchor and the window length, and that changing either restarts
  the series.
- `docs/decisions/ADR-0012-a-program-may-declare-optional-runtime-dependencies.md` — `datamash` is
  optional, so the fallback ships in the same change.
- `docs/explanation/terminal-rendering.md` — the column chart is row-read, so the value is in the
  glyph.

## Amends

- `docs/explanation/command-surface.md` — the shipped verb list.
- `docs/reference/config.md` — `iteration` stops being read by nothing.
- `docs/explanation/stories-and-estimation.md` — the unresolved item saying nothing derives velocity.
- `man/plan.1.scd` — one verb leaves the unimplemented list.

## Acceptance

- A `cut` entry contributes nothing — `plan_velocity::cut_counts_zero`.
- A `reshaped` entry counts through its successor — `plan_velocity::reshaped_counts_forward`.
- The current window is marked partial — `plan_velocity::partial_window`.
- A window with no closes renders at zero — `plan_velocity::empty_window_is_drawn`.
- The number is identical with and without `datamash` — `plan_velocity::fallback_agrees`.

## Tasks

- [ ] Implement the window join and the outcome arithmetic.
- [ ] Add the `datamash` path and its fallback.
- [ ] Draw through the toolkit from 007.
- [ ] Write the arithmetic and fallback cases.

## Rabbit holes

- Averaging to a forecast — escape: the number is a budget.
- Omitting an empty window because the chart looks better — escape: that is the series lying.

## Done when

Velocity is answerable for any record that validates, and the two dependency paths agree.

## Revisions

- Inherited from draft id 012.

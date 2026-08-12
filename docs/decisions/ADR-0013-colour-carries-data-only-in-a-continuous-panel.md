# ADR-0013: Colour carries a panel's data only where no row is read alone

## Context and Problem Statement

A terminal with 24-bit colour unlocks a real technique: a half block whose foreground paints the
upper half-cell and background the lower doubles a chart's vertical resolution, letting a twelve-week
cumulative flow diagram fit in fourteen rows.

It also sets a trap. Strip the escapes from that diagram and fourteen identical rows of `▀` remain —
every bit of its meaning was in the colour. The same test against an aging chart leaves bar lengths
and threshold marks intact and fully readable.

A blanket rule fails in both directions. Never colour-only forfeits the resolution. Colour is
guaranteed, so use it produces panels that cannot be grepped, diffed, pasted, or read by someone with
deuteranopia — and a red-to-green threshold ramp is exactly that failure.

## Considered Options

- Colour is decoration everywhere; glyphs always carry the value.
- Colour is free; use it wherever it renders best.
- Split the rule by how the panel is read.

## Decision Outcome

Chosen option: split the rule by how the panel is read.

A panel a reader scans as a continuous field, taking a shape rather than a row — a cumulative flow
diagram, a heatmap — may let colour carry its data alone. Its own documentation says so, because a
reader who pastes it and gets uniform blocks should have been told in advance.

Every panel whose rows are read individually — board, epics, aging, velocity — puts the value in the
glyph and uses colour only to reinforce it. Bar length is the reading; a threshold band gets a mark
as well as a hue.

The test is mechanical and belongs in the suite: strip the escapes and assert what survives.

## Consequences

- Good: the resolution is available where it pays, and no row-level panel loses meaning to a pipe, a
  colour-blind reader, or a paste.
- Bad: two classes to keep straight, and the continuous panels are genuinely second-class artifacts.

## Status

Proposed

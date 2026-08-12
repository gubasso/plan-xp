# ADR-0012: A view may declare optional runtime dependencies

## Context and Problem Statement

The declared runtime is bash, coreutils, grep, sed, and awk. That holds for a linter, and it is what
makes the linter droppable into any project.

It does not hold for a renderer. Measured against a real record, `gum` joins variable-height columns
without the off-by-one every hand-rolled board has, and `datamash` replaces a loop with one line.
Forbidding them buys nothing a reader values; requiring them breaks the property that a consumer can
install this and have it work.

## Considered Options

- Keep the runtime closed and hand-roll every renderer.
- Make the tools hard requirements of the program.
- Permit optional dependencies that improve output and never gate it.

## Decision Outcome

Chosen option: permit optional dependencies that improve output and never gate it.

The base runtime is unchanged and still produces every panel. Each optional dependency owes three
things in the same change: an entry in this project's devShell, a probe carrying a version floor, and
a declared fallback the program uses when the tool is absent, naming the degradation in one line
rather than degrading silently.

`docs/reference/diagnostics.md` owns the manifest of probes, because that is where a reader already
goes to find out what a run can tell them.

Probing happens at verb entry, never mid-render: a dashboard that prints three panels and then dies
leaves a reader worse off than one that refuses.

Two probes are not about presence at all and gate regardless. A UTF-8 locale, or Block Elements
misalign under the padding rule. And 24-bit colour, or the ramps ADR-0013 permits degrade
unrecognisably.

## Consequences

- Good: panels a shell cannot draw, with the program still installable anywhere.
- Bad: closure cost is real, and a fallback path is a second implementation that can rot untested.
  The first candidate this rule was written for, `d2` at roughly thirty times the rest of the set,
  was declined under it — which is the rule working rather than a reason to distrust it.

## Status

Proposed

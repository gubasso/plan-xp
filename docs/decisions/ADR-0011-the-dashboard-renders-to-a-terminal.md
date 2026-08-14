# ADR-0011: The dashboard renders to a terminal and to nothing else

## Context and Problem Statement

A dashboard needs a rendering target, and the obvious framing presumes a file: an output flag, a
guard refusing to write inside a plan directory, an ignore entry for the output path. That
presumption carries more design than the renderer does.

The question underneath is who reads a panel. Agents already read the record: the lane files are
schema-validated YAML and every derived fact is one parse away. A second serialisation would
re-encode what its only machine reader already has.

## Considered Options

- A writer matrix — text, Markdown, HTML, JSON — selected by a flag.
- Self-contained HTML with inline SVG, as the rendered form.
- Terminal text as the single rendering target.

## Decision Outcome

Chosen option: terminal text is the only rendering target.

Machine formats are rejected because the record is already one. Markdown needs no writer: a panel
pasted into a `text` fence renders unchanged anywhere a fence renders, and no formatter reformats
inside one. HTML would be a second target with no reader the first does not already serve.

A TUI is rejected on purpose rather than on cost. Its payoff is dragging cards between lanes, and a
lane move is exactly the judgment this record reserves to a person.

Two layouts, one breakpoint at 100 columns, read from `stty size`. `tput` is ncurses and outside the
declared runtime. Below the breakpoint lanes stack and `todo` leads, because stacked reading order
is priority order.

A second rendering target requires its own record. This is not a deferral: no target is planned.

## Consequences

- Good: one renderer, golden-file tested by the existing suite; sharing costs a paste; no ignore path
  and no write guard exist to get wrong.
- Bad: no URL to link, and a panel cannot be read on a phone. Screen readers do badly with columns,
  so every panel must open with its headline fact in prose.

## Status

Accepted

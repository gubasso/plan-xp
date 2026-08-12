# ADR-0001: The unit of work is a story in one file

## Context and Problem Statement

A planning method needs one unit that carries intent, ranking, acceptance, and history. Splitting
those across a tracker, a task list, and a design note means four artifacts drift and none of them is
the agreement.

## Considered Options

- A task tree, where any node may be the unit.
- A story per directory, with the narrative split across several files.
- One story, one Markdown file, with an optional sibling directory for artifacts.

## Decision Outcome

Chosen option: one story, one Markdown file. A story is one vertical, demonstrable change that
crosses the necessary layers, names an observable outcome, and is small enough to accept as one
conversation.

Tasks live inside the story as a checklist and never become separate records. A task list that has
grown into a second record is a story that should have been split.

An optional sibling directory named `<id>-<slug>/` holds traces, fixtures, and diagram sources. It
never holds a second narrative document, so the story file never moves when artifacts appear and a
reference by id stays stable.

A task tree was rejected because a unit that may be any node is not a unit: ranking, estimation, and
acceptance all need one level to attach to.

## Consequences

- Good: one file is the whole agreement, greppable and diffable, and a rename never splits it.
- Bad: a story with substantial artifacts has its content in two places, and nothing enforces that
  the sibling directory stays non-narrative.

## Status

Accepted

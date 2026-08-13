# ADR-0021: The method travels with the zone

## Context and Problem Statement

A scaffolded record is a format nobody explained. The agent that will write most of the stories
arrives in a project it did not adopt, finds five lane files and a template, and learns the rules
from diagnostics. Pointing it at this repository is the obvious fix and the wrong one: the adopting
project may be offline, and this repository documents its own `HEAD` rather than the build that was
installed.

## Considered Options

- Link the plan-xp documentation from the scaffold.
- Copy the documentation set into the host.
- Ship one self-sufficient method document into the zone.

## Decision Outcome

Chosen option: one document, at `<plan_dir>/AGENTS.md`.

The zone is the only directory the scaffold created, so it is the only place plan-xp may own a file.
A per-directory `AGENTS.md` is found by opening the directory the work is in, which means nothing has
to be wired for it to be read. A root-level file would be either a clobber or litter.

Self-sufficient means every instruction can be carried out from inside the adopting project. It
carries the two heading sequences, the lane entry fields and the canonical subset, the two ranking
rules, the move-and-close procedure, the inbound-and-outbound reference split, and the gate as
literal commands. The plan-xp URL appears once, as further reading, and there are no relative links,
because each would resolve into a stranger's tree.

Version skew is handled by substitution rather than by prose: the payload carries placeholders for
the gate commands, and the scaffold fills them from what the installed build actually carries. A
document already shipped into someone else's repository can then never name a command their `plan`
does not have.

Copying the documentation set was rejected because it is a second source of truth in a repository
nobody here can update.

## Consequences

- Good: an agent can act correctly with no network and no checkout of this project.
- Bad: one more document to keep true, and its heading blocks can drift from the gated shape unless a
  test compares them.

## Status

Proposed

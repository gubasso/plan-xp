---
digest-of: docs
last-synced: 2026-08-12
token-estimate: 550
---

# AGENTS

## Scope

The documentation about plan-xp, organised by reader need. The product itself — the program, the
schemas, and the shipped data — is outside this directory; see the repository root `AGENTS.md`.

## Rule ownership

| Question the agent arrives with                           | Owning file                             |
| --------------------------------------------------------- | --------------------------------------- |
| How does a project adopt this?                            | `guides/adopting-plan-xp.md`            |
| How does a story reference the project's own documents?   | `guides/wiring-your-project-docs.md`    |
| How is one story written?                                 | `guides/writing-a-story.md`             |
| When is an epic worth opening, and how is one retired?    | `guides/running-an-epic.md`             |
| How are the two heading shapes gated?                     | `guides/gating-heading-shapes.md`       |
| What are the config keys and what defaults do they have?  | `reference/config.md`                   |
| What fields may an entry carry, and what do points count? | `reference/lane-entry.md`               |
| What headings must a story or an epic have?               | `reference/story-headings.md`           |
| What modes, exit codes, and checks exist?                 | `reference/diagnostics.md`              |
| What shape does a project create?                         | `reference/plan-zone-layout.md`         |
| What must pass before a planning change merges?           | `reference/review-checklist.md`         |
| What does a term mean?                                    | `reference/glossary.md`                 |
| Has this bug in a tool we depend on been seen before?     | `reference/known-issues/`               |
| How does the record fit together, and why?                | `explanation/plan-record.md`            |
| What binds a zone to the project that owns it?            | `explanation/host-integration.md`       |
| What owns validation, and why is it split?                | `explanation/validation.md`             |
| What shape is the program, and what does this build ship? | `explanation/command-surface.md`        |
| What is a unit of work, and what does a point count?      | `explanation/stories-and-estimation.md` |
| What can a terminal draw, and what does it cost?          | `explanation/terminal-rendering.md`     |
| Why is the project shaped this way?                       | `decisions/`                            |
| What is being built next?                                 | `plan/`                                 |

## Non-negotiables

- plan-xp requires that a host project has a documentation directory and asserts nothing else about
  it. No page here may reintroduce a fixed document layout, a required methodology, or a default
  path for the two config keys.
- Reference must be true of what exists. A capability that is only a story belongs in `plan/`, never
  in `reference/` — an empty scaffold a reader trusts is worse than an absence.
- A subsystem page exists only for a subsystem that exists, and ends with an `Unresolved` list that
  names gaps rather than deciding them.
- A decision record is frozen once accepted. It gains a status change or an amendment pointer; its
  body is never rewritten to describe the present.
- No bold and no italics anywhere. Identifiers and paths go in inline code, and every fenced block
  declares a language, with `text` when none applies.
- Nothing here indexes the filesystem. A list earns its place by what its entries teach, never by
  the directory existing.

## Maintenance

- Regenerate when the shape of `docs/` changes.
- This digest is a map, never a rules home; the owning page wins on disagreement.

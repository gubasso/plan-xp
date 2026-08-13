# 028 — The Scaffold Teaches the Transition Rule

## Goal

An agent working in an adopting project reads, in that project, that a lane change is `plan move` and
never a file edit — and finds the gate that holds it to it.

## Example

The method document a scaffolded zone carries, after this story:

```text
## Moving an entry

plan move <id> --to <lane>

Do not edit a lane file to change lane membership. The transition is what the
record measures, and an edit records nothing. The gate fails a record whose
lane and journal disagree, and it cannot tell which of the two is wrong.

Closing:  plan move <id> --to closed --outcome done
```

And what a reader does with it, in their own project, having read nothing else:

```console
$ cd my-great-project
$ plan move 001 --to doing
docs/plan/lanes/todo.yml     -1 entry
docs/plan/lanes/doing.yml    +1 entry
docs/plan/journal/001.tsv    +1 event  todo -> doing
[main 2c9d4e1] chore(plan): move 001 first-story from todo to doing
```

Today the same section teaches the cut and the paste, which is the procedure this epic replaces.

## Core

The rule travels with the zone and is actionable inside the adopting project, with no network and no
checkout of this repository — the property ADR-0021 exists to protect.

The verb name is substituted at emission, never written in prose, so a document already sitting in
somebody else's repository can never name a command their `plan` does not carry.

## In scope

- The `Moving an entry` section, rewritten from a procedure into a rule, with the reason attached:
  an edit changes the state and records nothing, and the record measures the transition.
- The gate section gains the invariant and its two repairs, so the failure a reader meets is one the
  document already explained.
- `What no gate catches` gains the journal deletion, alongside the empty section and the path that
  resolves but does not govern. That list is the honest inventory, and an omission from it reads as a
  guarantee.
- The `commit` block, taught as an opt-in with its two required keys and what its absence means, so a
  project that wants one commit per planning decision can turn it on without reading this repository.
- `<GATE_MOVE>` joins the placeholders `plan::init::gate` fills from the installed build, beside the
  two the payload already carries.
- The journey case gains a transition: install, init, write a story, gate, move, gate again, and
  confirm the journal holds exactly one event. It runs from an installation rather than from this
  checkout, which is the whole point of the case story 020 established.
- `docs/guides/adopting-plan-xp.md` — the sequence a reader is walked through gains the move.

## Out of scope

- Creating `journal/` at scaffold time. It is created by the first transition, and an empty directory
  the scaffold made would be a promise the record has not yet earned.
- A first story, still. What the project builds next is the project's judgment.
- Copying this epic's decision records into the host. The method document states the rule and the
  reason; a record of why the option was chosen belongs where it was decided.
- Teaching a git workflow. The commit block is offered and explained; whether the project wants it is
  the project's call, and nothing degrades without it.
- Rewriting the sections about writing a story, ranking, or the two reference directions. This story
  touches the three that the transition changed.

## Governed by

- `docs/decisions/ADR-0021-the-method-travels-with-the-zone.md` — the self-sufficiency requirement,
  the reason there are no relative links, and the substitution mechanism this story extends.
- `docs/decisions/ADR-0022-a-lane-transition-is-a-recorded-event.md` — the rule being taught, and the
  reason it is a rule rather than a preference.
- `docs/explanation/host-integration.md` — the boundary everything the scaffold writes stays inside.
- `docs/reference/transition-journal.md` — the format the document describes in one sentence and does
  not restate.
- `docs/plan/stories/020-the-adoption-journey-is-gated.md` — the journey case this story extends, and
  why it runs from an installation.

## Amends

- `share/init/AGENTS.md` — the move rule, the invariant in the gate section, the journal deletion in
  what no gate catches, and the commit block.
- `libexec/commands/cmd_init.sh` — `plan::init::gate` resolves a third placeholder.
- `docs/guides/adopting-plan-xp.md` — the walked sequence includes a transition.
- `docs/decisions/ADR-0021-the-method-travels-with-the-zone.md` — an `Amended by` line, because the
  substituted set grew and the record's body stays frozen.
- `test/journey.bats` — the transition step.

## Acceptance

- The emitted document names the verbs the installed build carries and no others —
  `method::the_gate_it_names_is_the_gate_this_build_ships`.
- No placeholder survives into an emitted zone — `method::no_unsubstituted_placeholder`.
- The document contains no relative link and no path into this repository —
  `method::self_sufficient`.
- A scaffolded project can move an entry and pass its own gate, driven from an installation —
  `journey::move_is_gated`.
- That move leaves exactly one event in the entry's journal — `journey::one_event_per_move`.
- The document's heading blocks still match the shapes the gate enforces — `method::heading_shapes`.
- A scaffolded project with no `commit` block moves and gates identically —
  `journey::commit_is_optional`.

## Tasks

- [ ] Rewrite `Moving an entry` as a rule with its reason.
- [ ] Add the invariant to the gate section and the deletion to what no gate catches.
- [ ] Document the `commit` block as an opt-in.
- [ ] Add `<GATE_MOVE>` to the payload and to `plan::init::gate`.
- [ ] Extend the journey case with a move and a journal assertion.
- [ ] Amend the adoption guide.

## Rabbit holes

- Writing the verb name into the payload prose because substitution is fiddly — escape: a document
  already shipped can then name a command the reader's build does not have, which is the failure
  ADR-0021 exists to prevent.
- Restating the journal format in the method document — escape: one sentence saying an event is
  recorded is what a writer needs; the format is the tool's business and the reference page's.
- Explaining this epic's reasoning in the payload — escape: the host needs the rule and the reason it
  binds, not the alternatives it beat.
- Adding a relative link to this repository's reference page — escape: it resolves into a stranger's
  tree.

## Done when

A project that runs `plan init` receives a method document that makes the transition rule actionable
with no network, the verb names in it come from the build that emitted it, and a test drives a
scaffolded project through a move and its gate from an installation.

## Revisions

None.

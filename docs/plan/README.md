# Plan

What this project is building next, and what bounds it. This is the record plan-xp validates, kept by
plan-xp's own linter, which is the dogfooding test: a plan zone that cannot survive its own linter is
a defect in the method.

## Where to start

The topmost entry of `lanes/doing.yml` is the work in flight. When that lane is empty, the topmost
entry of `lanes/todo.yml` is what to start: ranking is legal by construction, so the first entry is
always eligible. Open its story under `stories/`, and load the individual sources its `Governed by`
section names.

## What bounds it

`charter.md` states the outcome, the pillars every story is judged against, and the no-gos.
`.plan-xp.yml` at the project root carries the plan directory and the iteration cadence a tool reads. An entry may name an
epic under `epics/`, which holds an end state no single story delivers.

## What can stop it

`needs` on an entry names the ids that must close first. `open-questions.md` names decisions that
block specific ids until they are answered. Neither is a stored status; both are read from the
record.

## What already happened

`lanes/closed.yml` is an append-only log ordered by close date. It is history, not a queue. It is
empty: no story has started.

## A note on what ships

A capability named in a story here is not a capability this build has. `plan help` is the authority
on what ships, and it names the unimplemented set explicitly rather than staying silent about it.

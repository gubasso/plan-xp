# The plan zone

The project's perishable record: what is being built next and what bounds it.
Documentation elsewhere in `docs/` describes what exists; this directory
describes intent over time, and it is allowed to become false as work moves.

- `charter.md` — what the project is for, and what it will not do.
- `config.yml` — what a tool reads and the record cannot supply.
- `open-questions.md` — questions that block named entries.
- `lanes/` — five files. Membership is the filename; ranking is the position.
- `stories/` — one document per unit of work.
- `epics/` — one document per end state several stories reach.

The topmost entry of `doing.yml`, or of `todo.yml` when `doing.yml` is empty, is
the current story. Nothing stores that; it is read off the record.

```bash
check-plan docs/plan
```

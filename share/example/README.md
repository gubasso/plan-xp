# example-project

A worked project, not a bare plan zone. It exists so the linter has something
real to run against and so a reader can see what the two config keys are for:
this directory is the project root, `docs/` is its documentation directory, and
`docs/plan/` is the zone.

The three documents its stories amend are deliberately three different shapes —
a reference page, a decision record, and a plain note — because plan-xp asserts
only that a named path resolves. Which shape a project uses is the project's own
choice.

```bash
plan validate docs/plan
```

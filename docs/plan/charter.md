# plan-xp — Charter

## What this is for

A planning method a project can adopt without adopting a documentation methodology, and the tooling
that proves its record obeys the method.

## Pillars

- The method and the tool are one deliverable. Neither changes alone.
- The host stays unassumed. A project has a documentation directory; everything else is its own.
- A shipped artifact is proven by a gate, never asserted by prose.
- The record is plain files first. It stays readable before a project has a toolchain.
- The method this project teaches is the method this project plans with.

## No-gos

- No default for a path a project must declare. A value guessed on a project's behalf is a value
  nobody can be wrong about.
- No second store of anything the record or the filesystem already holds. Repository history is not
  among them: a rebase rewrites it, a squash deletes it, and a shallow clone never carries it, so it
  is an external store this method may not lean on.
- No capability documented as reference before it exists. Unbuilt work lives here.
- No compiled artifact. This project ships scripts and documents a reader can read.

## Iteration

Two weeks. Each iteration closes stories whose points were accepted by review, and velocity is read
as the number of judgments one reviewer absorbed. The cadence is stated here for a reader and in
`.plan-xp.yml` for a tool; changing it restarts the velocity series.

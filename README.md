# forthgraph

A peer product and service to meshgraph-ils, following the rubygraph
example: the same product slice (source loader, graph store,
projections, read-only serving) rebuilt in **pForth + SQLite**.
Third stack in the cross-stack family. NOT a production claim -
meshgraph-ils stays the production system of record; forthgraph never
writes to the engine, never touches the guest, never serves public
routes.

Outputs are counts reconciled against the meshgraph-ils pins (an
independent cross-stack oracle). MeSH 2026 release pins: descriptors
31,110; qualifiers 76; tree leaves 65,360; descriptor-qualifier
adjacency 633,885.

## Layout

- `bin/` - instruments (register.rb: append-only hash-chained JSONL
  register writer/verifier; Ruby by ruling, the register is an
  instrument, not product code)
- `t/` - the rehearsal harness (T{ -> }T assertion word set + gate
  runner; born-under-test)
- `prereg/` - the frozen prereg (P1-P6, KU1-KU6)
- `register/` - the hash-chained verdict register (LOCAL ONLY,
  gitignored)
- `data/` - staged sources and SQLite store (LOCAL ONLY, gitignored)

## Toolchain

- pForth V2.2.0 (built from source, commit
  e5617638c3a397c644fe82c6301711867a0ca1bf), 64-bit cells
- SQLite (version pinned at S1)
- Ruby (Homebrew) for instruments only

## Rules

- No verdict without a run; no run without a prereg.
- Corrections are new entries, never edits.
- Printed, not assumed. Measured, not guessed.
- The standing frame rule applies: we never insist on a programming
  language, programming paradigm, or storage method with respect to a
  given problem or range of problems. The frame is the hypothesis.

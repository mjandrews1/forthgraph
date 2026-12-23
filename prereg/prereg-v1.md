# forthgraph prereg v1 - FROZEN Dec 23 2026

Copied from the scoping doc (canvas sections 5-6), with the first-contact
facts pinned below. No edit after the freeze; corrections are new register
entries. The scoping doc (canvas sections 3-4, runbook, planning artifacts)
is the authoring system of record; this file is the frozen pin.

## Pinned toolchain (first contact, Dec 23 2026)

- pForth V2.2.0, commit e5617638c3a397c644fe82c6301711867a0ca1bf,
  built on the M1 MacBook Pro via platforms/unix `make all` ->
  `pforth_standalone`. Cell size 8 (64-bit), little-endian dictionary.
- Ruby (Homebrew) for the register instrument ONLY, per the Dec 23
  ruling: the register is an instrument, not product code; the product
  is pure pForth.
- Standing pForth loop rules (corrections entry 4, kernel-read facts):
  counted loops use `?DO` with start=0 and limit=count; never `DO` with
  start > limit; LOOP terminates on index EQUALITY, not less-than.

## 5. Preregistered questions (pinned BEFORE any run)

**P1 (equivalence/oracle).** Does a pForth + SQLite loader over the same
staged 2026 bytes reproduce the meshgraph-ils pinned counts EXACTLY?
Acceptance: descriptors 31,110; qualifiers 76; tree leaves 65,360;
descriptor-qualifier adjacency 633,885. Any delta is LISTED with a
hypothesis, never hand-waved. (Pins come from the meshgraph engine
census; if a newer release is ever staged, re-pin from the engine
census first, never from forthgraph's own output. Scope rule carried
from rubygraph v1.9: AllowableQualifier-scoped qualifier capture,
counted kept-once dedupe, no mid-record rescue, fail loud, one
transaction.)

**P2 (what a no-framework stack looks like).** What machinery does the
five-language matrix shed in a stack with no XML parser, no ORM, no
HTTP server, and no test framework - and what honesty machinery is
irreducible? (Extends rubygraph's P2 answer across stacks.)
Acceptance: a written table, machinery by machinery, verdict backed by
what S1-S4 actually needed, not by anticipation.

**P3 (traversal placement).** For the MeSH subtree of a chosen root
(default D009157, Myasthenia Gravis), do a SQLite recursive CTE and a
pForth walk return the SAME set, and what does each cost? Note the
honest inversion: the CTE arm runs inside SQLite, the walk arm is pure
pForth over the graph - two runtimes by the nature of the split.
Acceptance: set-difference empty both directions; timings printed;
one written finding, order-of-magnitude only.

**P4 (service honesty).** Can the meshgraph serving contract (absent
key = honest empty 200, never 5xx; unknown route = 404; never a wrong
answer) hold from a hand-rolled loopback listener, given pForth has no
sockets in its standard set? The transport probe (KU2) precedes route
authoring; if the honest downgrade (request REPL) is chosen, the
downgrade is recorded as a finding, never hidden.
Acceptance: behavioral tests pinned before the route is written;
empty and absent classes exercised explicitly; read-only open ABORTS
at boot, never mid-request.

**P5 (doctrine portability, third stack).** Do the instruments (prereg,
hash-chained register, census counters, printed-not-assumed, fail-loud)
port to a third stack unchanged in spirit? The rehearsal harness is
the first evidence: the proof-of-life gate (pass right, fail wrong,
die never) closed GREEN Dec 23 2026 with four corrections logged.
Acceptance: the register is a hash-chained JSONL, verifiable by a
re-walk; every correction is a new entry, never an edit.

**P6 (scale ceiling).** DEFERRED, GATED: at what corpus size does the
pForth+SQLite posture bite (dictionary space, single writer)?
Runs only after S1-S5 close; measured on a real staged corpus, not
synthetic.

## 6. Known unknowns (preregistered, resolved by probe, not assumption)

1. **KU1 SQLite access path.** No Sequel-equivalent exists for Forth.
   Candidates: (a) custom C functions compiled into pForth wrapping the
   sqlite3 C API; (b) sqlite3 CLI bridge; (c) hybrid. Probe BEFORE
   authoring S1; register the probe result before choosing.
2. **KU2 serving transport.** Candidates: (a) C-level socket binding;
   (b) inetd-style handoff; (c) honest request-REPL downgrade. Probe at
   S4, not before.
3. **KU3 XML parsing.** Working hypothesis: hand-rolled byte-level
   recognizer in pForth, because the P1 oracle is about the stack.
   Settled by rehearsal evidence at S1, not pre-decided.
4. **KU4 pForth build on M1.** RESOLVED Dec 23 2026 (toolchain pinned
   above). Superseded by: extension-mechanism facts for KU1 Arm A
   (pForth custom C functions), unknown until the probe.
5. **KU5 memory/cell posture at load scale.** 731k+ facts through a
   Forth dictionary: unknown until the first real rehearsal on the desc
   fixture. Dictionary-space telemetry printed at load.
6. **KU6 encoding seam.** gzip sniff must be byte-wise (rubygraph's
   encoding-seam lesson). desc2026.gz gzip magic verified byte-wise
   Dec 23 2026 (1f 8b 08 08).

## Sources of record (staging gate, inherited verbatim)

- ~/Projects/rubygraph/data/source/desc2026.gz (16,812,612 bytes, md5
  bf95d4f1096bf3f001bc174b6f8aede6) and qual2026.xml (290,948 bytes,
  md5 7c7582f20b3b6d1d68f19e4280f526b1) - the same bytes rubygraph
  loaded. SHA256 owed at staging, must match rubygraph's register
  values. Never re-fetch (nlmpubs retired the 2026 release).
- Content check at staging: first bytes `<?xml` (after gunzip for
  desc), never `<html`.

## Proof-of-life (closed GREEN, Dec 23 2026)

- Harness: t/assert.4th (T{ -> }T). Selftest 5 PASS fail=0; canfail
  3 deliberate failures accepted via EXPECT_FAIL=1; register
  instrument verified absent-check [false, 0, "absent"].
- Corrections 1-4 recorded in the scoping doc log before this freeze,
  including the SIGBUS decode (pForth LOOP equality termination).
- No verdict without a run; no run without a prereg. This freeze is
  the prereg for S1 authoring.

\ assert.4th - forthgraph rehearsal harness (draft v1, NOT RUN)
\ Hayes-style T{ ... -> expected ... }T harness, minimal on purpose:
\ ~30 lines, printed pass/fail per test, running totals.
\ Exit code: pForth BYE carries none reliably, so the shell runner
\ greps the printed totals (t/run_tests.sh) - the runner is the gate.
\ pForth include syntax (INCLUDE vs FLOAD vs include") is itself a
\ proof-of-life item; correct in the corrections log if the first
\ rehearsal run demands it.

VARIABLE TT-DEPTH     \ stack depth at T{
VARIABLE TT-N         \ number of expected cells
VARIABLE TT-OK        \ per-test match flag
VARIABLE #PASS
VARIABLE #FAIL
CREATE TT-X 64 CELLS ALLOT   \ expected values, TT-X[0] = first pushed

: T{  ( -- ) DEPTH TT-DEPTH ! 0 TT-N ! ;

: ->  ( x1..xn -- )            \ snapshot actual results in order
    DEPTH TT-DEPTH @ - DUP TT-N !
    DUP 64 > ABORT" assert.4th: >64 expected cells"
    0 ?DO TT-X TT-N @ 1- I - CELLS + ! LOOP ;

: }T  ( x1..xn -- )            \ compare actual against stored expected
    DEPTH TT-DEPTH @ - DUP TT-N @ <>
    IF   DROP
         DEPTH TT-DEPTH @ - 0 MAX 0 ?DO DROP LOOP  \ clear stray expected
         1 #FAIL +! ." FAIL count" CR EXIT
    THEN DROP
    -1 TT-OK !
    TT-N @ 0 ?DO
        TT-X TT-N @ 1- I - CELLS + @   \ expected for current TOS
        <> IF 0 TT-OK ! THEN
    LOOP
    TT-OK @ IF 1 #PASS +! ." PASS" CR
             ELSE 1 #FAIL +! ." FAIL value" CR
    THEN ;

: RUN-TESTS ( -- )             \ print totals; the runner parses this line
    ." TOTALS pass=" #PASS @ . ." fail=" #FAIL @ . CR ;

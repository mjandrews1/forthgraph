\ probe_ku1_a.4th - KU1 Arm A criteria (probe-grade, printed evidence)
\ Run from the forthgraph repo root with the KU1-built pforth:
\   ~/Projects/pforth/platforms/unix/pforth_standalone -q probe/ku1/probe_ku1_a.4th
\ Criteria (scoping doc 10.3): (a) four statements from Forth words,
\ (b) errors surface loud, (c) SQLITE_OPEN_READONLY refuses a write.
\ Every violation ABORTs with errmsg - printed, not assumed.
\
\ CORRECTIONS 6-9 baked in: no BYE in -q files (6); every abort prints
\ SQL.ERRMSG (7); pForth ," prepends a LENGTH BYTE (8 - proven by
\ errmsg "near NDROP", byte 78 = len of the DDL, and the stray
\ ^Lprobe_ku1.db file); ," ALSO ALIGNs the dictionary after the
\ string (9 - proven by "unknown table option: Z": the align-pad
\ byte reached sqlite because a following 0 C, lands AFTER the pad,
\ not adjacent to the chars) - so ZADDR both skips the count byte
\ AND writes the NUL at the true end-of-chars position at runtime.

1 CONSTANT SQL.RO
2 CONSTANT SQL.RW
4 CONSTANT SQL.CREATE

\ --- counted strings (," adds the length byte; 0 C, adds the NUL)
CREATE Z-DB     ," probe_ku1.db" 0 C,
CREATE Z-DDL    ," DROP TABLE IF EXISTS probe; CREATE TABLE probe(id INTEGER PRIMARY KEY, s TEXT)" 0 C,
CREATE Z-INS1   ," INSERT INTO probe VALUES (1, 'hello')" 0 C,
CREATE Z-INS2   ," INSERT INTO probe VALUES (2, 'forth')" 0 C,
CREATE Z-SEL1   ," SELECT s FROM probe WHERE id = 1" 0 C,
CREATE Z-BAD    ," SELECT nope FROM nowhere" 0 C,
CREATE Z-COUNT  ," SELECT COUNT(*) FROM probe" 0 C,

CREATE PBUF 256 ALLOT

: ZADDR ( counted -- zaddr )   \ skip the ," length byte AND NUL-terminate
    DUP 1+ OVER C@ + 0 SWAP C! 1+ ;

: ZTYPE ( zaddr -- )   \ print NUL-terminated string, then CR
    BEGIN DUP C@ DUP WHILE EMIT 1+ REPEAT 2DROP CR ;

: SQL-CHECK2 ( db rc -- db )  \ fail loud WITH errmsg (the decode arm)
    DUP IF CR ." SQL ERROR rc=" DUP .
             CR ." errmsg: " OVER SQL.ERRMSG ZTYPE
             ABORT" KU1 arm A: SQL failed (fail-loud)" THEN DROP ;

: SQL-CHECK ( rc -- )  \ for statements that consume the handle (CLOSE)
    DUP IF CR ." SQL ERROR rc=" DUP .
         ABORT" KU1 arm A: SQL failed (fail-loud)" THEN DROP ;

: OPEN! ( zaddr flags -- db )
    SQL.OPEN ?DUP 0= IF ABORT" KU1 arm A: open failed" THEN ;

: SETUP ( -- db )
    Z-DB ZADDR SQL.RW SQL.CREATE OR OPEN!
    DUP Z-DDL ZADDR SQL.EXEC SQL-CHECK2 ;

\ (a) four statements from Forth words (DDL, INS, INS, SELECT)
: CRIT-A ( -- )
    ." PROBE A-a: four statements" cr
    SETUP
    DUP Z-INS1 ZADDR  SQL.EXEC SQL-CHECK2
    DUP Z-INS2 ZADDR  SQL.EXEC SQL-CHECK2
    DUP Z-SEL1 ZADDR PBUF SQL.QRY1 DUP 100 = IF DROP PBUF ZTYPE
                                       ELSE ." rc=" . ABORT" expected SQLITE_ROW" THEN
    DUP Z-COUNT ZADDR PBUF SQL.QRY1 DUP 100 = IF DROP ." rows=" PBUF ZTYPE
                                       ELSE ." rc=" . ABORT" expected SQLITE_ROW" THEN
    SQL.CLOSE SQL-CHECK
    ." PROBE A-a: GREEN (expect hello / rows=2 above)" cr ;

\ (b) errors surface loud: bad SQL must ABORT, never silently pass
: CRIT-B ( -- )
    ." PROBE A-b: bad SQL, expect a loud ABORT with errmsg next" cr
    SETUP
    DUP Z-BAD ZADDR SQL.EXEC SQL-CHECK2
    \ if we reach here the check FAILED to fail - abort harder
    SQL.CLOSE DROP
    ABORT" KU1 arm A(b): bad SQL did NOT abort" ;

\ (c) readonly open refuses a write
: CRIT-C ( -- )
    ." PROBE A-c: readonly refuses write" cr
    Z-DB ZADDR SQL.RO OPEN!
    DUP Z-INS2 ZADDR SQL.EXEC
    DUP 0= IF DROP SQL.CLOSE DROP
               ABORT" KU1 arm A(c): readonly open ACCEPTED a write" THEN
    ." PROBE A-c: refused, rc=" . CR  \ expect rc=8 SQLITE_READONLY
    SQL.CLOSE SQL-CHECK
    ." PROBE A-c: GREEN" cr ;

\ order: green criteria first, the aborting one LAST
CRIT-A
CRIT-C
CRIT-B
." UNREACHABLE" cr

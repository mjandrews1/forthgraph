\ assert_selftest.4th - proof-of-life, the RIGHT-assertion half (draft, NOT RUN)
\ The harness must PASS these before any product code is authored.

include t/assert.4th

T{ 1 2 + -> 3 }T
T{ 2 2 * -> 4 }T
T{ 1 2 -> 1 2 }T          \ multiple expected cells
T{ -> }T                  \ empty case: zero actuals, zero expected
T{ 5 1+ 2* -> 12 }T       \ composition

RUN-TESTS

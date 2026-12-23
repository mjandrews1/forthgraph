\ assert_canfail.4th - proof-of-life, the WRONG-assertion half (draft, NOT RUN)
\ A harness that cannot fail is the encoding-seam lesson again: this file
\ MUST produce a failing verdict and a nonzero runner exit. The runner
\ invokes it with EXPECT_FAIL=1 and aborts if it passes.

include t/assert.4th

T{ 1 1 + -> 3 }T          \ deliberately wrong value
T{ 1 2 3 -> 1 2 }T        \ deliberately wrong count (regression: SIGBUS crash class)
T{ 1 2 3 -> }T            \ zero expected, nonzero actuals (regression: the m=0 clear case)

RUN-TESTS

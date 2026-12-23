#!/bin/sh
# run_tests.sh - forthgraph rehearsal gate runner (draft v1, NOT RUN).
# Usage:            sh t/run_tests.sh            # green gate
#        EXPECT_FAIL=1 sh t/run_tests.sh t/assert_canfail.4th
# pForth is expected on PATH; -q runs the script and quits (confirm
# on the first live run - record the actual CLI shape in the corrections
# log if pForth differs).
set -u

PFORTH=${PFORTH:-pforth}
totals_re () { printf '%s' "$1" | grep -q "TOTALS pass=[0-9]* fail=$2"; }

# Verdicts come from the printed TOTALS line (printed, not assumed);
# pForth's process exit status is recorded as a note because it does not
# reliably map to test outcomes (first canfail run exited nonzero on an
# otherwise-decodable run). A missing or wrong TOTALS line is the failure.
run_one () {
    out=$("$PFORTH" -q "$1" 2>&1)
    rc=$?
    printf '%s\n' "$out" | sed 's/^/  | /'
    [ "$rc" -ne 0 ] && echo "RUNNER: note: pforth exited $rc on $1" >&2
    totals_re "$out" "$2" || { echo "RUNNER: expected fail=$2 in $1" >&2; return 1; }
    return 0
}

case $# in
  0)
    run_one t/assert_selftest.4th 0 || exit 1
    ;;
  1)
    if [ "${EXPECT_FAIL:-0}" = 1 ]; then
        if run_one "$1" 0; then
            echo "RUNNER: $1 PASSED but a failing verdict was required" >&2; exit 1
        fi
        echo "RUNNER: gate green (failure required and found)"
        exit 0
    fi
    run_one "$1" 0 || exit 1
    ;;
  *) echo "usage: run_tests.sh [file.4th] (EXPECT_FAIL=1 to require failure)" >&2; exit 2 ;;
esac
echo "RUNNER: gate green"

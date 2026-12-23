#!/bin/sh
# build_ku1.sh - KU1 Arm A: rebuild pForth with the sqlite3 C glue.
# Mechanism (measured from the pForth sources, Dec 23 2026):
#   - EXTRA_CCOPTS=-DPF_USER_CUSTOM=1 makes the stock csrc/pfcustom.c
#     compile EMPTY; the kernel then needs OUR object to provide
#     CustomFunctionTable + CompileCustomFunctions.
#   - LDADD adds ku1_sqlite.o and -lsqlite3 to both link phases.
#   - make all rebuilds the dictionary with the custom words compiled in
#     (the -i system.fth step), then the standalone binary.
# PRECONDITION: sqlite3.h resolvable by cc (macOS CLT SDK ships it).
set -e
PFORTH=~/Projects/pforth
FG=~/Projects/forthgraph
cd "$PFORTH/platforms/unix"

echo "== KU1 build step 1: compile the glue object"
cc -x c -O2 -std=c99 -fsigned-char -D_DEFAULT_SOURCE -D_GNU_SOURCE \
   -DPF_SUPPORT_FP -I. -I"$PFORTH/csrc" \
   -c -o ku1_sqlite.o "$FG/probe/ku1/ku1_sqlite.c"

echo "== KU1 build step 2: clean rebuild with overrides"
make clean
make all LDADD="ku1_sqlite.o -lsqlite3" EXTRA_CCOPTS="-DPF_USER_CUSTOM=1"

echo "== KU1 build step 3: smoke - all five custom words must be defined"
./pforth_standalone -q "$FG/probe/ku1/smoke.4th"

echo "== KU1 BUILD GREEN"

#!/bin/sh
# arm_b.sh - KU1 Arm B: the sqlite3 CLI bridge (probe-grade).
#
# STRUCTURAL FINDING (measured from the pForth sources, Dec 23 2026):
# pForth has NO shell-out word - no SYSTEM, no popen, nothing in
# pf_clib.c or the fth library that spawns a process. Arm B therefore
# needs a custom C word (system() or popen()) too: the "Arm B avoids C
# extensions" advantage does not exist. What can still be measured
# honestly is the CLI round-trip cost itself (process spawn + query),
# which is Arm B's floor.
#
# Uses the same probe_ku1.db as Arm A (run probe_ku1_a.4th first,
# or the CREATE below makes it).
set -e
command -v sqlite3 >/dev/null || { echo "ARM B: sqlite3 CLI not found"; exit 1; }
DB=probe_ku1.db

sqlite3 "$DB" "CREATE TABLE IF NOT EXISTS probe(id INTEGER PRIMARY KEY, s TEXT); INSERT OR REPLACE INTO probe VALUES (1,'hello');"

echo "== ARM B: one-row read via CLI (expect 'hello'):"
sqlite3 -batch -noheader "$DB" "SELECT s FROM probe WHERE id = 1"

N=100
echo "== ARM B: $N CLI one-row reads (coarse elapsed seconds; order-of-magnitude only)"
S=$(date +%s)
i=0
while [ "$i" -lt "$N" ]; do
    sqlite3 -batch -noheader "$DB" "SELECT s FROM probe WHERE id = 1" >/dev/null
    i=$((i + 1))
done
E=$(date +%s)
echo "ARM B: $N reads in $((E - S))s (~$(( (E - S) * 10 ))ms per read, coarse)"
echo "ARM B: note - this is the FLOOR of Arm B (spawn + query); the missing"
echo "ARM B: pForth->CLI glue would add pipe I/O on top, if ever built."

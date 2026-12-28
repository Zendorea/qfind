#!/usr/bin/env bash
# Regression checks for bugs found by the multi-agent test run (needs a Qmmp library DB).
Q="$(dirname "$0")/../qfind"
S='{"exts":[],"genre":"","all":false,"cover":true,"dedupe":true}'
echo "deduped tracks : $(QFIND_STATE=$S "$Q" __emit track artist | wc -l)"
echo "all copies     : $(QFIND_STATE=${S/true\}/false\}} "$Q" __emit track artist | wc -l)"
echo "-- newest albums first (must be real dates, not years):"
QFIND_STATE=$S "$Q" __emit album new | head -3 | cut -f1
echo "-- preset forms (all three should agree):"
"$Q" -p electronic-flac --list-genres | head -1
"$Q" --preset=electronic-flac --list-genres | head -1
"$Q" -pelectronic-flac --list-genres | head -1
echo "-- options between query words:"
"$Q" -r 1 --print jazz -f flac | head -1
echo "-- bad -r values:"
"$Q" -r -3 --print; echo "rc=$?"
"$Q" -r 0 --print; echo "rc=$?"
echo "-- album with duplicate releases (paths returned, no repeats expected):"
"$Q" -a -r 1 --print | sort | uniq -d | wc -l

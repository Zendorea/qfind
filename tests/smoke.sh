#!/usr/bin/env bash
# Non-interactive smoke test: needs a Qmmp library database (or QFIND_DB).
set -eu
Q="$(dirname "$0")/../qfind"
export QFIND_STATE='{"exts":[],"genre":"","all":false,"cover":true}'
echo "== track rows";  "$Q" __emit track artist | head -3 | cut -f1
echo "== album rows";  "$Q" __emit album artist | head -3 | cut -f1
echo "== artist rows"; "$Q" __emit artist year  | head -3 | cut -f1
echo "== genres";      "$Q" --list-genres | head -5
echo "== random 3 (print only)"; "$Q" -r 3 --print
line=$("$Q" __emit track artist | sed -n 400p)
IFS=$'\t' read -r _ kind artist album path <<<"$line"
echo "== preview"; FZF_PREVIEW_COLUMNS=50 FZF_PREVIEW_LINES=25 "$Q" __preview "$kind" "$artist" "$album" "$path" | head -6

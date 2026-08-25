#!/usr/bin/env bash
# verify.sh — the whole automated standard, in one script.
#
# CI runs this exact file, and so do you. "Green on my machine" and "green in
# CI" cannot diverge when there is only one implementation of what green means.
set -uo pipefail
fail=0; acc=0; rej=0; ran=0
[ -d examples ] || { echo "no examples/ — a checker with no fixtures has not been tested"; exit 1; }
echo "== fixtures =="
for f in examples/*.json; do
  b=$(basename "$f"); [ "$b" = "expected.json" ] && continue
  want=$(python3 -c "import json;print(json.load(open('examples/expected.json')).get('$b','?'))")
  python3 check.py "$f" >/dev/null 2>&1; got=$?
  ran=$((ran+1)); [ "$got" = 0 ] && acc=$((acc+1)) || rej=$((rej+1))
  if [ "$want" = "?" ]; then printf "  NOEXP %-34s got %s\n" "$b" "$got"; fail=1
  elif [ "$want" = "$got" ]; then printf "  ok    %-34s %s\n" "$b" "$got"
  else printf "  FAIL  %-34s expected %s got %s\n" "$b" "$want" "$got"; fail=1; fi
done
[ "$ran" = 0 ] && { echo "no fixtures found"; exit 1; }
# The part that is actually load-bearing. A checker that rejects everything
# passes every rejection fixture ever written and is worthless; one that accepts
# everything is worse, because it also awards prizes.
[ "$acc" = 0 ] && { echo "FAIL: no fixture accepted — the accept path is unreachable, so this"
                    echo "      run cannot tell a working checker from one that rejects everything"; fail=1; }
[ "$rej" = 0 ] && { echo "FAIL: no fixture rejected — this run cannot tell a working checker"
                    echo "      from one that accepts anything at all"; fail=1; }
[ "$fail" = 0 ] && echo "PASS — $acc accepted, $rej rejected" || echo "FAIL"
exit $fail

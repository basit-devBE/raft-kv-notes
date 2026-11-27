#!/usr/bin/env bash
# usage: per-commit.sh <repo> <label> <base> : go test on each commit, retry a failure once
W=$1; L=$2; BASE=$3; SP=${TMPDIR:-/tmp}/raft-kv-checks; mkdir -p $SP
for c in $(git -C $W rev-list --reverse $BASE..HEAD); do
  D=$(mktemp -d -p $SP pc-$L-XXXX); git -C $W archive $c | tar -x -C $D
  r=FAIL; for try in 1 2; do (cd $D && go build ./... >/dev/null 2>&1 && go test -count=1 ./... > $D.out 2>&1) && { r=ok; [ $try = 2 ] && r="ok on retry"; break; }; done
  [ "$r" = FAIL ] && r="FAIL: $(grep -E '^(--- FAIL|FAIL)' $D.out | head -3 | tr '\n' ' ')"
  echo "$L $(git -C $W log -1 --format='%h %s' $c): $r"
done

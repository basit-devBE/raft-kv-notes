#!/usr/bin/env bash
# usage: verify.sh <repo> <label> <step> : full suite on a committed scratch copy
W=$1; L=$2; ST=$3; SP=${TMPDIR:-/tmp}/raft-kv-checks; mkdir -p $SP
D=$(mktemp -d -p $SP v$ST-$L-XXXX); git -C $W archive HEAD | tar -x -C $D; cd $D; git init -q; git add -A; git -c user.name=v -c user.email=v@v commit -qm base
OUT=$SP/verify-$ST-$L.log; echo "dir $D" > $OUT
{ echo "== lint"; make lint >/dev/null 2>&1; echo "lint exit $?"
  echo "== test"; make test 2>&1 | grep -E "^(FAIL|--- FAIL)|panic:" | head; echo "test exit ${PIPESTATUS[0]}"
  echo "== race"; make race 2>&1 | grep -E "^(FAIL|--- FAIL)|DATA RACE|panic:" | head; echo "race exit ${PIPESTATUS[0]}"
  echo "== sim std"; make sim N=1000 PROFILE=standard 2>&1 | grep -E "summary|FAIL seed" | head -5
  echo "== sim harsh"; make sim N=1000 PROFILE=harsh 2>&1 | grep -E "summary|FAIL seed" | head -5
  echo "== mutate"; make mutate 2>&1 | grep -E "^(CAUGHT|SURVIVED|BROKEN)" | head -30
  echo "== done"; } >> $OUT 2>&1

#!/usr/bin/env bash
# usage: plant-bug.sh <repo> <label> <name> <edit.py> : plant a bug, run 200 standard seeds
W=$1; L=$2; N=$3; E=$4; SP=${TMPDIR:-/tmp}/raft-kv-checks; mkdir -p $SP
D=$(mktemp -d -p $SP hs-$L-$N-XXXX); git -C $W archive HEAD | tar -x -C $D; cd $D
python3 $E || { echo "$L $N: EDIT FAILED"; exit; }
echo "$L $N: $(make sim N=200 PROFILE=standard 2>&1 | grep -E 'summary|build failed|cannot|undefined' | head -2 | tr '\n' ' ')"

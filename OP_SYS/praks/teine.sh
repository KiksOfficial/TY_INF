#!/bin/sh

algne=$1
loplik=$2
failid=$(ls)

for f in $failid; do
  if [ "${f##*.}" = $algne ]; then

    mv  "$f" ${f/%$algne/$loplik}
  fi
done

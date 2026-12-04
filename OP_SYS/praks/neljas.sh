#!/bin/bash

astendus() {
  baas="$1"
  aste="$2"

  if ((aste == 0)); then
    echo 1
  else
    aste=$((aste - 1))
    res=$(astendus $baas $aste)
    echo $((baas * res))
  fi
}
astendus $1 $2

astenda() {
  tulemus=1
  for ((i = 0; i < $2; i++)); do
    tulemus=$((tulemus * $1))
  done
  echo $tulemus
}

astenda 2 3

#!/bin/bash
IFS=$'\n'
nimi=$1

for line in $(ps -A | grep $nimi); do
  pid=$(echo " "$line | tr -s ' ' | cut -d ' ' -f2)
  protsessi_nimi=$(echo " "$line | tr -s ' ' | cut -d ' ' -f5)
  echo "$pid: $protsessi_nimi"
done

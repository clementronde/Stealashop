#!/usr/bin/env bash
# Jeton factice (13/12) : même contrat que r1-outils/jeton.sh des notes (N dossiers <k>/pid sous R1_JETONS_DIR), sans
# réservation ni reprise des jetons perdus.
set -u
D="${R1_JETONS_DIR:?R1_JETONS_DIR}"; N="${R1_JETONS:-4}"
[ "${1:-}" = --n ] && { echo "$N"; exit 0; }
mkdir -p "$D"
while :; do for ((k = 1; k <= N; k++)); do mkdir "$D/$k" 2>/dev/null && break 2; done; sleep 1; done
echo "$$" > "$D/$k/pid"
trap 'rm -rf "$D/$k"' EXIT
"$@"

#!/usr/bin/env bash
# Preuve du rouge de debut2212 : chaque défaut, injecté dans une copie, doit faire rougir sa partie.   bash mutants.sh [dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"; R="${1:-/c/StealAShop}"; c=0; f=0
while read -r m p; do
	out=$(MUTATION=$m PARTIES="$p" bash "$H/run.sh" "$R" 2>&1); code=$?; c=$((c + 1))
	n=$(printf '%s\n' "$out" | grep -c "ÉCHEC")
	if [ $code -ne 0 ] && [ "$n" -gt 0 ]; then echo "rouge : $m ($n)"; printf '%s\n' "$out" | grep -m1 "ÉCHEC" | cut -c1-200; else f=$((f + 1)); echo "ÉCHEC : $m reste vert ou s'arrête"; printf '%s\n' "$out" | tail -5; fi
done <<'L'
prix valeurs
conversion valeurs
rampe fuite
avance fuite
pente fuite
seuil valeurs
seuil3 fuite3
double tuto
attente tuto
bloque tuto
heure sol
index valeurs
promesse tuto
volable tuto
L
echo "banc debut2212 (mutants) : $c vérification(s), $f échec(s)"
exit $((f > 0))

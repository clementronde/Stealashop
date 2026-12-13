#!/usr/bin/env bash
# Banc tutodefend (audit 13/12 n° 7, Features.TutorialDefendAllowed / …Dev) : BatService.candidateFor / busyReason.
# Harnais du banc a503 (vrai BatService et shared/, services voisins bouchonnés dans tests.tutodefend.luau).
#   on   le jeu DEV : le propriétaire frappe son voleur (Defend) et son intrus (Intruder) en tuto ; Thief, Box, Free,
#        tiers, vitre et capture restent refusés
#   off  interrupteur coupé : toute cible en tuto refusée, comme avant
#   bash run.sh [racine du dépôt] [scénarios…]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
shift || true
SRC="$ROOT/src"
SCENARIOS="${*:-on off}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
total_checks=0
total_fails=0
for name in $SCENARIOS; do
  OUT="$TMP/run.$name.luau"
  {
    cat "$H/stubs.luau"
    echo "SCENARIO = \"$name\""
    (cd "$SRC" && { find shared -name '*.luau'; echo server/Services/BatService.luau; } | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
    cat "$H/tests.tutodefend.luau"
  } > "$OUT"
  out=$(timeout 300 "$HOME/.rokit/bin/luau.exe" "$(cygpath -w "$OUT")" 2>&1)
  [ -n "${VERBOSE:-}" ] && printf '%s\n' "$out"
  printf '%s\n' "$out" | grep -E "ÉCHEC|FAIL|✗|^  *KO" | head -20
  line=$(printf '%s\n' "$out" | grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
  if [ -z "$line" ]; then printf '%s\n' "$out" | tail -25; echo "scénario $name : arrêté avant la fin"; total_fails=$((total_fails+1)); continue; fi
  echo "scénario $name : $line"
  total_checks=$((total_checks + $(echo "$line" | sed -E 's/^([0-9]+) .*/\1/')))
  total_fails=$((total_fails + $(echo "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')))
done
echo "$total_checks vérification(s), $total_fails échec(s)"
[ "$total_fails" -eq 0 ]

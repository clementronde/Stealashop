#!/usr/bin/env bash
# Banc treadmillgoal (12/12, Clément via Cantin, L-770 3a, UI-013 : objectif de vitesse BB_TreadmillGoal sur le tapis ;
# Features.TreadmillGoalBoard / TreadmillGoalBoardDev). Vrais modules de src/shared et vrai Controllers/TreadmillGoalController
# dans un faux arbre script/require (UpgradeController remplacé par un faux Board) : zone suivante et ratio, texte tout ouvert,
# modèle absent sans erreur, interrupteur coupé = rien.
# Usage : bash run.sh <racine du dépôt>   VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc treadmillgoal"
if [ ! -f "$SRC/client/Controllers/TreadmillGoalController.luau" ]; then
	echo "$NAME : SAUTÉ, pas de TreadmillGoalController dans $ROOT : 0 vérification(s), 0 échec(s)"
	exit 0
fi
OUT="$(mktemp -d)/treadmillgoal.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	(cd "$SRC" && { find shared -name '*.luau'; echo client/Controllers/TreadmillGoalController.luau; echo client/Controllers/UpgradeController.luau; } | sort) | while read -r f; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$SRC/$f"; printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error|Error" || true; fi
line=$(printf '%s\n' "$out" | grep -E "^banc treadmillgoal : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -25; echo "banc treadmillgoal : arrêté avant la fin : 0 vérification(s), 1 échec(s)"; exit 1; fi
echo "$line"
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
exit $((f > 0))

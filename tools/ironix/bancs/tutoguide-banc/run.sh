#!/usr/bin/env bash
# Banc tutoguide (13/12, L-827 et L-826, demandes de Clément ; TutorialGuideController) : repère « SMASH! » sur la vitrine
# du tuto (Features.TutorialSmashHint / TutorialSmashHintDev) et repères de la pose au sol (Features.TutorialPlaceGuide /
# TutorialPlaceGuideDev). Vrais Config/Tutorial, Config/Features et TutorialGuideController chargés sur un faux arbre
# (shared/ entier, types de Roblox réduits) ; fonctions pures (Logic) et lecture des sources (branchements, interdits).
# Les attentes sont écrites à la main (étapes, indices, textes), jamais recalculées par la formule testée.
# Usage : bash run.sh <racine du dépôt>      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
CTRL="client/Controllers/TutorialGuideController.luau"
if [ ! -f "$ROOT/src/$CTRL" ]; then
	echo "banc tutoguide : SAUTÉ, pas de TutorialGuideController : 0 vérification(s), 0 échec(s)"
	exit 0
fi
OUT="$(mktemp -d)/tutoguide.luau"
trap 'rm -rf "$(dirname "$OUT")"' EXIT
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	for f in $(cd "$ROOT/src" && find shared -name '*.luau' | sort) "$CTRL" client/Controllers/TutorialController.luau server/Services/TutorialService.luau; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"
		tr -d '\r' < "$ROOT/src/$f"
		printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error|Error" || true; fi
line=$(printf '%s\n' "$out" | grep -E "^banc tutoguide : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -25; echo "banc tutoguide : arrêté avant la fin : 0 vérification(s), 1 échec(s)"; exit 1; fi
echo "$line"
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
exit $((f > 0))

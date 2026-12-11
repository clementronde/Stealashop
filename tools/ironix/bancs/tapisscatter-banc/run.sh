#!/usr/bin/env bash
# devprod (11/12, DEV = PROD, Cantin) : ce banc suppose les interrupteurs de main d'avant l'alignement ; il tourne sur une copie de src où le relevé tools/ironix/sortie-v1-candidate.changements.tsv est remis à main (sortie-lot1-banc/coupe.sh) ; arbre sans relevé : tel quel.
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc tapisscatter (Cantin 11/12 : « les pops du tapis de course un peu de partout sur l'écran, pas que au-dessus du
# joueur, comme avant ») : Features.TreadmillPopsScatter. Lit Shared/GainPops (logique pure), les blocs GainPops et Rhythm
# de Config/TreadmillFX, Config/Features, Config/LiveFeatures et la source de GainController (branchement, lu comme texte).
#   spread  à 6 et 40 apparitions/s : positions toutes différentes, zone large (≥ Radius en X et en Z), 4 côtés, hauteurs
#           variées, écart minimal tenu entre apparitions visibles ; l'ancienne place (Above, Left) : un seul point
#   config  placement d'a480 intact (RadiusMin 2, Radius 4, HeightMin −0,5, HeightMax 3, MinSpacing 1,8, Tries 10) ; cadence 6/s gardée
#   wiring  interrupteur coupé en PROD, allumé en DEV, à chaud ; RhythmPop : GainPops.Pick allumé, Above/Left coupé
#   bash run.sh [racine du dépôt]      VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
if ! grep -q "TreadmillPopsScatter" "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "banc tapisscatter : SAUTÉ, Features.TreadmillPopsScatter absent : 0 vérification(s), 0 échec(s)"
	exit 0
fi
D="$(mktemp -d)"
trap 'rm -rf "$D"' EXIT
OUT="$D/run.luau"
{
	echo "VERBOSE = $([ "${VERBOSE:-}" = "1" ] && echo true || echo false)"
	echo "MUTE = $([ "${MUTE:-}" = "1" ] && echo true || echo false)"
	echo "SOURCES = {}"
	for f in shared/GainPops.luau shared/Config/TreadmillFX.luau shared/Config/Features.luau shared/Config/LiveFeatures.luau client/Controllers/GainController.luau; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"
		tr -d '\r' < "$SRC/$f"
		printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
NOTES="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"
J="$NOTES/r1-outils/jeton.sh"
if [ -f "$J" ]; then
	out=$(bash "$J" timeout 120 "$HOME/.rokit/bin/luau.exe" "$(cygpath -w "$OUT")" 2>&1)
else
	out=$("$HOME/.rokit/bin/luau.exe" "$(cygpath -w "$OUT")" 2>&1)
fi
line=$(printf '%s\n' "$out" | grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then
	printf '%s\n' "$out" | tail -25
	echo "banc tapisscatter : arrêté avant la fin (erreur ci-dessus) : 0 vérification(s), 1 échec(s)"
	exit 1
fi
if [ "${VERBOSE:-}" = "1" ]; then
	printf '%s\n' "$out"
else
	printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|^  mesure" || true
fi
c=$(printf '%s' "$line" | grep -oE "[0-9]+ vérification" | grep -oE "[0-9]+")
f=$(printf '%s' "$line" | grep -oE "[0-9]+ échec" | grep -oE "[0-9]+")
echo "banc tapisscatter (pops du tapis éparpillés autour du joueur) : $c vérification(s), $f échec(s)"
exit $((f > 0))

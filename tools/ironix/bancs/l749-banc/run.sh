#!/usr/bin/env bash
# devprod (11/12, DEV = PROD, Cantin) : ce banc suppose les interrupteurs de main d'avant l'alignement ; il tourne sur une copie de src où le relevé tools/ironix/sortie-v1-candidate.changements.tsv est remis à main (sortie-lot1-banc/coupe.sh) ; arbre sans relevé : tel quel.
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc l749 (11/12, L-745 / L-749 : crochetage habillé par Clément, Features.LockpickSkin / LockpickSkinDev). Vrais
# Config/DeepFreeze, Lockpick, Features, LiveFeatures, Shared/Lockpick, Contract/Find et Controllers/UI/LockpickSkin sur un
# faux arbre Roblox : courbes de la fiche, « MAX! » retiré, PRESS E / TAP!, ombres, dégradés, cercle recoloré, secousse,
# pop BB_UnboxLuckGain ; textes de LockpickController, Reveal/Unbox et Contract/UI. Échoue avant L-749 (pas de LockpickSkin).
# Usage : bash run.sh <racine du dépôt>
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
OUT="$(mktemp -d)/l749.luau"
FILES="shared/Config/DeepFreeze.luau shared/Config/Lockpick.luau shared/Config/Features.luau shared/Config/LiveFeatures.luau shared/Lockpick.luau shared/ZoneLuckScale.luau shared/Contract/Find.luau shared/Contract/UI.luau client/Controllers/UI/LockpickSkin.luau client/Controllers/LockpickController.luau client/Controllers/Reveal/Unbox.luau"
for f in $FILES; do
	if [ ! -f "$ROOT/src/$f" ]; then
		echo "banc l749 : $f absent : 0 vérification(s), 1 échec(s)"
		exit 1
	fi
done
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	for f in $FILES; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"
		tr -d '\r' < "$ROOT/src/$f"
		printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error|Error" || true; fi
line=$(printf '%s\n' "$out" | grep -E "^banc l749 : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -25; echo "banc l749 : arrêté avant la fin : 0 vérification(s), 1 échec(s)"; exit 1; fi
echo "$line"
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
exit $((f > 0))

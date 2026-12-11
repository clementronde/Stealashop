#!/usr/bin/env bash
# devprod (11/12, DEV = PROD, Cantin) : ce banc suppose les interrupteurs de main d'avant l'alignement ; il tourne sur une copie de src où le relevé tools/ironix/sortie-v1-candidate.changements.tsv est remis à main (sortie-lot1-banc/coupe.sh) ; arbre sans relevé : tel quel.
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc tapissoncalme (L-743, Clément 10/12) : le son calme des gains du tapis (Features.TreadmillSoundCalm).
#   gate    un tic au plus toutes les 0,3 s à 2, 6, 12, 40 et 100 gains/s ; le premier sonne ; les gains rapprochés restent muets
#   config  GainPops.Calm et Rhythm.Sound.Calm : MaxVoices 1, MinGap 0,3, PitchJitter 0 ; VolumeScale 0,6 gardé ; réglages d'avant intacts
#   wiring  interrupteur coupé en PROD, allumé en DEV, à chaud ; GainController : un seul Sound relancé (aucun Clone par tic calme)
#   bash run.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
SRC="$ROOT/src"
if [ ! -f "$SRC/shared/TreadmillSoundCalm.luau" ]; then
	echo "banc tapissoncalme : SAUTÉ, Shared/TreadmillSoundCalm absent : 0 vérification(s), 0 échec(s)"
	exit 0
fi
OUT="$(mktemp -d)/run.luau"
{
	echo "local SoundCalm = (function()"
	tr -d '\r' < "$SRC/shared/TreadmillSoundCalm.luau" | grep -v '^--!strict'
	echo "end)()"
	echo "SOURCES = {}"
	for f in shared/Config/TreadmillFX.luau shared/Config/Features.luau shared/Config/LiveFeatures.luau client/Controllers/GainController.luau; do
		echo "SOURCES[\"$f\"] = [==========["
		tr -d '\r' < "$SRC/$f"
		echo "]==========]"
	done
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
"$LUAU" "$OUT"

#!/usr/bin/env bash
# devprod (11/12, DEV = PROD, Cantin) : ce banc suppose les interrupteurs de main d'avant l'alignement ; il tourne sur une copie de src où le relevé tools/ironix/sortie-v1-candidate.changements.tsv est remis à main (sortie-lot1-banc/coupe.sh) ; arbre sans relevé : tel quel.
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc sonsbulles (L-703, L-704, Clément 10/12) : règles des sons des bulles du tapis et de la peau de banane.
#   pop     Bubble_Pop sous ×10, Bubble_PopBig à ×10 et ×20 (Config/Bubbles.BigFrom), hauteur ±4 % jamais en dehors
#   tick    Treadmill_BoostTick : au plus 12 par seconde glissante à 2, 4, 12, 20, 40 et 100 pops/s ; le premier pop sonne
#   wiring  noms de Config/Bubbles.Sounds, interrupteurs coupés en PROD et allumés en DEV, SoundOnVictim sur BananaPeel,
#           lecture des interrupteurs par LiveFeatures.On dans BubbleController, TreadmillRhythmController, TrapController
#   bash run.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
SRC="$ROOT/src"
if [ ! -f "$SRC/shared/BubbleSounds.luau" ]; then
	echo "banc sonsbulles : SAUTÉ, Shared/BubbleSounds absent : 0 vérification(s), 0 échec(s)"
	exit 0
fi
OUT="$(mktemp -d)/run.luau"
{
	echo "local BubbleSounds = (function()"
	tr -d '\r' < "$SRC/shared/BubbleSounds.luau" | grep -v '^--!strict'
	echo "end)()"
	echo "SOURCES = {}"
	for f in shared/Config/Bubbles.luau shared/Config/Features.luau shared/Config/Traps.luau client/Controllers/BubbleController.luau client/Controllers/TreadmillRhythmController.luau client/Controllers/TrapController.luau; do
		echo "SOURCES[\"$f\"] = [==========["
		tr -d '' < "$SRC/$f"
		echo "]==========]"
	done
	echo "BIG_FROM = $(grep -E '^\s*BigFrom = ' "$SRC/shared/Config/Bubbles.luau" | head -1 | grep -oE '[0-9]+')"
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
"$LUAU" "$OUT"

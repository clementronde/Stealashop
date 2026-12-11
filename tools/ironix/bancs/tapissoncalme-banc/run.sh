#!/usr/bin/env bash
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

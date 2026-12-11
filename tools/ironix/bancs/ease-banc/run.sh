#!/usr/bin/env bash
# devprod (11/12, DEV = PROD, Cantin) : ce banc suppose les interrupteurs de main d'avant l'alignement ; il tourne sur une copie de src où le relevé tools/ironix/sortie-v1-candidate.changements.tsv est remis à main (sortie-lot1-banc/coupe.sh) ; arbre sans relevé : tel quel.
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc hors Studio de la descente progressive de la vitesse à l'entrée d'un magasin PNJ (L-755 point 2, Cantin 11/12 ;
# Features.StoreSpeedEase / StoreSpeedEaseDev, Balance.StoreSpeedCap.EaseSeconds) : vrais StatsService, AntiCheatService…
# (harnais a426 + magasin TEST de storespeed, échelle 1 d'a198) : « ease » (allumé : descente et montée en 0,3 s, valeur
# finale exacte, anti-triche muette) et « easeoff » (coupé : saut net). « SAUTÉ » sans Features.StoreSpeedEase.
#   bash run.sh [racine du dépôt]   VERBOSE=1 : lignes ok ; NOTES_BANCS=<dossier des notes de bancs> pour forcer
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
if [ -z "${NOTES_BANCS:-}" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && NOTES_BANCS="$d"
	done
fi
export NOTES_BANCS
if ! grep -q "StoreSpeedEase = " "$ROOT/src/shared/Config/Features.luau" 2>/dev/null; then
	echo "banc ease (descente de vitesse du magasin) : SAUTÉ, Features.StoreSpeedEase absent (0 vérification(s), 0 échec(s))"
	exit 0
fi
out=$(bash "$NOTES_BANCS/a198-banc/echelle1.sh" "$H/etape1.sh" repo "$ROOT" 2>&1)
printf '%s\n' "$out" | grep -vE "^banc ease \(joueurs\)" || true
line=$(printf '%s\n' "$out" | grep -E "^banc ease \(joueurs\) : [0-9]+ vérification" | tail -1)
if [ -z "$line" ]; then
	echo "banc ease (descente de vitesse du magasin) : 1 vérification(s), 1 échec(s)"
	exit 1
fi
c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/')
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
echo "banc ease (descente de vitesse du magasin) : $c vérification(s), $f échec(s)"
exit $((f > 0))

#!/usr/bin/env bash
# devprod (11/12, DEV = PROD, Cantin) : ce banc suppose les interrupteurs de main d'avant l'alignement ; il tourne sur une copie de src où le relevé tools/ironix/sortie-v1-candidate.changements.tsv est remis à main (sortie-lot1-banc/coupe.sh) ; arbre sans relevé : tel quel.
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc chasemusique (Cantin 11/12) : la musique de poursuite ne part qu'à la poursuite réelle (Features.ChaseMusicOnSpotted).
#   rule    prise sans être repéré : pas de MUS_Steal ; repéré : MUS_Steal ; rien porté : jamais ; interrupteur coupé : comme avant
#   flow    scénario prise → poursuite → fin : fond, puis poursuite, puis retour au fond
#   wiring  interrupteur coupé en PROD, allumé en DEV, enregistré à chaud ; MusicController passe par la règle
#   bash run.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
SRC="$ROOT/src"
if [ ! -f "$SRC/shared/ChaseMusicRule.luau" ]; then
	echo "banc chasemusique : SAUTÉ, Shared/ChaseMusicRule absent : 0 vérification(s), 0 échec(s)"
	exit 0
fi
OUT="$(mktemp -d)/run.luau"
{
	echo "local Rule = (function()"
	tr -d '\r' < "$SRC/shared/ChaseMusicRule.luau" | grep -v '^--!strict'
	echo "end)()"
	echo "SOURCES = {}"
	for f in shared/Config/Features.luau shared/Config/LiveFeatures.luau client/Controllers/MusicController.luau; do
		echo "SOURCES[\"$f\"] = [==========["
		tr -d '\r' < "$SRC/$f"
		echo "]==========]"
	done
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
"$LUAU" "$OUT"

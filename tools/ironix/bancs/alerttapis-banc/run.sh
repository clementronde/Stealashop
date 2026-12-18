#!/usr/bin/env bash
# Banc alerttapis (Cantin 18/12, Features.TheftAlertLeavesTreadmill) : une alerte de vol ACTIVE envoyée à la victime la sort du tapis.
#   logique  Shared/TheftAlertLeave (vrai module, dépendances simulées) : alerte active + en séance = Stop ; pas en séance, alerte de fin
#            ou interrupteur coupé = rien ; deux alertes de suite = un seul Stop ; mutants (condition retirée) rouges
#   câblage  PvPService : plus aucun envoi actif direct, tous par fireActiveAlert ; interrupteur X et XDev vrais dans Features ;
#            TrainingService.Stop libère (vitesse et rotation rendues)
#   bash run.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
OUT="$(mktemp -d)/run.luau"
{
	echo "local Real = (function()"
	tr -d '\r' < "$SRC/shared/TheftAlertLeave.luau" | grep -v '^--!strict'
	echo "end)()"
	echo "local MutantNoTraining = (function()"
	tr -d '\r' < "$SRC/shared/TheftAlertLeave.luau" | grep -v '^--!strict' | sed 's/ or not deps.IsTraining(victim)//'
	echo "end)()"
	echo "local MutantNoActive = (function()"
	tr -d '\r' < "$SRC/shared/TheftAlertLeave.luau" | grep -v '^--!strict' | sed 's/if not active or /if /'
	echo "end)()"
	echo "local MutantNoSwitch = (function()"
	tr -d '\r' < "$SRC/shared/TheftAlertLeave.luau" | grep -v '^--!strict' | sed 's/ or not deps.On()//'
	echo "end)()"
	echo "SOURCES = {}"
	for f in server/Services/PvPService.luau server/Services/TrainingService.luau shared/Config/Features.luau; do
		echo "SOURCES[\"$f\"] = [==========["
		tr -d '\r' < "$SRC/$f"
		echo "]==========]"
	done
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
"$LUAU" "$OUT"

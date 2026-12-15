#!/usr/bin/env bash
# Banc adminv6b (L-856, Clément ; L-892 point 8 « OK V0 ») : panneau Admin, onglets POLLS et TITLES (titres de la semaine, GIVE
# TITLE pour toujours). Attentes en littéraux.
#   P. Vrai AdminPollService : refus d'un non-admin et interrupteur coupé, bornes, filtre, un vote par joueur, fin, fermeture.
#   T. Vrai AdminTitlesService sur deux faux serveurs : AWARD réservé à la liste, une fois par semaine même sur deux serveurs,
#      DataStore à l'UserId, budget, panne, lecture à l'arrivée, semaine suivante, coupé = rien de lu ni d'écrit.
#   G. Vrai PlayerTitleService : GIVE TITLE sauvegardé (TitlesGranted) allumé, de session coupé ; titre de la semaine refusé.
#   A. Vrai AdminPanelService : onglets Poll et Titles (non-admin, coupé, attribut).
#   C. Config/Titles : titres de la semaine dans la liste seulement allumé.
# Passe coupée : coupe.sh (bancs adminv6 et l797 sur une copie de src, interrupteurs L-856 à false).
# Usage : bash run.sh [racine du dépôt]      VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
if command -v cygpath >/dev/null 2>&1; then ROOT="$(cygpath -u "$ROOT")"; fi
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc adminv6b"
F="$SRC/shared/Config/Features.luau"
if ! grep -q "AdminPollsTab = " "$F" 2>/dev/null; then
	echo "$NAME : SAUTÉ, pas d'interrupteur AdminPollsTab : 0 vérification(s), 0 échec(s)"
	exit 0
fi
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
w() { if command -v cygpath >/dev/null 2>&1; then cygpath -w "$1"; else echo "$1"; fi; }
total=0
fails=0
partie() { # $1 = nom de la partie, $2 = fichier luau
	local out line t f
	out=$("$LUAU" "$(w "$2")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^$NAME $1 : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "$NAME $1 : arrêté avant la fin (erreur ci-dessus)"
		fails=$((fails + 1))
		return
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; fi
	echo "  $line"
	t=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	total=$((total + t)); fails=$((fails + f))
}
monter() { # $1 = sortie, $2 = liste de sources, $3... = fichiers du banc
	local out="$1" files="$2" f
	shift 2
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		echo "SOURCES = {}"
		for f in $files; do
			if [ -f "$SRC/$f" ]; then
				printf 'SOURCES["src/%s"] = [==========[\n' "$f"
				tr -d '\r' < "$SRC/$f"
				printf '\n]==========]\n'
			fi
		done
		for f in "$@"; do tr -d '\r' < "$H/$f"; done
	} > "$out"
}
SERVER="shared/Config/Admin.luau shared/Config/Feedback.luau shared/Config/DeepFreeze.luau shared/Config/AdminAbuse.luau shared/Config/LiveFeatures.luau shared/Config/Titles.luau shared/Config/WeeklyLeaderboard.luau shared/Format.luau server/Services/AdminPanelService.luau server/Services/AdminSwitchesService.luau server/Services/AdminPollService.luau server/Services/AdminTitlesService.luau server/Services/PlayerTitleService.luau"

for part in P:tests.polls.luau T:tests.titres.luau G:tests.give.luau A:tests.panneau.luau C:tests.config.luau; do
	id="${part%%:*}"; file="${part#*:}"
	monter "$T/$id.luau" "$SERVER" fauxserveur.luau "$file"
	partie "$id" "$T/$id.luau"
done

echo "$NAME : $total vérification(s), $fails échec(s)"
[ "$fails" -eq 0 ]

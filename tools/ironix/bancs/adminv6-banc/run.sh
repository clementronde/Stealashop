#!/usr/bin/env bash
# Banc adminv6 (L-892 points 2 et 7, Clément 13/12 ; L-880 point 2, L-857) : panneau Admin v6.
#   P. Vrai module client Admin/PanelV5 sur un faux arbre d'UI : boutons THIS SERVER / ALL SERVERS d'ABUSE et THEMES posés dans
#      la ligne vide ScopeRow de la maquette (Features.AdminScopeRows / …Dev) ; coupé = la ligne grise d'avant.
#   L, J, O. Onglet LOG (AdminLogTab) : AdminPanelService (refus, bornes, journal AdminLog_v1 en PROD), vrai AdminService (lignes
#      gardées), module client Admin/PanelV6 (repli gris, filtres). M : onglet MAIL (AdminMailTab, Feedback_v1, 7 jours, Studio).
#   R, S. Préréglages d'ABUSE (AdminAbusePresets) : client (lignes remplies, LAUNCH d'avant) et vrai AdminAbuseService (refus).
#   W. Onglet SWITCHES (AdminSwitchesTab) : vrais AdminPanelService et AdminSwitchesService sur plusieurs faux serveurs.
# Passe coupée : coupe.sh (adminv5 et l880 sur une copie de src, interrupteurs v6 à false).
# Chaque partie s'ajoute quand son interrupteur existe (sinon : non lancée, rien n'est compté).
# Usage : bash run.sh [racine du dépôt]      VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
if command -v cygpath >/dev/null 2>&1; then ROOT="$(cygpath -u "$ROOT")"; fi
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc adminv6"
F="$SRC/shared/Config/Features.luau"
if ! grep -q "AdminScopeRows = " "$F" 2>/dev/null; then
	echo "$NAME : SAUTÉ, pas d'interrupteur AdminScopeRows : 0 vérification(s), 0 échec(s)"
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
	t=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	total=$((total + t)); fails=$((fails + f))
}
# Fichier luau : sources (chemins relatifs à src), puis les fichiers du banc donnés.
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
CLIENT="shared/Config/Admin.luau shared/Config/AdminAbuse.luau shared/Config/LiveEvents.luau shared/Config/DeepFreeze.luau shared/Contract/Find.luau client/Controllers/Admin/PanelV5.luau"

# P : portée dans la ligne vide ScopeRow ---------------------------------------------------------------------------------------
monter "$T/p.luau" "$CLIENT" fauxclient.luau tests.portee.luau
partie P "$T/p.luau"

SERVER="shared/Config/Admin.luau shared/Config/Feedback.luau shared/Config/DeepFreeze.luau shared/Config/AdminAbuse.luau shared/Config/LiveFeatures.luau server/Services/AdminPanelService.luau server/Services/AdminSwitchesService.luau"

# L : onglet LOG (AdminPanelService ; AdminService bouché) -------------------------------------------------------------------------
if grep -q "AdminLogTab = " "$F"; then
	monter "$T/l.luau" "$SERVER" fauxserveur.luau tests.log.luau
	partie L "$T/l.luau"
	# J : vrai AdminService (harnais du banc a98) : lignes gardées en mémoire, coupé = rien.
	HARNESS="$H/../notes/a98-banc/harness.luau"
	FILES="shared/ItemWeight.luau server/Services/AdminService.luau shared/AdminLists.luau shared/Format.luau shared/Types/Profile.luau shared/Net/Definitions.luau shared/Net/Validate.luau"
	for m in Admin Balance Cosmetics DeepFreeze Features Items LiveEvents Boosts Weight Tools Disguise Monetization Mutations Potions Rarities SkillTree Unbox Upgrades Zones; do
		FILES="$FILES shared/Config/$m.luau"
	done
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		echo "SOURCES = {}"
		printf '%s\n' $FILES | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		tr -d '\r' < "$HARNESS"
		tr -d '\r' < "$H/tests.journal.luau"
	} > "$T/j.luau"
	partie J "$T/j.luau"
	# O : module client Admin/PanelV6 (onglets v6) sur un faux arbre d'UI.
	monter "$T/o.luau" "$CLIENT client/Controllers/Admin/PanelV6.luau" fauxclient.luau tests.onglets.luau
	partie O "$T/o.luau"
fi

# M : onglet MAIL (AdminPanelService ; AdminService bouché ; faux DataStore Feedback_v1) ------------------------------------------
if grep -q "AdminMailTab = " "$F"; then
	monter "$T/m.luau" "$SERVER" fauxserveur.luau tests.mail.luau
	partie M "$T/m.luau"
fi

# R : préréglages de l'admin abuse (Admin/PanelV6, Admin/PanelV5, Config/AdminAbuse) ----------------------------------------------
if grep -q "AdminAbusePresets = " "$F"; then
	monter "$T/r.luau" "$CLIENT client/Controllers/Admin/PanelV6.luau" fauxclient.luau tests.prereglages.luau
	partie R "$T/r.luau"
	monter "$T/s.luau" "$SERVER server/Services/AdminAbuseService.luau" fauxserveur.luau tests.prereglages-serveur.luau
	partie S "$T/s.luau"
fi

# W : onglet SWITCHES (AdminPanelService, AdminSwitchesService ; plusieurs serveurs) ------------------------------------------------
if grep -q "AdminSwitchesTab = " "$F"; then
	monter "$T/w.luau" "$SERVER" fauxserveur.luau tests.switches.luau
	partie W "$T/w.luau"
fi

echo "$NAME : $total vérification(s), $fails échec(s)"
[ "$fails" -eq 0 ]

#!/usr/bin/env bash
# Banc admin1412 (14/12 ; L-901 points 1 à 3 et L-871, Clément) : panneau Admin, onglet unique et événements sur tous les serveurs.
#   S. Vrai AdminService (harnais du banc a98) et vrai AdminAbuseService, faux MessagingService : commande StartEventAll
#      (Features.AdminEventsAllServers) coupée puis allumée : refus des non-admins, de l'admin par le seul rang, des événements de
#      Studio, débit, message publié, réception revalidée sur un autre serveur.
#   C. Allumé (AdminEventsTab, AdminPresetsOff, AdminEventsAllServers, AdminBoostDecors en …Dev, jeu DEV) : Config/AdminAbuse (5 décors,
#      BoostThemes, icône de Speed), vrais modules client Admin/PanelV7 (onglet unique sur un faux écran), Admin/PanelV6 (préréglages
#      cachés), Admin/PanelV5 (portée d'EVENTS, StartEventAll).
#   K. Coupé (les mêmes à false) : config, modules client et commandes exactement comme avant.
#   Passe coupée des bancs d'avant : coupe.sh (adminv5, adminv6, adminabuse sur une copie de src, ces interrupteurs à false).
# Usage : bash run.sh [racine du dépôt]      VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
if command -v cygpath >/dev/null 2>&1; then ROOT="$(cygpath -u "$ROOT")"; fi
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc admin1412"
F="$SRC/shared/Config/Features.luau"
if ! grep -q "AdminEventsAllServers = " "$F" 2>/dev/null; then
	echo "$NAME : SAUTÉ, pas d'interrupteur AdminEventsAllServers : 0 vérification(s), 0 échec(s)"
	exit 0
fi
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
w() { if command -v cygpath >/dev/null 2>&1; then cygpath -w "$1"; else echo "$1"; fi; }
total=0
fails=0
compter() { # $1 = nom de la partie, $2 = sortie
	local out="$2" line t f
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

# S : serveur (harnais a98) ---------------------------------------------------------------------------------------------------
HARNESS="$H/../notes/a98-banc/harness.luau"
FILES="shared/ItemWeight.luau server/Services/AdminService.luau server/Services/AdminAbuseService.luau shared/AdminLists.luau shared/Format.luau shared/Types/Profile.luau shared/Net/Definitions.luau shared/Net/Validate.luau"
for m in Admin AdminAbuse Balance Cosmetics DeepFreeze Features Items LiveEvents Boosts Weight Tools Disguise Monetization Mutations Potions Rarities SkillTree Unbox Upgrades Zones; do
	FILES="$FILES shared/Config/$m.luau"
done
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	printf '%s\n' $FILES | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
	tr -d '\r' < "$HARNESS"
	tr -d '\r' < "$H/tests.serveur.luau"
} > "$T/s.luau"
compter S "$("$LUAU" "$(w "$T/s.luau")" 2>&1)"

# C et K : client (faux écran) ------------------------------------------------------------------------------------------------
CLIENT="shared/Config/Admin.luau shared/Config/AdminAbuse.luau shared/Config/LiveEvents.luau shared/Config/DeepFreeze.luau shared/Contract/Find.luau client/Controllers/Admin/PanelV5.luau client/Controllers/Admin/PanelV6.luau client/Controllers/Admin/PanelV7.luau"
for passe in C K; do
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		if [ "$passe" = "C" ]; then echo "ALLUME = true"; else echo "ALLUME = false"; fi
		echo "SOURCES = {}"
		for f in $CLIENT; do
			if [ -f "$SRC/$f" ]; then
				printf 'SOURCES["src/%s"] = [==========[\n' "$f"
				tr -d '\r' < "$SRC/$f"
				printf '\n]==========]\n'
			fi
		done
		tr -d '\r' < "$H/tests.client.luau"
	} > "$T/c.luau"
	compter "$passe" "$("$LUAU" "$(w "$T/c.luau")" 2>&1)"
done

# Passe coupée des bancs d'avant ------------------------------------------------------------------------------------------------
out=$(bash "$H/coupe.sh" "$ROOT" 2>&1)
compter coupé "$out"

echo "$NAME : $total vérification(s), $fails échec(s)"
[ "$fails" -eq 0 ]

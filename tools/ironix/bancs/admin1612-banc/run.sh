#!/usr/bin/env bash
# Banc admin1612 (lot D du 16/12 : retours de Clément sur l'admin, L-929 point 1, L-935 points 3, 13 et 19 ; Features.AdminFixes1612
# / AdminFixes1612Dev). Chaque partie vérifie l'allumé ET le coupé.
#   A. Vrai AdminService, configs réelles, faux Roblox et bouchons du banc a98 (notes/a98-banc/harness.luau, lu sur place) :
#      GIVE MONEY sans borne hors PROD (2 Qa, 500 Oc), PROD gardée ; GiveWeapon ; StopTruck / StopVan / StopFortune ; camion et
#      fourgon de l'admin l'un pendant l'autre ; coupé = comme avant (25 commandes, borne, refus d'avant).
#   B. Vrais modules client Admin/PanelV5, Admin/PanelV6b, PollController, EventThemeController sur le faux arbre d'UI du banc
#      adminv5 (tests.client.luau, lu sur place jusqu'à « -- 0. Interrupteur ») : lignes vidées après LAUNCH, STOP sur les cartes
#      d'événement, sondage terminé visible, UI_Poll_F2R, thèmes voulus ensemble et mélange de la lumière.
#   E. Vrais TruckEventService, ArmoredVanService, FortuneTowerService (faux WindowService et StoreHeistService) : chaque Stop
#      vide l'état, retire la cible, efface la bannière ; colis du camion cassé et butin d'une vitrine ouverte gardés ; un Stop
#      mutant (vrai sans rien retirer) rend E rouge.
#   D. Vraie fonction parseBig d'AdminController (extraite du fichier) : « 2Qa », « 2e15 », « 1.5M ».
#   C. Lecture (grep) du branchement : AdminController, services d'événements, Features.
# Usage : bash run.sh [racine du dépôt]      VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
if command -v cygpath >/dev/null 2>&1; then ROOT="$(cygpath -u "$ROOT")"; fi
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc admin1612"
HARNESS="$H/../notes/a98-banc/harness.luau"
CLIENT_HARNESS="$H/../adminv5-banc/tests.client.luau"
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
emit() { # $1 = chemin sous src, clé SOURCES["src/…"] ($2 = préfixe de clé : "src/" ou "")
	printf 'SOURCES["%s%s"] = [==========[\n' "$2" "$1"
	tr -d '\r' < "$SRC/$1"
	printf '\n]==========]\n'
}
verbose() { if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi; }

# A ------------------------------------------------------------------------------------------------------------------------------
A="$T/a.luau"
{
	verbose
	echo "SOURCES = {}"
	for f in shared/ItemWeight.luau server/Services/AdminService.luau shared/AdminLists.luau shared/Format.luau shared/Types/Profile.luau shared/Net/Definitions.luau shared/Net/Validate.luau; do
		emit "$f" ""
	done
	for m in Admin Balance Cosmetics DeepFreeze Features Items LiveEvents Boosts Weight Tools Disguise Monetization Mutations Potions Rarities SkillTree Unbox Upgrades Zones; do
		emit "shared/Config/$m.luau" ""
	done
	tr -d '\r' < "$HARNESS"
	tr -d '\r' < "$H/tests.serveur.luau"
} > "$A"
partie A "$A"

# B ------------------------------------------------------------------------------------------------------------------------------
B="$T/b.luau"
{
	verbose
	echo "SOURCES = {}"
	for f in shared/Config/Admin.luau shared/Config/AdminAbuse.luau shared/Config/LiveEvents.luau shared/Config/DeepFreeze.luau shared/Contract/Find.luau client/Controllers/Admin/PanelV5.luau client/Controllers/Admin/PanelV6b.luau client/Controllers/PollController.luau client/Controllers/EventThemeController.luau; do
		emit "$f" "src/"
	done
	tr -d '\r' < "$CLIENT_HARNESS" | awk '/^-- 0\. Interrupteur/ { exit } { print }'
	tr -d '\r' < "$H/tests.client.luau"
} > "$B"
partie B "$B"

# D : parseBig, extraite d'AdminController -----------------------------------------------------------------------------------------
D="$T/d.luau"
{
	verbose
	tr -d '\r' < "$SRC/client/Controllers/AdminController.luau" | awk '/^local BIG_SUFFIXES/ { on = 1 } on { print } on && /^end$/ && seen { exit } /^local function parseBig/ { seen = 1 }'
	tr -d '\r' < "$H/tests.parse.luau"
} > "$D"
partie D "$D"

# E : vrais services d'événements, Stop (relecture du lot D) ; puis la même partie avec un Stop mutant (vrai sans rien retirer),
# qui doit rougir (une vérification de plus : le banc sait voir un Stop qui ne retire rien).
eservices() { # $1 = true ou false (MUTANT)
	verbose
	echo "MUTANT = $1"
	for pair in TRUCK_SOURCE:server/Services/TruckEventService.luau VAN_SOURCE:server/Services/ArmoredVanService.luau FORTUNE_SOURCE:server/Services/FortuneTowerService.luau AVCFG_SOURCE:shared/Config/ArmoredVan.luau FREEZE_SOURCE:shared/Config/DeepFreeze.luau; do
		printf '%s = [==========[\n' "${pair%%:*}"
		tr -d '\r' < "$SRC/${pair#*:}"
		printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/tests.services.luau"
}
E="$T/e.luau"
eservices false > "$E"
partie E "$E"
EM="$T/em.luau"
eservices true > "$EM"
mutant=$("$LUAU" "$(w "$EM")" 2>&1 | grep -E "^$NAME E : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
mfails=$(printf '%s' "$mutant" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
total=$((total + 1))
if [ -n "$mutant" ] && [ "${mfails:-0}" -gt 0 ]; then
	[ "${VERBOSE:-}" = "1" ] && echo "ok    mutant (Stop vrai sans rien retirer) : rouge ($mfails échec(s))"
else
	echo "ÉCHEC mutant (Stop vrai sans rien retirer) : le banc ne rougit pas ($mutant)"
	fails=$((fails + 1))
fi

# C : branchement (lu) ; chaque contrôle compte pour une vérification ---------------------------------------------------------------
k=0
n=0
chk() { k=$((k+1)); if grep -q -- "$3" "$SRC/$2"; then [ "${VERBOSE:-}" = "1" ] && echo "ok    lu : $1"; else echo "ÉCHEC lu : $1"; n=$((n+1)); fi; }
chk "Features : AdminFixes1612 = true (PROD, alignement du 17/12 tard ; avant : false)" shared/Config/Features.luau '^	AdminFixes1612 = true,'
chk "Features : AdminFixes1612Dev = true (DEV)" shared/Config/Features.luau '^	AdminFixes1612Dev = true,'
chk "AdminController : ParseNumber lit « 2Qa » allumé" client/Controllers/AdminController.luau 'return parseBig(clean)'
chk "AdminController : sorte WEAPON ajoutée allumée" client/Controllers/AdminController.luau 'table.insert(KINDS, WEAPON_KIND)'
chk "AdminController : bouton WeaponKindButton" client/Controllers/AdminController.luau 'button = "WeaponKindButton", list = "Weapons", command = "GiveWeapon"'
chk "AdminController : armes de Config/Tools dans GIVE" client/Controllers/AdminController.luau 'for _, entry in entriesFor(kind.list) do'
chk "AdminController : icône ICON_<ItemId> des cartes" client/Controllers/AdminController.luau 'return if icons then icons.get(id) else nil'
chk "AdminController : icône ICON_BOX_ des raretés" client/Controllers/AdminController.luau 'icons.get("BOX_" .. id)'
chk "AdminController : icône ICON_TOOL_ des armes" client/Controllers/AdminController.luau 'icons.get("TOOL_" .. id)'
chk "AdminController : ItemIcon rempli" client/Controllers/AdminController.luau '(icon :: any).Image = image'
chk "AdminController : rangs STOP des événements en cours" client/Controllers/AdminController.luau 'table.insert(ids, `Event:{base}`)'
chk "AdminController : STOP d'un événement par StartEvent" client/Controllers/AdminController.luau 'send("StartEvent", nil, if event == Admin.StopLiveEvent then event else Admin.StopEvents\[event\])'
chk "AdminController : STOP d'un thème arrête ses boosts" client/Controllers/AdminController.luau 'send("AdminAbuse", nil, AdminAbuse.StopOneId, entry.Boost)'
chk "TruckEventService : Stop()" server/Services/TruckEventService.luau '^function TruckEventService.Stop(): boolean'
chk "TruckEventService : Stop sans poursuite (chrono effacé)" server/Services/TruckEventService.luau '^	chrono = nil$'
chk "ArmoredVanService : Stop()" server/Services/ArmoredVanService.luau '^function ArmoredVanService.Stop(): boolean'
chk "FortuneTowerService : Stop() (vitrine ouverte refusée)" server/Services/FortuneTowerService.luau '^function FortuneTowerService.Stop(): (boolean, string?)'
chk "AdminService : StopX permis en PROD seulement si l'événement l'est" server/Services/AdminService.luau 'or (stopped ~= nil and onlineEvent(stopped))'
total=$((total + k)); fails=$((fails + n))
echo "$NAME : $total vérification(s), $fails échec(s)"
[ "$fails" -eq 0 ]

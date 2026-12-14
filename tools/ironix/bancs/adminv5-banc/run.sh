#!/usr/bin/env bash
# Banc adminv5 (L-856 et L-843 point 5, Clément ; accord de Cantin 14/12 ; Features.AdminPanelV5 / AdminPanelV5Dev) : panneau admin v5.
#   A. Vrai AdminService, configs réelles, faux Roblox et bouchons du banc a98 (notes/a98-banc/harness.luau, lu sur place) :
#      commandes neuves (AdminAbuseHere, ResetStat, annonce « here ») refusées à un non-admin, arguments hors bornes refusés,
#      RESET d'un poste qui ne touche que lui, PROD (AdminProdSafety : argent, vitesse et ResetStat refusés), coupé = comme avant.
#   B. Vrais AdminAbuseService, AdminAnnounceService, Config/AdminAbuse, Config/AdminAnnounce, Config/Admin, EventService (via
#      loadstring) sur plusieurs faux serveurs qui partagent un faux MessagingService et un faux MemoryStore : deux boosts lancés
#      en THIS SERVER ne partent pas sur les autres serveurs ; annonce THIS SERVER non publiée ; auteur envoyé aux clients.
#   D. Vrai module client Admin/PanelV5 sur un faux arbre d'UI : lignes de l'abuse, portée, − / +, clic d'un événement, RESET.
#   C. Lecture (grep) du branchement : client (AdminController, Admin/PanelV5, AdminAnnouncementController), Contract/UI, Net.
# Usage : bash run.sh [racine du dépôt]      VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
if command -v cygpath >/dev/null 2>&1; then ROOT="$(cygpath -u "$ROOT")"; fi
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc adminv5"
if ! grep -q "AdminPanelV5 = " "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$NAME : SAUTÉ, pas d'interrupteur AdminPanelV5 : 0 vérification(s), 0 échec(s)"
	exit 0
fi
HARNESS="$H/../notes/a98-banc/harness.luau"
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

# A ------------------------------------------------------------------------------------------------------------------------------
FILES="shared/ItemWeight.luau server/Services/AdminService.luau shared/AdminLists.luau shared/Format.luau shared/Types/Profile.luau shared/Net/Definitions.luau shared/Net/Validate.luau"
for m in Admin Balance Cosmetics DeepFreeze Features Items LiveEvents Boosts Weight Tools Disguise Monetization Mutations Potions Rarities SkillTree Unbox Upgrades Zones; do
	FILES="$FILES shared/Config/$m.luau"
done
A="$T/a.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	printf '%s\n' $FILES | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
	tr -d '\r' < "$HARNESS"
	tr -d '\r' < "$H/tests.admin.luau"
} > "$A"
partie A "$A"

# B ------------------------------------------------------------------------------------------------------------------------------
B="$T/b.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	for f in shared/Config/AdminAbuse.luau shared/Config/AdminAnnounce.luau shared/Config/Admin.luau shared/Config/LiveEvents.luau shared/Config/DeepFreeze.luau shared/Config/Titles.luau server/Services/AdminAbuseService.luau server/Services/AdminAnnounceService.luau server/Services/EventService.luau server/Services/PlayerTitleService.luau; do
		printf 'SOURCES["src/%s"] = [==========[\n' "$f"
		tr -d '\r' < "$SRC/$f"
		printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/tests.serveurs.luau"
} > "$B"
partie B "$B"

# D : module client Admin/PanelV5 sur un faux arbre d'UI ----------------------------------------------------------------------------
D="$T/d.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	for f in shared/Config/Admin.luau shared/Config/AdminAbuse.luau shared/Config/LiveEvents.luau shared/Config/DeepFreeze.luau shared/Contract/Find.luau client/Controllers/Admin/PanelV5.luau; do
		printf 'SOURCES["src/%s"] = [==========[\n' "$f"
		tr -d '\r' < "$SRC/$f"
		printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/tests.client.luau"
} > "$D"
partie D "$D"

# C : branchement (lu) ; chaque contrôle compte pour une vérification ---------------------------------------------------------------
k=0
n=0
chk() { k=$((k+1)); if grep -q -- "$3" "$SRC/$2"; then [ "${VERBOSE:-}" = "1" ] && echo "ok    lu : $1"; else echo "ÉCHEC lu : $1"; n=$((n+1)); fi; }
chk "Features : AdminPanelV5 = true (PROD, décision de Cantin du 14/12)" shared/Config/Features.luau '^	AdminPanelV5 = true,'
chk "Features : AdminPanelV5Dev = true (DEV)" shared/Config/Features.luau '^	AdminPanelV5Dev = true,'
chk "AdminController : module Admin/PanelV5 chargé" client/Controllers/AdminController.luau 'folder:FindFirstChild("PanelV5")'
chk "AdminController : LAUNCH du panneau v5 (une commande par ligne)" client/Controllers/AdminController.luau 'PanelV5.Launch(v5, boosts'
chk "AdminController : anneau TabSelected suit l'onglet choisi (bug des deux onglets entourés)" client/Controllers/AdminController.luau 'button:FindFirstChild("TabSelected", true)'
chk "AdminController : BaseSection dans la page de StatsSection" client/Controllers/AdminController.luau 'own = "StatsSection"'
chk "AdminController : GIVE en un appui" client/Controllers/AdminController.luau 'giveChosen() -- L-856'
chk "AdminController : annonce THIS SERVER (remote AdminAnnounce, here = true)" client/Controllers/AdminController.luau 'AdminAnnounce:Fire(text, math.floor(seconds), true)'
chk "AdminController : ancien envoi gardé (coupé)" client/Controllers/AdminController.luau 'net.Client.AdminAnnounce:Fire(text, math.floor(seconds))'
chk "PanelV5 : LAUNCH par AdminAbuseHere pour THIS SERVER" client/Controllers/Admin/PanelV5.luau 'if here then "AdminAbuseHere" else "AdminAbuse"'
chk "PanelV5 : RESET seulement si RESET est tapé" client/Controllers/Admin/PanelV5.luau 'if typed ~= Admin.ResetConfirm then'
chk "PanelV5 : commande ResetStat" client/Controllers/Admin/PanelV5.luau 'ctx.send("ResetStat", nil, id, Admin.ResetConfirm)'
chk "PanelV5 : − / + par SetTreadmill, SetShopLevel, SetRayons" client/Controllers/Admin/PanelV5.luau 'ctx.send(`Set{row}`, wanted)'
chk "PanelV5 : STOP de l'événement live en cours" client/Controllers/Admin/PanelV5.luau 'ctx.send("StartEvent", nil, Admin.StopLiveEvent)'
chk "PanelV5 : THIS SERVER par défaut" client/Controllers/Admin/PanelV5.luau 'scopes\[key\] = true -- V0'
chk "AdminAnnouncementController : ligne de chat (UI_AnnounceChat)" client/Controllers/AdminAnnouncementController.luau 'local function showChat(text: string, by: number?, byName: string?)'
chk "AdminAnnouncementController : auteur reçu" client/Controllers/AdminAnnouncementController.luau 'AdminAnnouncement:Connect(function(text: string, seconds: number, by: number?, byName: string?)'
chk "Config/AdminAnnounce : 7 s par ligne" shared/Config/AdminAnnounce.luau 'ChatSeconds = 7,'
chk "Config/AdminAnnounce : 150 signes" shared/Config/AdminAnnounce.luau 'MaxLength = 150,'
chk "Contract/UI : écran UI_AnnounceChat facultatif" shared/Contract/UI.luau 'Name = "UI_AnnounceChat",'
chk "Contract/UI : Root.Line.AuthorLabel" shared/Contract/UI.luau 'Path = "Root.Line.AuthorLabel"'
chk "Contract/UI : RowFactorBox des lignes de l'admin abuse" shared/Contract/UI.luau 'AdminAbuseSection.BoostList.Template.RowFactorBox'
chk "Contract/UI : ResetConfirm.ConfirmBox" shared/Contract/UI.luau 'Path = "ResetConfirm.ConfirmBox"'
chk "Net : AdminAnnounce porte here (facultatif)" shared/Net/Definitions.luau '{ Name = "here", Kind = "boolean", Optional = true },'
chk "Net : AdminAnnouncement porte l'auteur" shared/Net/Definitions.luau '{ Name = "byName", Kind = "string", Max = 64, Optional = true },'
total=$((total + k)); fails=$((fails + n))
echo "$NAME : $total vérification(s), $fails échec(s)"
[ "$fails" -eq 0 ]

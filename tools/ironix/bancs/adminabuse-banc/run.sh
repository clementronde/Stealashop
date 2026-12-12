#!/usr/bin/env bash
# Banc adminabuse (11/12, Clément et Cantin : admin abuse sur tous les serveurs ; Features.AdminAbuse / AdminAbuseDev ;
# 12/12 : plusieurs boosts à la fois, facteur et durée tapés, arrêt d'un seul, format 1 encore compris).
# Vrais Config/AdminAbuse, Config/LiveEvents, DeepFreeze, AdminAbuseService et EventService (via loadstring) ; faux Roblox
# minimal (tests.luau) : plusieurs serveurs qui partagent un faux MessagingService (bus) et un faux MemoryStore, une horloge
# commune. Puis lecture (grep) du branchement : AdminService, Config/Admin, Features, Contract/UI, StoreHeistService,
# AdminController, EventBannerController.
# Usage : bash run.sh <racine du dépôt>      VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
NAME="banc adminabuse"
LUAU="$HOME/.rokit/bin/luau.exe"
if [ ! -f "$SRC/server/Services/AdminAbuseService.luau" ]; then
	echo "$NAME : SAUTÉ, pas d'AdminAbuseService : 0 vérification(s), 0 échec(s)"
	exit 0
fi
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
OUT="$T/adminabuse.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	for f in shared/Config/AdminAbuse.luau shared/Config/LiveEvents.luau shared/Config/DeepFreeze.luau server/Services/AdminAbuseService.luau server/Services/EventService.luau; do
		printf 'SOURCES["src/%s"] = [==========[\n' "$f"
		tr -d '\r' < "$SRC/$f"
		printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
W="$OUT"
if command -v cygpath >/dev/null 2>&1; then W="$(cygpath -w "$OUT")"; fi
out=$("$LUAU" "$W" 2>&1)
line=$(printf '%s\n' "$out" | grep -E "^$NAME : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then
	printf '%s\n' "$out" | tail -25
	echo "$NAME : arrêté avant la fin (erreur ci-dessus) : 0 vérification(s), 1 échec(s)"
	exit 1
fi
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; fi

# Branchement (lu) : chaque contrôle compte pour une vérification.
n=0
k=0
chk() { k=$((k+1)); if grep -q -- "$3" "$SRC/$2"; then [ "${VERBOSE:-}" = "1" ] && echo "ok    lu : $1"; else echo "ÉCHEC lu : $1"; n=$((n+1)); fi; }
chk "AdminService : commande AdminAbuse branchée" server/Services/AdminService.luau 'handlers.AdminAbuse = function'
chk "AdminService : AdminAbuseService.Command appelé" server/Services/AdminService.luau 'service.Command(call.admin'
chk "AdminService : AdminAbuse permise en PROD (le service décide)" server/Services/AdminService.luau 'if commandId == "AdminAbuse" then'
chk "AdminService : AdminAbuse toujours au journal" server/Services/AdminService.luau 'local logged = prodRules or commandId == "AdminAbuse"'
chk "Config/Admin : commande AdminAbuse" shared/Config/Admin.luau 'Id = "AdminAbuse", Section = "AdminAbuse", Target = false'
chk "Features : AdminAbuse = true (DEV = PROD, Cantin 11/12)" shared/Config/Features.luau '^	AdminAbuse = true,'
chk "Features : AdminAbuseDev = true (DEV)" shared/Config/Features.luau '^	AdminAbuseDev = true,'
chk "Contract/UI : AdminAbuseSection.LaunchAllButton" shared/Contract/UI.luau 'Path = "AdminAbuseSection.LaunchAllButton"'
chk "Contract/UI : AdminAbuseSection.StopAllButton" shared/Contract/UI.luau 'Path = "AdminAbuseSection.StopAllButton"'
chk "Contract/UI : écran UI_AdminAbuseBanner" shared/Contract/UI.luau 'Name = "UI_AdminAbuseBanner"'
chk "StoreHeistService : chance du boost Luck lue à l ouverture" server/Services/StoreHeistService.luau 'else Workspace:GetAttribute("AdminAbuseShelfLuck"),'
chk "AdminController : lancement sur tous les serveurs (durée tapée envoyée telle quelle)" client/Controllers/AdminController.luau 'send("AdminAbuse", factor, abuseBoost, minutesText)'
chk "AdminController : facteur tapé lu par AdminAbuse.ParseFactor" client/Controllers/AdminController.luau 'factor = AdminAbuse.ParseFactor(typed)'
chk "AdminController : STOP d'un seul boost (RunningList)" client/Controllers/AdminController.luau 'send("AdminAbuse", nil, AdminAbuse.StopOneId, id)'
chk "AdminController : liste des boosts en cours (AdminAbuse.ReadActive)" client/Controllers/AdminController.luau 'pcall(AdminAbuse.ReadActive, Workspace'
chk "AdminController : STOP ALL" client/Controllers/AdminController.luau 'send("AdminAbuse", nil, AdminAbuse.StopId)'
chk "AdminController : onglet seulement si le serveur le permet" client/Controllers/AdminController.luau 'GetAttribute(AdminAbuse.OnAttribute) == true'
chk "AdminController : section branchée avant les onglets" client/Controllers/AdminController.luau '^	bindAbuse(current, gui)'
chk "EventBannerController : bannière ADMIN ABUSE" client/Controllers/EventBannerController.luau 'Title = tostring(abuse.BannerTitle),'
chk "EventBannerController : un rang par boost quand il y en a plusieurs" client/Controllers/EventBannerController.luau 'showRows(gui, list)'
chk "EventBannerController : boosts lus par AdminAbuse.ReadActive" client/Controllers/EventBannerController.luau 'pcall(abuse.ReadActive, Workspace'
chk "Contract/UI : UI_AdminAbuseBanner.List.Template facultatif" shared/Contract/UI.luau 'Path = "List.Template", Class = "GuiObject", Template = true, Optional = true'
chk "Contract/UI : AdminAbuseSection.RunningList.Template.StopButton" shared/Contract/UI.luau 'Path = "AdminAbuseSection.RunningList.Template.StopButton"'
chk "Net : AdminCommand.value accepte un facteur décimal (Min = 0)" shared/Net/Definitions.luau '{ Name = "value", Kind = "number", Min = 0, Max = 1e15, Optional = true }'
total=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/')
fails=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
total=$((total + k)); fails=$((fails + n))
echo "$NAME : $total vérification(s), $fails échec(s)"
[ "$fails" -eq 0 ]

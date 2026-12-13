#!/usr/bin/env bash
# Banc adminannounce (11/12, Cantin : annonces des admins à tous les serveurs ; Features.AdminAnnounce / AdminAnnounceDev).
# Vrais Config/AdminAnnounce, Config/AdminAbuse, DeepFreeze, AdminAbuseService (transport, admins) et AdminAnnounceService
# (via loadstring) ; faux Roblox minimal (tests.luau) : plusieurs serveurs qui partagent un faux MessagingService (bus), un
# faux TextService (filtre) et une horloge commune ; AdminAnnouncementController (client) pour TopOrder. Le plus haut
# DisplayOrder écrit dans src (MAX_LITERAL_ORDER, lu ici par grep) doit rester sous celui du bandeau. Puis lecture (grep)
# du branchement : AdminService, Config/Admin, Features, Net/Definitions, Contract/UI, AdminController.
# Usage : bash run.sh <racine du dépôt>      VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
NAME="banc adminannounce"
LUAU="$HOME/.rokit/bin/luau.exe"
if [ ! -f "$SRC/server/Services/AdminAnnounceService.luau" ]; then
	echo "$NAME : SAUTÉ, pas d'AdminAnnounceService : 0 vérification(s), 0 échec(s)"
	exit 0
fi
# Plus haut DisplayOrder écrit en dur dans le code (affectations, constantes, et « DisplayOrder 1000 » de UI_Loading).
MAX_ORDER=$(grep -rhoE "(DisplayOrder|DISPLAY_ORDER|DRAG_ORDER) *=? *-?[0-9]+" "$SRC" --include=*.luau --exclude=AdminAnnounce.luau | grep -oE -- "-?[0-9]+$" | sort -n | tail -1)
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
OUT="$T/adminannounce.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "MAX_LITERAL_ORDER = ${MAX_ORDER:-nil}"
	echo "SOURCES = {}"
	for f in shared/Config/AdminAnnounce.luau shared/Config/AdminAbuse.luau shared/Config/DeepFreeze.luau server/Services/AdminAbuseService.luau server/Services/AdminAnnounceService.luau server/Services/CrossServerAnnounce.luau client/Controllers/AdminAnnouncementController.luau; do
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
chk "AdminService : commande Announce branchée" server/Services/AdminService.luau 'handlers.Announce = function'
chk "AdminService : AdminAnnounceService.Command appelé" server/Services/AdminService.luau 'return service.Command(call.admin, call.text, call.value)'
chk "AdminService : Announce permise en PROD (le service décide)" server/Services/AdminService.luau 'if commandId == "Announce" then'
chk "AdminService : Announce toujours au journal (AdminLog_v1)" server/Services/AdminService.luau 'local logged = prodRules or commandId == "AdminAbuse" or commandId == "Announce"'
chk "AdminService : remote AdminAnnounce passe par Run (admin vérifié)" server/Services/AdminService.luau 'AdminService.Run(player, "Announce", nil, seconds, text)'
chk "Config/Admin : commande Announce" shared/Config/Admin.luau 'Id = "Announce", Section = "Announce", Target = false'
chk "Features : AdminAnnounce = true (DEV = PROD)" shared/Config/Features.luau '^	AdminAnnounce = true,'
chk "Features : AdminAnnounceDev = true" shared/Config/Features.luau '^	AdminAnnounceDev = true,'
chk "LaunchProfile : AdminAnnounce dans On" shared/Config/LaunchProfile.luau '"AdminAnnounce", -- DEV'
chk "Net : remote AdminAnnounce (client vers serveur)" shared/Net/Definitions.luau 'Name = "AdminAnnounce",'
chk "Net : remote AdminAnnouncement (serveur vers clients)" shared/Net/Definitions.luau 'Name = "AdminAnnouncement",'
chk "Net : AdminAnnouncement porte jusqu'à 120 s (12/12)" shared/Net/Definitions.luau '{ Name = "seconds", Kind = "number", Min = 0, Max = 130 }'
chk "Contract/UI : écran UI_Announcement" shared/Contract/UI.luau 'Name = "UI_Announcement"'
chk "Contract/UI : AnnounceSection.SendAllButton" shared/Contract/UI.luau 'Path = "AnnounceSection.SendAllButton"'
chk "AdminController : envoi par le remote AdminAnnounce" client/Controllers/AdminController.luau 'net.Client.AdminAnnounce:Fire(text, math.floor(seconds))'
chk "AdminController : onglet seulement si le serveur le permet" client/Controllers/AdminController.luau 'GetAttribute(AdminAnnounce.OnAttribute) == true'
chk "AdminController : section branchée avant les onglets" client/Controllers/AdminController.luau '^	bindAnnounce(current, gui)'
chk "AdminAnnouncementController : écoute AdminAnnouncement" client/Controllers/AdminAnnouncementController.luau 'net.Client.AdminAnnouncement:Connect'
chk "AdminAnnouncementController : sous la barre Roblox (CoreUISafeInsets)" client/Controllers/AdminAnnouncementController.luau 'Enum.ScreenInsets.CoreUISafeInsets'
chk "AdminAnnouncementController : DisplayOrder monté au moment d afficher" client/Controllers/AdminAnnouncementController.luau 'DisplayOrder = AdminAnnouncementController.TopOrder'
chk "AdminAnnouncementController : ZIndexBehavior Sibling" client/Controllers/AdminAnnouncementController.luau 'Enum.ZIndexBehavior.Sibling'
chk "AdminAnnouncementController : texte borné (UITextSizeConstraint)" client/Controllers/AdminAnnouncementController.luau 'UITextSizeConstraint'
chk "AdminAnnounceService : filtre de Roblox PublicChat" server/Services/AdminAnnounceService.luau 'FilterStringAsync(text, userId, Enum.TextFilterContext.PublicChat)'
total=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/')
fails=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
total=$((total + k)); fails=$((fails + n))
echo "$NAME : $total vérification(s), $fails échec(s)"
[ "$fails" -eq 0 ]

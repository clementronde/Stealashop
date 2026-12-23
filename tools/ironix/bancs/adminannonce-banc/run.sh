#!/usr/bin/env bash
# Banc adminannonce (Cantin 17/12 tard : « il y a un temps de 5 secondes […] il faut que tu le retires » et « un bouton
# suppression de l'annonce actuelle » ; Features.AdminAnnounceNoCooldown / …Dev et AdminAnnounceClear / …Dev).
# Quatre passes sur le vrai code :
#   serveur on    : vrais Config/AdminAnnounce, AdminAbuse, DeepFreeze, AdminAbuseService, AdminAnnounceService sur deux faux
#                   serveurs (harnais du banc adminannounce) : deux annonces de suite sans « Wait », retrait par le remote
#                   (ce serveur et l'autre, portée « ce serveur », non-admin refusé, retraits reçus faux refusés, panne
#                   MessagingService) ;
#   serveur coupe : interrupteurs coupés : « Wait 10 s », bouton refusé, retrait reçu ignoré ;
#   client on     : vrais TopSlot, AnnounceController, EventPillsController, AdminAnnouncementController, ZoneBannerController,
#                   Config/Features (harnais du banc fileannonces) : les annonces en attente de l'admin retirées, sa ligne
#                   effacée et l'emplacement libéré tout de suite, celles d'un autre admin et les annonces automatiques jamais ;
#   client coupe  : copie de Features où AdminAnnounceClear et sa variante Dev sont à false : rien ne bouge.
# Puis lecture (grep) du branchement. Usage : bash run.sh <racine du dépôt>      VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
NAME="banc adminannonce"
LUAU="$HOME/.rokit/bin/luau.exe"
if ! grep -q "AdminAnnounceClear = " "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$NAME : SAUTÉ, pas d'interrupteur AdminAnnounceClear : 0 vérification(s), 0 échec(s)"
	exit 0
fi
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
SERVER_FILES="shared/Config/AdminAnnounce.luau shared/Config/AdminAbuse.luau shared/Config/DeepFreeze.luau server/Services/AdminAbuseService.luau server/Services/AdminAnnounceService.luau"
CLIENT_FILES="client/Controllers/UI/TopSlot.luau client/Controllers/AnnounceController.luau client/Controllers/EventPillsController.luau client/Controllers/AdminAnnouncementController.luau client/Controllers/ZoneBannerController.luau shared/Config/Features.luau shared/Config/DeepFreeze.luau shared/Config/Announce.luau shared/Config/LiveEvents.luau shared/Config/AdminAbuse.luau shared/Config/AdminAnnounce.luau shared/Contract/Find.luau"
total=0
failed=0
passe() { # côté, mode, fichiers, harnais, tests
	local SIDE="$1" MODE="$2" FILES="$3" HARNESS="$4" TESTS="$5"
	local OUT="$T/$SIDE-$MODE.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		echo "MODE = \"$MODE\""
		echo "SOURCES = {}"
		for f in $FILES; do
			printf 'SOURCES["src/%s"] = [==========[\n' "$f"
			if [ "$MODE" = "coupe" ] && [ "$f" = "shared/Config/Features.luau" ]; then
				tr -d '\r' < "$SRC/$f" | sed -E 's/^(\s)AdminAnnounce(Clear|NoCooldown)(Dev)? = true,/\1AdminAnnounce\2\3 = false,/'
			else
				tr -d '\r' < "$SRC/$f"
			fi
			printf '\n]==========]\n'
		done
		tr -d '\r' < "$H/$HARNESS"
		tr -d '\r' < "$H/$TESTS"
	} > "$OUT"
	if [ "$MODE" = "coupe" ] && grep -qE "^\sAdminAnnounce(Clear|NoCooldown)(Dev)? = true," "$OUT"; then
		echo "$NAME : interrupteur pas coupé dans la passe $SIDE coupe : 0 vérification(s), 1 échec(s)"
		exit 1
	fi
	local W="$OUT"
	if command -v cygpath >/dev/null 2>&1; then W="$(cygpath -w "$OUT")"; fi
	local out line c f
	out=$("$LUAU" "$W" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^$NAME $SIDE $MODE : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "$NAME : passe $SIDE $MODE arrêtée avant la fin (erreur ci-dessus) : 0 vérification(s), 1 échec(s)"
		exit 1
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; fi
	c=$(printf '%s\n' "$line" | sed -E 's/^.* : ([0-9]+) vérification.*$/\1/')
	f=$(printf '%s\n' "$line" | sed -E 's/^.*, ([0-9]+) échec.*$/\1/')
	total=$((total + c))
	failed=$((failed + f))
}
passe serveur on "$SERVER_FILES" harnais-serveur.luau tests-serveur.luau
passe serveur coupe "$SERVER_FILES" harnais-serveur.luau tests-serveur.luau
passe client on "$CLIENT_FILES" harnais-client.luau tests-client.luau
passe client coupe "$CLIENT_FILES" harnais-client.luau tests-client.luau

# Branchement (lu) : chaque contrôle compte pour une vérification.
n=0
k=0
chk() { k=$((k+1)); if grep -q -- "$3" "$SRC/$2"; then [ "${VERBOSE:-}" = "1" ] && echo "ok    lu : $1"; else echo "ÉCHEC lu : $1"; n=$((n+1)); fi; }
# 23/12 : allumés aussi en PROD depuis le 17/12 (f0cd3ef2, Cantin : « je ne veux plus aucune différence entre dev et prod »).
chk "Features : AdminAnnounceNoCooldown allumé en PROD" shared/Config/Features.luau '^	AdminAnnounceNoCooldown = true,'
chk "Features : AdminAnnounceNoCooldownDev allumé" shared/Config/Features.luau '^	AdminAnnounceNoCooldownDev = true,'
chk "Features : AdminAnnounceClear allumé en PROD" shared/Config/Features.luau '^	AdminAnnounceClear = true,'
chk "Features : AdminAnnounceClearDev allumé" shared/Config/Features.luau '^	AdminAnnounceClearDev = true,'
chk "Net : remote AdminAnnounceClear (client vers serveur)" shared/Net/Definitions.luau 'Name = "AdminAnnounceClear",'
chk "Net : remote AdminAnnouncementClear (serveur vers clients)" shared/Net/Definitions.luau 'Name = "AdminAnnouncementClear",'
chk "Net : débit d'AdminAnnounce gardé (1 par seconde, garde-fou invisible)" shared/Net/Definitions.luau 'RatePerSecond = 1, -- V0 proposé (Cantin, 11/12)'
chk "Contract/UI : AnnounceSection.ClearAnnounceButton facultatif" shared/Contract/UI.luau 'Path = "AnnounceSection.ClearAnnounceButton", Class = BUTTON, Optional = true'
chk "AdminController : bouton branché sur AdminAnnounceClear" client/Controllers/AdminController.luau 'net.Client.AdminAnnounceClear:Fire()'
chk "AdminController : repli signalé (FallbackSignal)" client/Controllers/AdminController.luau 'FallbackSignal.Report("AdminAnnounceClear"'
chk "AdminController : bouton branché dans la section ANNOUNCE" client/Controllers/AdminController.luau '^	bindAnnounceClear(current, gui, root)'
chk "AdminAnnouncementController : écoute AdminAnnouncementClear" client/Controllers/AdminAnnouncementController.luau 'net.Client.AdminAnnouncementClear'
chk "AdminAnnouncementController : file du haut marquée par auteur" client/Controllers/AdminAnnouncementController.luau '		end, by)'
echo "$NAME : $((total + k)) vérification(s), $((failed + n)) échec(s)"
[ $((failed + n)) -eq 0 ]

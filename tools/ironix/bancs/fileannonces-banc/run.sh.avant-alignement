#!/usr/bin/env bash
# Banc fileannonces (Cantin 17/12 : « il faut que ça soit à la suite, il ne faut pas que ça se superpose » ;
# Features.TopAnnounceQueue / TopAnnounceQueueDev, Controllers/UI/TopSlot) : une seule file pour le haut de l'écran.
# Trois passes sur les vrais AnnounceController, EventPillsController (ruban), AdminAnnouncementController,
# ZoneBannerController, TopSlot et Config/Features :
#   on    : jeu DEV (IsDev vrai) : trois achats, le ruban d'un boost serveur et une annonce admin un par un, dans l'ordre,
#           jamais deux à la fois, chacun sa durée ; 31 en attente sans perte, 32 : une seule jetée ; entrée de zone pendant
#           une annonce : pas affichée ; annonce pendant l'entrée de zone : attend au plus sa durée ;
#   prod  : PROD (IsDev faux, TopAnnounceQueue = false) : comme avant ;
#   coupe : jeu DEV sur une copie de Features où TopAnnounceQueueDev = false : comme avant.
# Usage : bash run.sh <racine du dépôt>      VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
NAME="banc fileannonces"
LUAU="$HOME/.rokit/bin/luau.exe"
if [ ! -f "$SRC/client/Controllers/UI/TopSlot.luau" ]; then
	echo "$NAME : SAUTÉ, pas de Controllers/UI/TopSlot : 0 vérification(s), 0 échec(s)"
	exit 0
fi
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
FILES="client/Controllers/UI/TopSlot.luau client/Controllers/AnnounceController.luau client/Controllers/EventPillsController.luau client/Controllers/AdminAnnouncementController.luau client/Controllers/ZoneBannerController.luau shared/Config/Features.luau shared/Config/DeepFreeze.luau shared/Config/Announce.luau shared/Config/LiveEvents.luau shared/Config/AdminAbuse.luau shared/Config/AdminAnnounce.luau shared/Contract/Find.luau"
total=0
failed=0
for MODE in on prod coupe; do
	OUT="$T/fileannonces-$MODE.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		echo "MODE = \"$MODE\""
		echo "SOURCES = {}"
		for f in $FILES; do
			printf 'SOURCES["src/%s"] = [==========[\n' "$f"
			if [ "$f" = "shared/Config/Features.luau" ]; then
				# 17/12 (rubanachats) : le ruban d'achat de ce scénario n'existe plus avec PurchaseRibbonOff ; ce banc éprouve la
				# file, pas ce ruban : l'interrupteur est remis à false dans toutes les passes (le banc rubanachats le couvre).
				tr -d '\r' < "$SRC/$f" | sed -E 's/^(\s)PurchaseRibbonOffDev = true,/\1PurchaseRibbonOffDev = false,/' | {
					if [ "$MODE" = "coupe" ]; then sed -E 's/^(\s)TopAnnounceQueueDev = true,/\1TopAnnounceQueueDev = false,/'; else cat; fi
				}
			else
				tr -d '\r' < "$SRC/$f"
			fi
			printf '\n]==========]\n'
		done
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	if [ "$MODE" = "coupe" ] && grep -qE "^\sTopAnnounceQueue(Dev)? = true," "$OUT"; then
		echo "$NAME : TopAnnounceQueueDev pas coupé dans la passe coupe : 0 vérification(s), 1 échec(s)"
		exit 1
	fi
	W="$OUT"
	if command -v cygpath >/dev/null 2>&1; then W="$(cygpath -w "$OUT")"; fi
	out=$("$LUAU" "$W" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^$NAME $MODE : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "$NAME : passe $MODE arrêtée avant la fin (erreur ci-dessus) : 0 vérification(s), 1 échec(s)"
		exit 1
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; fi
	c=$(printf '%s\n' "$line" | sed -E 's/^.* : ([0-9]+) vérification.*$/\1/')
	f=$(printf '%s\n' "$line" | sed -E 's/^.*, ([0-9]+) échec.*$/\1/')
	total=$((total + c))
	failed=$((failed + f))
done

# Branchement (lu) : chaque contrôle compte pour une vérification.
n=0
k=0
chk() { k=$((k+1)); if grep -q -- "$3" "$SRC/$2"; then [ "${VERBOSE:-}" = "1" ] && echo "ok    lu : $1"; else echo "ÉCHEC lu : $1"; n=$((n+1)); fi; }
chk "Features : TopAnnounceQueue éteint en PROD" shared/Config/Features.luau 'TopAnnounceQueue = false,'
chk "Features : TopAnnounceQueueDev allumé" shared/Config/Features.luau 'TopAnnounceQueueDev = true,'
chk "Config/Announce : TopQueueMax = 30" shared/Config/Announce.luau 'TopQueueMax = 30,'
chk "Config/Announce : ServerLuckHold = 5" shared/Config/Announce.luau 'ServerLuckHold = 5,'
echo "$NAME : $((total + k)) vérification(s), $((failed + n)) échec(s)"
[ $((failed + n)) -eq 0 ]

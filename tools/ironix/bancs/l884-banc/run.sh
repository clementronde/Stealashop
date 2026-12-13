#!/usr/bin/env bash
# Banc hors Studio de L-884 (Clément 13/12 ; Features.FreeGiftSteps / FreeGiftStepsDev) : page Free Gift, chaque étape ouvre
# une fenêtre (1 LIKE notre LikePopup avec CHECKING ~2,5 s, 2 FAVORITE la fenêtre de favori de Roblox, 3 JOIN l'invitation
# au groupe), cadeau seulement aux membres et une seule fois (serveur), textes 1 HOUR et Day 7. Vrais RewardsController et
# GroupGiftService sur le harnais du banc freegift (notes partagées) ; faux GroupService et AvatarEditorService de stub.luau.
#   favold / favnew   FavoritePopup posée, FavoriteNativeOnly coupé (ouverte en repli) / allumé (jamais ouverte)
#   on        allumé, LikePopup posée ;   nopopup   allumé, sans fenêtre (repli) ;   off   coupé (comme avant)
# Sur une base sans L-884, « on » et « nopopup » rougissent ; « off » reste vert.
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
export NOTES
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
LABEL="banc l884 (Free Gift : LIKE, FAVORITE, JOIN en fenêtres ; FreeGiftSteps)"
H="$NOTES/a166-banc"
B="$NOTES/a150-banc/autres-bancs/a53-banc"
LUAU="$HOME/.rokit/bin/luau.exe"
FILES="shared server/Services/RewardService.luau server/Services/GroupGiftService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau client/Controllers/RewardsController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
total_checks=0
total_fails=0
for SCEN in on nopopup off favold favnew nested nestoff; do
	TMP="$(mktemp -d)"
	SRC="$ROOT/src"
	if grep -q "ShelfOpen = true" "$SRC/shared/Config/Features.luau"; then
		cp -r "$SRC" "$TMP/src"; sed -i 's/ShelfOpen = true,/ShelfOpen = false,/' "$TMP/src/shared/Config/Features.luau"; SRC="$TMP/src"
	fi
	OUT="$TMP/run.luau"
	{
		echo "SCENARIO = \"$SCEN\""; if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		tr -d '\r' < "$ME/stub.luau"
		cat "$B/stubs.luau" "$B/ext29.luau" "$B/ext38.luau" "$B/ext46.luau" "$B/stub-anticheat.luau" "$B/ext51.luau" "$B/ext53.luau"
		(cd "$SRC" && find $FILES -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		cat "$B/features.luau" "$B/setup51.luau" "$B/setup53.luau" "$H/setup166.luau"
		tr -d '\r' < "$ME/tests.luau"
	} > "$OUT"
	sed -i -E 's/^(\t)(Traps|Bodyguards|DoorGuard|CameraRadar|Cameras) = false,/\1\2 = true,/' "$OUT"
	sed -i -E "s/^(\t)(DailyJ2J7|RewardsV2|HeistZoneReference|GroupJoinGift|GroupGiftClaim|Playtime7|PlaytimeFixedItem) = false,/\1\2 = true,/" "$OUT"
	# Notre interrupteur : X selon le scénario, XDev coupé (le harnais n'est pas le jeu DEV).
	if [ "$SCEN" = "off" ]; then V=false; else V=true; fi
	sed -i -E "s/^(\t)FreeGiftSteps = (true|false),/\1FreeGiftSteps = $V,/; s/^(\t)FreeGiftStepsDev = (true|false),/\1FreeGiftStepsDev = false,/" "$OUT"
	# L-884 (LikePopupButtons) : allumé sauf « nestoff » ; Dev coupé (le harnais n'est pas le jeu DEV).
	if [ "$SCEN" = "nestoff" ]; then V=false; else V=true; fi
	sed -i -E "s/^(\t)LikePopupButtons = (true|false),/\1LikePopupButtons = $V,/; s/^(\t)LikePopupButtonsDev = (true|false),/\1LikePopupButtonsDev = false,/" "$OUT"
	# L-884 (FavoritePopup abandonnée) : FavoriteNativeOnly seulement dans « favnew », Dev coupé.
	if [ "$SCEN" = "favnew" ]; then V=true; else V=false; fi
	sed -i -E "s/^(\t)FavoriteNativeOnly = (true|false),/\1FavoriteNativeOnly = $V,/; s/^(\t)FavoriteNativeOnlyDev = (true|false),/\1FavoriteNativeOnlyDev = false,/" "$OUT"
	# Faux services (GroupService, AvatarEditorService), groupe du studio 777 (PlaceId 4242 : tests.luau).
	sed -i -E -e "s/^(\t\tContentProvider = ContentProvider,)\r?$/\1 GroupService = GroupServiceStub, AvatarEditorService = AvatarEditorStub,/" \
		-e "s/^(\t)GroupId = 0,/\1GroupId = 777,/" "$OUT"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	rm -rf "$TMP"
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error" | head -30; fi
	line=$(printf '%s\n' "$out" | grep -E "^scénario .* : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -20
		echo "  l884-$SCEN : 0 contrôles, 1 raté(s)"
		total_fails=$((total_fails + 1))
		continue
	fi
	c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/'); f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  l884-$SCEN : $c contrôles, $f raté(s)"
	total_checks=$((total_checks + c))
	total_fails=$((total_fails + f))
done
echo "$LABEL : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))

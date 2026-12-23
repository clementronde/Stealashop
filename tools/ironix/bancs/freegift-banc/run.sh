#!/usr/bin/env bash
# Banc hors Studio du Free Gift par CLAIM (Cantin, 12/12 ; Features.GroupGiftClaim / GroupGiftClaimDev, avec GroupJoinGift) :
# vrais GroupGiftService, RewardService, DataService… sur le harnais du banc j2j7 (a598 / a166 / a53, notes partagées),
# faux GroupService de ../j2j7-banc/groupstub.luau (Config/Admin.GroupId = 777), vrais Shared/OpenLuck et ChanceDetails.
#   claim  GroupJoinGift et GroupGiftClaim allumés (le fichier) : CLAIM refusé hors du groupe, ×2 de chance 30 min une fois,
#          relu tout de suite, multiplié avec le reste, temps gardé à la reconnexion (en ligne seulement), ancien don déjà
#          reçu = pris, groupe illisible, tuto pas fini, plus aucun don automatique ;
#   auto   GroupGiftClaim coupé : le don automatique d'avant (un colis de la meilleure zone), aucun CLAIM branché ;
#   cache  GroupGiftClaimCache allumé : un CLAIM refusé garde sa réponse 10 s (une lecture pour plusieurs clics) ;
#   off    GroupJoinGift coupé (GroupGiftClaim allumé) : rien de lu, rien de donné, CLAIM sans effet.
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
LABEL="banc freegift (Free Gift par CLAIM, groupe seulement, ×2 de chance personnelle 30 min)"
if ! grep -q "GroupGiftClaim" "$ROOT/src/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, GroupGiftClaim pas encore fusionné : 0 vérification(s), 0 échec(s)"
	exit 0
fi
J="$ME/../j2j7-banc"
H="$NOTES/a166-banc"
B="$NOTES/a150-banc/autres-bancs/a53-banc"
LUAU="$HOME/.rokit/bin/luau.exe"
FILES="shared server/Services/RewardService.luau server/Services/GroupGiftService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau client/Controllers/RewardsController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
total_checks=0
total_fails=0
# Contrôle des sources : la part Gift est passée aux trois calculs de la chance d une ouverture (startOpening,
# startReveal, drawLuckV2) ; une ouverture qui l oublierait passerait sinon au vert ici.
n=$(grep -c "Gift = OpenLuck.GiftFactorOf(player)" "$ROOT/src/server/Services/StoreHeistService.luau")
total_checks=$((total_checks + 1))
if [ "$n" != "3" ]; then echo "  ÉCHEC sources : Gift passée $n fois à OpenLuck.Combine dans StoreHeistService (attendu 3)"; total_fails=$((total_fails + 1)); fi
n=$(grep -c "Gift = OpenLuck.GiftFactorOf(player)" "$ROOT/src/shared/ChanceDetails.luau")
total_checks=$((total_checks + 1))
if [ "$n" != "1" ]; then echo "  ÉCHEC sources : Gift absente de ChanceDetails.PartsOf"; total_fails=$((total_fails + 1)); fi
for SCEN in claim auto off cache; do
	TMP="$(mktemp -d)"
	SRC="$ROOT/src"
	if grep -q "ShelfOpen = true" "$SRC/shared/Config/Features.luau"; then
		cp -r "$SRC" "$TMP/src"; sed -i 's/ShelfOpen = true,/ShelfOpen = false,/' "$TMP/src/shared/Config/Features.luau"; SRC="$TMP/src"
	fi
	OUT="$TMP/run.luau"
	{
		echo "SCENARIO = \"$SCEN\""; if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$J/groupstub.luau"
		cat "$B/stubs.luau" "$B/ext29.luau" "$B/ext38.luau" "$B/ext46.luau" "$B/stub-anticheat.luau" "$B/ext51.luau" "$B/ext53.luau"
		(cd "$SRC" && find $FILES -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		cat "$B/features.luau" "$B/setup51.luau" "$B/setup53.luau" "$H/setup166.luau" "$ME/tests.luau"
	} > "$OUT"
	sed -i -E 's/^(\t)(Traps|Bodyguards|DoorGuard|CameraRadar|Cameras) = false,/\1\2 = true,/' "$OUT"
	sed -i -E "s/^(\t)(DailyJ2J7|RewardsV2|HeistZoneReference|GroupJoinGift|GroupGiftClaim) = false,/\1\2 = true,/" "$OUT"
	# Alignement du 17/12 tard (copie d'avant : run.sh.avant-alignement) : deux décisions postérieures sont allumées partout ;
	# ce banc garde le Free Gift du 12/12 (×2 de chance 30 min, groupe relu à chaque CLAIM), sur une copie où elles sont
	# remises à false (PROD et …Dev) : GroupGiftItem (L-860 : Golden Reindeer à la place du ×2 LUCK ; bancs l860 et
	# pc1712-donnees-groupgift) et GroupGiftClaimCache (refus gardé 10 s ; le scénario « cache » le rallume juste dessous).
	# LuckP3 aussi (Cantin 18/12 : « le cadeau de groupe n'apporte aucune Luck », vérifié allumé par le banc luckp3).
	sed -i -E "s/^(\t)(GroupGiftItem|GroupGiftItemDev|GroupGiftClaimCache|GroupGiftClaimCacheDev|LuckP3|LuckP3Dev) = true,/\1\2 = false,/" "$OUT"
	if [ "$(grep -cE "^	(GroupGiftItem|GroupGiftItemDev|GroupGiftClaimCache|GroupGiftClaimCacheDev|LuckP3|LuckP3Dev) = false," "$OUT")" != "6" ]; then echo "$LABEL : GroupGiftItem, GroupGiftClaimCache ou LuckP3 pas coupé ($SCEN) : 0 vérification(s), 1 échec(s)"; exit 1; fi
	case "$SCEN" in
		auto) sed -i -E "s/^(\t)GroupGiftClaim = true,/\1GroupGiftClaim = false,/" "$OUT" ;;
		off) sed -i -E "s/^(\t)GroupJoinGift = true,/\1GroupJoinGift = false,/" "$OUT" ;;
		cache) sed -i -E "s/^(\t)GroupGiftClaimCache = false,/\1GroupGiftClaimCache = true,/" "$OUT" ;;
	esac
	sed -i -E -e "s/^(\t\tContentProvider = ContentProvider,)\r?$/\1 GroupService = GroupServiceStub,/" -e "s/^(\t)GroupId = 0,/\1GroupId = 777,/" "$OUT"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	rm -rf "$TMP"
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error" | head -30; fi
	line=$(printf '%s\n' "$out" | grep -E "^scénario .* : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -20
		echo "  freegift-$SCEN : 0 contrôles, 1 raté(s)"
		total_fails=$((total_fails + 1))
		continue
	fi
	c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/'); f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  freegift-$SCEN : $c contrôles, $f raté(s)"
	total_checks=$((total_checks + c))
	total_fails=$((total_fails + f))
done
echo "$LABEL : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))

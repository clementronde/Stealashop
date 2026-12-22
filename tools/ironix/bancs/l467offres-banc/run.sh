#!/usr/bin/env bash
# Banc l467offres (L-467 parties 6, 7 et 8 ; décisions de Cantin du 15/12 tard) : Starter Pack ouvert seul une fois par
# profil (Features.StarterPackAuto / …Dev) et file des offres ouvertes seules (Features.AutoOfferQueue / …Dev).
# Vrais MonetizationService (serveur), StarterPackOfferController et RewardsController (client) sur le harnais du banc l884
# (a53 et a166 des notes, faux GroupService de ../l884-banc/stub.luau), comme la partie « cadeau » de clement1412.
# Scénarios (tests.luau) :
#   tuto      nouveau joueur : rien pendant le tuto ; 3 min après sa fin (TutorialStep 0) l'offre est due ; masquée par une
#             poursuite (HudMask) : rien ; masque levé : la boutique Robux s'ouvre (V0 sans UI_StarterPack), pas le Free
#             Gift (Starter Pack d'abord) ; Free Gift 3 min après ; une seule fois (profil StarterAutoShown) ;
#   ancien    a fini le tuto avant, heure qui court, profil ancien sans le champ : 3 min après l'arrivée, UI_StarterPack
#             (prix, compte à rebours, BuyButton → achat du produit, NoThanksButton ferme) ; Free Gift à 10 min (> 3 min) ;
#   montre    profil déjà montré (StarterAutoShown) : jamais ;
#   expire    heure écoulée (PlaySeconds 3700) : jamais, rien d'écrit ;
#   achete    pack acheté : jamais ;
#   retour    parti à 2 min (rien d'écrit), revenu : ouverture prévue 3 min après le retour ;
#   expireattente, achatattente   offre finie ou pack acheté pendant les 3 min : jamais, rien d'écrit ;
#   giftdabord  Free Gift ouvert à 10 min, Starter Pack dû ensuite : il attend 3 min après le Free Gift ;
#   spseul    StarterPackAuto sans AutoOfferQueue : même scénario, le pack s'ouvre dès qu'il est dû (sans écart) ;
#   fileseule AutoOfferQueue sans StarterPackAuto : Free Gift comme avant, aucun Starter Pack ;
#   nonpret   boutique pas prête (aucun écran ne s'allume) : le pack ne retient pas le Free Gift ;
#   off       les deux interrupteurs coupés (X et Dev) : rien prévu, rien écrit, Free Gift à 10 min comme avant.
#   Toute ouverture seule : aucune fenêtre d'achat sans clic.
# Attentes en littéraux (180 s, 600 s, 99 R$, ids du produit StarterPack).
# Entrée du lanceur :  "l467offres:$REPO/tools/ironix/bancs/l467offres-banc/run.sh:$REPO"
#   bash run.sh [racine du dépôt]   L467_SCENARIOS="tuto ancien retour montre expire expireattente achete achatattente giftdabord spseul fileseule nonpret off" ; VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
N="$NOTES"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc l467offres (Starter Pack ouvert seul, une offre à la fois)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
total=0
failed=0

run() { # run <étiquette> <fichier assemblé>
	local label="$1" file="$2" out line c f
	out=$("$LUAU" "$(cygpath -w "$file")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$label] /"
		echo "  $label : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1))
		return
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|absent de" | sed "s/^/[$label] /" | head -40 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $label : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
}
# sources <racine src> <liste de chemins sous src>
sources() {
	(cd "$1" && find $2 -name '*.luau' 2>/dev/null | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}

H166="$N/a166-banc"
B53="$N/a150-banc/autres-bancs/a53-banc"
FILES="shared server/Services/RewardService.luau server/Services/GroupGiftService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau client/Controllers/RewardsController.luau client/Controllers/StarterPackOfferController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
scenario() { # scenario <nom>
	local SCEN="$1" S="$SRC" OUT="$TMP/l467.$1.luau" VSP VQ
	if grep -q "ShelfOpen = true" "$SRC/shared/Config/Features.luau"; then
		rm -rf "$TMP/src-l467"; cp -r "$SRC" "$TMP/src-l467"
		sed -i 's/ShelfOpen = true,/ShelfOpen = false,/' "$TMP/src-l467/shared/Config/Features.luau"; S="$TMP/src-l467"
	fi
	{
		echo "SCENARIO = \"$SCEN\""; if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		tr -d '\r' < "$H/../l884-banc/stub.luau"
		cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau"
		sources "$S" "$FILES"
		cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H166/setup166.luau"
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	sed -i -E 's/^(\t)(Traps|Bodyguards|DoorGuard|CameraRadar|Cameras) = false,/\1\2 = true,/' "$OUT"
	sed -i -E "s/^(\t)(DailyJ2J7|RewardsV2|HeistZoneReference|GroupJoinGift|GroupGiftClaim|FreeGiftAutoOpen) = false,/\1\2 = true,/" "$OUT"
	# Nos interrupteurs : X selon le scénario, XDev coupé (le harnais n'est pas le jeu DEV), comme FreeGiftAutoOpenDev.
	VSP=true; VQ=true
	case "$SCEN" in off) VSP=false; VQ=false ;; spseul) VQ=false ;; fileseule) VSP=false ;; esac
	sed -i -E "s/^(\t)StarterPackAuto = (true|false),/\1StarterPackAuto = $VSP,/; s/^(\t)AutoOfferQueue = (true|false),/\1AutoOfferQueue = $VQ,/; s/^(\t)(StarterPackAutoDev|AutoOfferQueueDev|FreeGiftAutoOpenDev) = (true|false),/\1\2 = false,/" "$OUT"
	# Lot « retour » (Cantin 22/12) coupé ici : ce banc prouve la règle d'avant (3 min) ; la nouvelle est dans retour2212.
	sed -i -E "s/^(\t)(StarterPackAfterCash|StarterPackAfterCashDev|OneOfferAtATime|OneOfferAtATimeDev) = true,/\1\2 = false,/" "$OUT"
	sed -i -E -e "s/^(\t\tContentProvider = ContentProvider,)\r?$/\1 GroupService = GroupServiceStub, AvatarEditorService = AvatarEditorStub,/" \
		-e "s/^(\t)GroupId = 0,/\1GroupId = 777,/" "$OUT"
	run "$SCEN" "$OUT"
}

for SCEN in ${L467_SCENARIOS:-tuto ancien retour montre expire expireattente achete achatattente giftdabord spseul fileseule nonpret off}; do
	scenario "$SCEN"
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

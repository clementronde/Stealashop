#!/usr/bin/env bash
# Banc protocole1612 (Cantin 16/12, protocole « Du visuel au jeu », pilotes Récompenses et Exclusive Crate) : preuve côté code
# des deux fiches de Contract/UI (UI.Fiches), sur le code réel, sans aucun contrôleur modifié ni vrai achat.
#   boutique     vrai RobuxShopController (écran v2 d'a208, faux Roblox d'a39) : Buy x1, x3, x10 de l'Exclusive Crate visent
#                Crate1, Crate3, Crate10, une fenêtre par appui, avant et après fermeture et réouverture ; passes prod (Ids de
#                Config/Monetization), dev (Ids de Config/ProductIds, jeu DEV, caisse et écran à cinq cases), frames (boutons posés en Frame, comme le DEV
#                au 16/12, L-943) ;
#   recompenses  vrais RewardService et RewardsController (harnais d'a53 et a166, comme rewardsready) : les mots d'état de la
#                maquette (« READY! » de Preview_3.RewardName, Template, Timer ; Today_Preview et Claimed visibles) ne
#                décident de rien ; seule la case que le serveur accepte se prend, une fois.
# Attentes en littéraux (tests.*.luau). Pas d'interrupteur neuf : le code testé est celui du dépôt (RewardsReadyLabel allumé
# comme dans le DEV).
#   bash run.sh [racine du dépôt]      PARTS="boutique recompenses" ; VERBOSE=1 : sortie complète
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
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc protocole1612 (Exclusive Crate : 3 actions = 3 produits ; READY de la maquette ignoré)"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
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
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to" | sed "s/^/[$label] /" | head -40 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $label : $c vérification(s), $f échec(s)"
	if [ "$c" = "0" ]; then failed=$((failed + 1)); fi
	total=$((total + c))
	failed=$((failed + f))
}
sources() { # sources <racine src> <liste de chemins sous src>
	(cd "$1" && find $2 -name '*.luau' | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}

for PART in ${PARTS:-boutique recompenses}; do
	if [ "$PART" = "boutique" ]; then
		A39="$NOTES/a164-banc/autres-bancs/a39-banc"
		CFILES="shared client/Controllers/UI client/Controllers/HudController.luau client/Controllers/RobuxShopController.luau"
		for PASS in prod dev frames; do
			OUT="$TMP/boutique.$PASS.luau"
			{
				printf -- '--!nocheck\nP1612_PASS = "%s"\n' "$PASS"
				if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
				cat "$A39/stubs.luau" "$A39/ext29.luau" "$A39/ext38.luau"
				sources "$SRC" "$CFILES"
				cat "$NOTES/a208-banc/common.luau"
				tr -d '\r' < "$ME/pre.boutique.luau"
				cat "$A39/setup.luau"
				tr -d '\r' < "$ME/tests.boutique.luau"
			} > "$OUT"
			perl "$NOTES/pc3-lot98-bancs/uis/uis.pl" "$OUT" || { echo "  boutique-$PASS : uis.pl en échec"; failed=$((failed + 1)); continue; }
			run "boutique-$PASS" "$OUT"
		done
	elif [ "$PART" = "recompenses" ]; then
		H="$NOTES/a166-banc"
		B="$NOTES/a150-banc/autres-bancs/a53-banc"
		FILES="shared server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau client/Controllers/RewardsController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
		RSRC="$SRC"
		if grep -q "ShelfOpen = true" "$SRC/shared/Config/Features.luau"; then
			cp -r "$SRC" "$TMP/src"; sed -i 's/ShelfOpen = true,/ShelfOpen = false,/' "$TMP/src/shared/Config/Features.luau"; RSRC="$TMP/src"
		fi
		OUT="$TMP/recompenses.luau"
		{
			if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
			cat "$B/stubs.luau" "$B/ext29.luau" "$B/ext38.luau" "$B/ext46.luau" "$B/stub-anticheat.luau" "$B/ext51.luau" "$B/ext53.luau"
			sources "$RSRC" "$FILES"
			cat "$B/features.luau" "$B/setup51.luau" "$B/setup53.luau" "$H/setup166.luau"
			tr -d '\r' < "$ME/tests.recompenses.luau"
		} > "$OUT"
		sed -i -E 's/^(\t)(Traps|Bodyguards|DoorGuard|CameraRadar|Cameras) = false,/\1\2 = true,/' "$OUT"
		sed -i -E "s/^(\t)(DailyJ2J7|Playtime7|PlaytimeFixedItem|HeistZoneReference|RewardsCardsV23|RewardsCardsV23Dev|RewardsReadyLabel|RewardsReadyLabelDev) = (true|false),/\1\2 = true,/" "$OUT"
		run "recompenses" "$OUT"
	fi
done

echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

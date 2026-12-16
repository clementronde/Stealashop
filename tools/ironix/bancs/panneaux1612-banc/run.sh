#!/usr/bin/env bash
# Banc panneaux1612 (lot H du 16/12, Clément : L-935 point 12, L-929 point 6, L-932 point 3 et rappel a ; Features.SignsFix1612
# / SignsFix1612Dev). Vrais ShopService (serveur), UnlockBannerController et TreadmillGoalController (client) dans un faux
# Roblox minimal (tests.luau) ; DataService, ToolService, CosmeticService, PlotService, UnboxService, Net, Motion et les
# boutiques remplacés par des faux qui notent les appels.
#   on    jeu DEV, interrupteurs du fichier (SignsFix1612Dev allumé) :
#         serveur : loin du comptoir, la prochaine arme et le prochain trail non possédés s'achètent (argent retiré, objet
#         donné) ; une autre arme, une aura, une arme déjà possédée ou trop chère : refusées, rien débité ;
#         bandeau : un clic sur le bouton posé DANS BuyButton (Pill) achète ; BUY d'une arme ou d'un trail envoie BuyItem(Id)
#         (rien d'autre), le bandeau confirme quand OwnedTools / OwnedCosmetics contient l'Id puis remonte ; la croix
#         intérieure ferme ;
#         Next Zone : panneau v7.4 (Panel.Progress.Label) : « ZONE n », « vitesse / requise » (2 700 → « 2.7K / 15K »),
#         « SPEED REQUIRED » visible, mis à jour quand la vitesse change ; sur le HUD, le cadre prend la largeur du bandeau ;
#   off   jeu DEV, SignsFix1612Dev coupé : tout comme avant (comptoir exigé, Pill sans effet, BUY d'arme = OpenOn, panneau
#         « NEXT ZONE » sans Progress.Label écrit, cadre du HUD à la taille du modèle) ;
#   prod  jeu non DEV, interrupteurs du fichier (SignsFix1612 coupé) : comme off.
# Sur la base (sans Features.SignsFix1612) : ROUGE.
#   bash run.sh [racine du dépôt] [passes…]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
shift || true
PASSES="${*:-on off prod}"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
LABEL="banc panneaux1612 (BUY des bandeaux Unlock, Next Zone du tapis)"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
F="$SRC/shared/Config/Features.luau"
if ! grep -qE "^	SignsFix1612 = false," "$F" || ! grep -qE "^	SignsFix1612Dev = true," "$F"; then
	echo "ÉCHEC : interrupteurs SignsFix1612 = false / SignsFix1612Dev = true absents de Config/Features"
	echo "$LABEL : 1 vérification(s), 1 échec(s)"
	exit 1
fi
total=0; failed=0
for PASS in $PASSES; do
	OUT="$TMP/panneaux1612.$PASS.luau"
	{
		printf -- '--!nocheck\nPASS = "%s"\n' "$PASS"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		echo "SOURCES = {}"
		(cd "$SRC" && { find shared -name '*.luau'; echo server/Services/ShopService.luau; echo client/Controllers/UnlockBannerController.luau; echo client/Controllers/TreadmillGoalController.luau; } | sort) | while read -r f; do
			printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$SRC/$f"; printf '\n]==========]\n'
		done
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	w="$OUT"; command -v cygpath >/dev/null 2>&1 && w="$(cygpath -w "$OUT")"
	out=$("$LUAU" "$w" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$PASS] /"
		echo "  $PASS : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1)); continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to" | sed "s/^/[$PASS] /" | head -40 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $PASS : $c vérification(s), $f échec(s)"
	total=$((total + c)); failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

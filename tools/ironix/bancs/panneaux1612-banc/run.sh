#!/usr/bin/env bash
# Banc panneaux1612 (lot H du 16/12, Clément : L-935 point 12, L-929 point 6, L-932 point 3 et rappel a ; décision de Cantin
# du 16/12 ; Features.SignsFix1612 / …Dev (visuel), BannerRemoteBuy / …Dev (achat à distance), UnlockBannerAction / …Dev).
# Vrais ShopService (serveur), UnlockBannerController et TreadmillGoalController (client) dans un faux Roblox minimal
# (tests.luau) ; DataService, ToolService, CosmeticService, PlotService, UnboxService, GuardService, CarryService, Net,
# Motion et les boutiques remplacés par des faux qui notent les appels. Chaque passe tourne sur une copie de src dont
# Config/Features est réglé ici (modèle vitreferme-banc/coupe.sh) :
#   on        jeu DEV, fichier tel quel : serveur, la prochaine arme et le prochain trail non possédés s'achètent à 200 studs
#             du comptoir (argent retiré, objet donné), jamais en poursuite, en portage, pendant le tuto (TutorialStep 5),
#             sans personnage ou mort ; une autre arme, une aura, un trail retiré ou gratuit en tête, une arme possédée ou
#             trop chère : refusés ; bandeau, clic sur le bouton posé DANS BuyButton (Pill) : BuyItem(Id) seul, un seul
#             achat pour un double clic, confirmé par OwnedTools / OwnedCosmetics ; la croix intérieure ferme ; Next Zone v7.4
#             (« ZONE n », « vitesse / requise », « SPEED REQUIRED »), cadre du HUD à la largeur du bandeau ;
#   off       SignsFix1612Dev et BannerRemoteBuyDev coupés : tout comme avant ;
#   nobuy     BannerRemoteBuyDev coupé seul : visuel allumé, achat à distance refusé, BUY ouvre la boutique (comme avant) ;
#   noaction  UnlockBannerActionDev coupé seul : aucun bandeau ; le serveur refuse l'achat à distance ;
#   prod      jeu non DEV, fichier tel quel (interrupteurs PROD coupés) : comme avant ;
#   noalways  UnlockBannerAlwaysDev coupé seul (Cantin 17/12, L-935 points 30-31) : un article montré une fois (croix ou
#             7 s) ne revient plus de la séance, comme avant ; allumé (autres passes) : le meilleur revient 30 s plus tard.
#   nobest    BannerBestPickDev coupé seul (Cantin 17/12) : la prochaine arme (le prochain trail) non possédée, comme
#             avant ; allumé (autres passes DEV) : le bandeau montre la meilleure que l'argent paie (Wrench à 1 000 $)
#             et le serveur vend à distance toute arme ou tout trail ni possédé, ni retiré, ni gratuit (Ice Pick d'un coup).
#   noturns   BannerTakeTurnsDev coupé seul (Cantin 17/12 tard) : l'arme d'abord, toujours, comme avant ; allumé (autres
#             passes DEV) : arme et trail payables proposés chacun son tour (Plunger, puis le trail, puis Plunger…).
# Sur la base (sans Features.SignsFix1612 ni BannerRemoteBuy) : ROUGE.
#   bash run.sh [racine du dépôt] [passes…]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
shift || true
PASSES="${*:-on off nobuy noaction prod noalways nobest noturns}"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
LABEL="banc panneaux1612 (BUY des bandeaux Unlock, Next Zone du tapis)"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
F="$SRC/shared/Config/Features.luau"
if ! grep -qE "^	SignsFix1612 = true," "$F" || ! grep -qE "^	SignsFix1612Dev = true," "$F" || ! grep -qE "^	BannerRemoteBuy = true," "$F" || ! grep -qE "^	BannerRemoteBuyDev = true," "$F"; then
	echo "ÉCHEC : interrupteurs SignsFix1612 / BannerRemoteBuy (true depuis l'alignement du 17/12 tard, avant : false ; Dev true) absents de Config/Features"
	echo "$LABEL : 1 vérification(s), 1 échec(s)"
	exit 1
fi
total=0; failed=0
for PASS in $PASSES; do
	COPY="$TMP/src-$PASS"; rm -rf "$COPY"; cp -r "$SRC" "$COPY"
	CF="$COPY/shared/Config/Features.luau"
	case "$PASS" in
		# Alignement du 17/12 tard (copie d'avant : run.sh.avant-alignement) : chaque coupe remet X ET XDev à false ; prod
		# (jeu non DEV) remet les X à false : …Dev seul n'allume pas la PROD.
		off) CUT="SignsFix1612 SignsFix1612Dev BannerRemoteBuy BannerRemoteBuyDev" ;;
		nobuy) CUT="BannerRemoteBuy BannerRemoteBuyDev" ;;
		noaction) CUT="UnlockBannerAction UnlockBannerActionDev" ;;
		noalways) CUT="UnlockBannerAlways UnlockBannerAlwaysDev" ;;
		nobest) CUT="BannerBestPick BannerBestPickDev" ;;
		noturns) CUT="BannerTakeTurns BannerTakeTurnsDev" ;;
		prod) CUT="SignsFix1612 BannerRemoteBuy UnlockBannerAction UnlockBannerAlways BannerBestPick BannerTakeTurns NextZoneTreadmillOnly" ;;
		*) CUT="" ;;
	esac
	for k in $CUT; do
		perl -pi -e "s/^(\t)$k = true,/\${1}$k = false,/" "$CF"
		if ! grep -qE "^	$k = false," "$CF"; then echo "  $PASS : $k pas coupé"; failed=$((failed + 1)); continue 2; fi
	done
	OUT="$TMP/panneaux1612.$PASS.luau"
	{
		printf -- '--!nocheck\nPASS = "%s"\n' "$PASS"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		echo "SOURCES = {}"
		(cd "$COPY" && { find shared -name '*.luau'; echo server/Services/ShopService.luau; echo client/Controllers/UnlockBannerController.luau; echo client/Controllers/TreadmillGoalController.luau; } | sort) | while read -r f; do
			printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$COPY/$f"; printf '\n]==========]\n'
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

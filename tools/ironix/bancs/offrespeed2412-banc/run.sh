#!/usr/bin/env bash
# Banc offrespeed2412 (L-977 point 7, demande de Clément du 24/12 ; Features.SpeedOfferNextTier / …Dev) : attrapé en zone 2 faute
# de vitesse, l'offre propose le palier suivant de l'échelle Speed. Vrais HelpInviteController, OfferGate, AutoOffer, HudMask,
# Motion, Net et Config ; de la capture (remote CatchScene) au clic. Config/Features tel quel, sauf « publie », « prodon »
# et « sansechelle » :
#   dev          le fichier tel quel dans le jeu DEV (interrupteur DEV seul) : les six paliers, ×64, possession inconnue, replis…
#   publie       DEV publié hors Studio, DevPublishedPurchases allumé : achats fermés tant que l'état du serveur n'est pas reçu ;
#   publiecoupe  DEV publié, DevPublishedPurchases coupé : aucune offre ;
#   prod         le fichier tel quel dans le jeu PROD (interrupteur coupé) : l'offre ×2 d'avant, rien d'autre écrit ;
#   prodon       jeu PROD, interrupteur allumé : les six paliers et leurs Ids PROD ;
#   test         jeu TEST : aucune offre ;
#   sansechelle  DEV, TrainingTiers coupé : ×2.
# Attentes en littéraux (textes et prix de L-977, Ids des produits DEV et PROD, images lues dans la place DEV le 24/12). Prix de
# Roblox : faux RobuxShopController.TiersApi (stub.luau), sans réponse au premier appel comme le vrai (sa forme : banc tierbtn).
# Mutants (une règle cassée dans une copie de src) : OS_MUTANTS=1 bash run.sh ; un seul : OS_MUTANT=<nom>.
# Harnais des notes partagées (a50, a186, a189) et faux de correctifsecrans-banc/stub.luau.
#   bash run.sh [racine du dépôt]      OS_PASSES="dev prod" ; VERBOSE=1 : sortie complète
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc offrespeed2412 (offre du palier Speed suivant)"
B="$NOTES/a50-banc"
X="$NOTES/a186-banc"
Y="$NOTES/a189-banc"
C=client/Controllers
HI=$C/HelpInviteController.luau
FILES="shared $C/UI $HI server/Services/DataService.luau server/Services/ToolService.luau server/Services/ShopService.luau $C/WeaponShopController.luau $C/UpgradeController.luau"
# mutant:passe qui doit le voir
MUTANTS="fixe:dev inconnu:dev possede:dev recalcul:dev sansverif:dev ombre:dev prix:dev prixconfig:dev buy:dev arrivee:dev amorce:dev apresfermeture:dev ombrecoupee:prod cadrecoupe:prod idinverse:prodon place:dev ligne:dev icone:dev mauvaiseicone:dev cadre:dev conseil:dev message:dev attente:dev boutique:dev deuxfois:dev ferme:publie toujours:prod repli:sansechelle"
if [ "${OS_MUTANTS:-}" = "1" ]; then
	bad=0
	for spec in ${OS_LISTE:-$MUTANTS}; do
		m="${spec%%:*}"
		r=$(OS_MUTANTS= OS_MUTANT=$m OS_PASSES="${spec#*:}" bash "$0" "$ROOT" 2>&1)
		n=$(printf '%s\n' "$r" | tail -1 | sed -nE 's/.*, ([0-9]+) échec.*/\1/p')
		first=$(printf '%s\n' "$r" | grep -m1 "ÉCHEC" | cut -c1-170)
		if [ "${n:-0}" -gt 0 ] && [ -n "$first" ]; then echo "mutant $m : ROUGE ($n) $first"; else echo "mutant $m : PAS VU ; $(printf '%s\n' "$r" | tail -2 | tr '\n' ' ')"; bad=1; fi
	done
	exit $bad
fi
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
mutate() { # mutate <racine src> : casse une règle
	local F=$HI E
	case "$OS_MUTANT" in
		fixe) E='s/Monetization\.TrainingCardKey\(owns\) or key/key/' ;;
		inconnu) E='s/\.Id > 0 and not known\(step\.Key\)/.Id > 0 and false/' ;;
		possede) E='s/ or owns\(pass\.Key\) then/ then/; s/Monetization\.TrainingMultiplier\(owns\) < pass\.Multiplier and //' ;;
		recalcul) E='s/local pass = shownPass\n/local pass = HelpInviteController.SpeedPass()\n/' ;;
		sansverif) E='s/if sellable\(pass\) then\n\t\t\t\tlocal ok/if pass then\n\t\t\t\tlocal ok/' ;;
		ombre) E='s/if shadow and shadow:IsA/if false and shadow:IsA/' ;;
		prix) E='s/tostring\(math\.floor\(price\)\)/"19"/' ;;
		prixconfig) E='s/tostring\(math\.floor\(price\)\)/tostring(pass.Price)/' ;;
		buy) E='s/then SPEED\.Buy else/then tostring(pass.Price) else/' ;;
		arrivee) E='s/until token ~= mine or writePrice\(gui, pass\)/until true/' ;;
		amorce) E='s/\t\t\t\tpriceText\(HelpInviteController\.SpeedPass\(\)\)/\t\t\t\tlocal _ = 0/' ;;
		apresfermeture) E='s/until token ~= mine or writePrice/until writePrice/' ;;
		ombrecoupee) E='s/\(amount :: TextLabel\)\.Text = tostring\(shownPass\.Price\)/write(gui, SPEED.Price, tostring(shownPass.Price))/' ;;
		cadrecoupe) E='s/if nextTier then Find\.path\(gui, SPEED\.Offer\) else nil/Find.path(gui, SPEED.Offer)/' ;;
		idinverse) F=shared/Config/Monetization.luau; E='s/2109367253/ID8/; s/2108941461/2109367253/; s/ID8/2108941461/' ;;
		place) E='s/typeof\(place\) == "UDim2"/false/' ;;
		ligne) E='s/string\.format\(SPEED\.Line, shownPass\.Multiplier\)/"Get ×2 Speed!"/' ;;
		icone) E='s/if icon and icon:IsA/if false and icon:IsA/' ;;
		mauvaiseicone) E='s/\n\treturn ""\nend\n/\n\treturn "rbxassetid:\/\/2"\nend\n/' ;;
		cadre) E='s/\(advice :: GuiObject\)\.Visible = not tier/local _ = tier/' ;;
		conseil) E='s/\(offer :: GuiObject\)\.Visible = tier/if tier then (offer :: GuiObject).Visible = true end/' ;;
		message) E='s/if tier then string\.format\(SPEED\.TierText, shownPass\.Multiplier\) else/if false then "" else/' ;;
		attente) E='s/if shownPass == nil then\n\t\t\t\treturn false/if shownPass == nil then\n\t\t\t\tshownPass = require(Config:WaitForChild("Monetization")).PassByKey.DoubleSpeed/' ;;
		boutique) E='s/if nextTierOn\(\) and HelpInviteController\.SpeedPass\(\) == nil then/if false then/' ;;
		deuxfois) E='s/\t\t\t\tspeedOffered = true/\t\t\t\tspeedOffered = false/' ;;
		ferme) E='s/ and not Monetization\.PurchasesBlocked\(\)//' ;;
		toujours) E='s/return gate ~= nil and gate\.Switch\("SpeedOfferNextTier"\)/return true/' ;;
		repli) E='s/nextTierOn\(\) and Monetization\.TrainingTiers\.Enabled then/nextTierOn() then/' ;;
		*) echo "mutant $OS_MUTANT inconnu"; exit 2 ;;
	esac
	perl -pi -e 's/\r//' "$1/$F"
	cp "$1/$F" "$TMP/avant"
	perl -0pi -e "$E" "$1/$F"
	if diff -q "$TMP/avant" "$1/$F" >/dev/null; then echo "mutant $OS_MUTANT : rien de changé dans $F"; exit 2; fi
}
total=0
failed=0
for PASS in ${OS_PASSES:-dev publie publiecoupe prod prodon test sansechelle}; do
	COPY="$SRC"
	case "${OS_MUTANT:+x}$PASS" in x* | publie | publiecoupe | prodon | sansechelle) COPY="$TMP/src-$PASS"; cp -r "$SRC" "$COPY" ;; esac
	[ -n "${OS_MUTANT:-}" ] && mutate "$COPY"
	if [ "$PASS" = publie ]; then
		perl -pi -e 's/^(\t)DevPublishedPurchases = (true|false),/$1DevPublishedPurchases = true,/' "$COPY/shared/Config/Features.luau"
		grep -q "^	DevPublishedPurchases = true," "$COPY/shared/Config/Features.luau" || { echo "  $PASS : DevPublishedPurchases pas allumé"; failed=$((failed + 1)); continue; }
	elif [ "$PASS" = publiecoupe ]; then # 25/12 : allumé dans le fichier (achats du DEV rouverts), coupé ici
		perl -pi -e 's/^(\t)DevPublishedPurchases = (true|false),/$1DevPublishedPurchases = false,/' "$COPY/shared/Config/Features.luau"
		grep -q "^	DevPublishedPurchases = false," "$COPY/shared/Config/Features.luau" || { echo "  $PASS : DevPublishedPurchases pas coupé"; failed=$((failed + 1)); continue; }
	elif [ "$PASS" = prodon ]; then
		perl -pi -e 's/^(\t)SpeedOfferNextTier = false,/$1SpeedOfferNextTier = true,/' "$COPY/shared/Config/Features.luau"
		grep -q "^	SpeedOfferNextTier = true," "$COPY/shared/Config/Features.luau" || { echo "  $PASS : SpeedOfferNextTier pas allumé"; failed=$((failed + 1)); continue; }
	elif [ "$PASS" = sansechelle ]; then
		perl -pi -e 's/^(\t)TrainingTiers(Dev)? = true,/$1TrainingTiers$2 = false,/' "$COPY/shared/Config/Features.luau"
		[ "$(grep -cE "^	TrainingTiers(Dev)? = false," "$COPY/shared/Config/Features.luau")" = 2 ] || { echo "  $PASS : TrainingTiers pas coupé"; failed=$((failed + 1)); continue; }
	fi
	case "$PASS" in prod | prodon) GAME=10774998269 ;; test) GAME=10778712931 ;; *) GAME=10774974820 ;; esac
	OUT="$TMP/run.$PASS.luau"
	{
		printf 'OS_PASS = "%s"\nOS_GAME = %s\nWITH_COSMETIC = true\n' "$PASS" "$GAME"
		cat "$B/stubs.luau" "$B/ext-motion.luau" "$B/ext-a50.luau" "$X/ext-a186.luau" "$Y/ext-a189.luau"
		tr -d '\r' < "$ME/../correctifsecrans-banc/stub.luau"
		tr -d '\r' < "$ME/stub.luau"
		(cd "$COPY" && find $FILES -name '*.luau' | sort) | awk -v root="$COPY" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		cat "$B/setup.luau"
		tr -d '\r' < "$ME/tests.luau"
	} > "$OUT"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$PASS] /"
		echo "  $PASS : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1))
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to" | sed "s/^/[$PASS] /" | head -40 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $PASS : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

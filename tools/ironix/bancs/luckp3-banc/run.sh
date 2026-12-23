#!/usr/bin/env bash
# Banc hors Studio luckp3 (Cantin 18/12 ; Features.LuckP3 / LuckP3Dev ; Shared/LuckP3, Config/LuckP3 ; études
# docs/claude/notes/luck-1812 : SYNTHESE.md puis ADDITIF.md). Luck ADDITIVE, règle B (validation finale de Cantin, 18/12 nuit).
# Vrais Shared/LuckP3, ChanceDetails, OpenLuck, Lockpick, ItemOdds, ItemWeight, Config ; VRAI tirage (drawRarity,
# drawMutation, drawShelfContent extraits de StoreHeistService ; composition lue dans startReveal) ; vrai chargement du
# cadeau du groupe (onClaimLoaded extrait de GroupGiftService).
# Attentes : des LITTÉRAUX recopiés des CSV de l'étude additive (donnees.luau : ADD-x3, ADD-rarete, ADD-profils,
# ADD-mutations, ADD-rayons, lignes « ADD-B-recommande », calculées par le simulateur de l'étude, hors de src/) et les
# exemples de Cantin (×5, ×13, ×16, ×20 ; 28,4 / 56,8 / 100 %), jamais recalculés par la règle testée ; plus des
# PROPRIÉTÉS vérifiées sans la formule (dominance, hausses strictes, validité).
#   on    LuckP3 et LuckP3Dev passés à true dans une copie de Features : somme des ×N, rayons, les 420 situations « ×3 Luck
#         contre sans », 252 profils (rareté, poids, mutations, compteur), tirage = vue (tirages et bornes exactes), sans
#         compétence = 0/4, compteur +1 par réussite, expirations (dose, Server Luck, file, Luck Rush, admin), changements
#         de Server Luck, anciennes sauvegardes (reste du cadeau du groupe purgé, aucune chance fantôme), achats cumulés (56
#         états), caisse, roue, vue d'achat et ses sommes, cote « 1 IN N », textes, mesure LockpickSeries ;
#   off   les deux coupés : rien de P3 ne s'applique (rayons = StockOdds, vue = publié, dose × gamepass, +1,5 par
#         réussite, méga tirage multiplié, cadeau du groupe relancé comme avant, textes d'avant) ;
#   depot le fichier tel quel : LuckP3 = false (PROD), LuckP3Dev = true (DEV) : coupé en PROD, allumé dans le jeu DEV.
# Mutants : mutants.sh. Attentes d'avant la Luck additive (P3 multiplicatif) : tests.avant-additif.luau, mutants.avant-additif.sh.
#   bash run.sh [racine du dépôt]   VARIANTES="on off" ; VERBOSE=1 : lignes ok
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
# 18/12 (OddsWithoutWith) : ce banc vérifie l'ancien « maintenant / après » ; il tourne sur une copie où l'interrupteur est coupé
# (la vue « sans / avec » est couverte par oddsconform).
OWW_TMP="$(mktemp -d)"
cp -r "$ROOT/src" "$OWW_TMP/src"
perl -0pi -e 's/^(\s)OddsWithoutWith = true,/$1OddsWithoutWith = false,/m; s/^(\s)OddsWithoutWithDev = true,/$1OddsWithoutWithDev = false,/m' "$OWW_TMP/src/shared/Config/Features.luau"
SRC="$OWW_TMP/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc luckp3 (Luck additive, règle B : tirage = valeurs de l'étude, vue = tirage, coupé = publié)"
if ! grep -q '^	LuckP3 = ' "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "  ÉCHEC Features.LuckP3 absent de $ROOT"
	echo "$LABEL : 1 vérification(s), 1 échec(s)"
	exit 1
fi
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
total=0
failed=0
for v in ${VARIANTES:-on off depot}; do
	OUT="$TMP/run.$v.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		echo "VARIANTE = \"$v\""
		if [ -n "${TIRAGES:-}" ]; then echo "TIRAGES = $TIRAGES"; fi # mutants.sh : peu de tirages, fréquences non vérifiées
		echo 'SOURCES = {}'
		for path in shared/Config/*.luau shared/ItemWeight.luau shared/ZoneBoxOdds.luau shared/OpenLuck.luau shared/LuckRecal.luau shared/LuckP3.luau shared/Lockpick.luau shared/ItemOdds.luau shared/Format.luau shared/BoxZoneTag.luau shared/ChanceDetails.luau shared/ZoneBoxEverywhere.luau shared/Net/Definitions.luau server/Services/StoreHeistService.luau server/Services/Reveal/OpenPick.luau client/Controllers/LockpickController.luau server/Services/GroupGiftService.luau server/Services/EventService.luau server/Services/WheelService.luau server/Services/MonetizationService.luau client/Controllers/WheelController.luau client/Controllers/RobuxShopController.luau client/Controllers/RobuxShop/ChanceView.luau; do
			for file in $(cd "$SRC" && ls $path 2>/dev/null); do
				printf 'SOURCES["%s"] = [==========[\n' "$file"
				if [ "$v" = "on" ] && [ "$file" = "shared/Config/Features.luau" ]; then
					tr -d '\r' < "$SRC/$file" | sed -E 's/^(\t)(LuckP3|LuckP3Dev) = (true|false),/\1\2 = true,/'
				elif [ "$v" = "off" ] && [ "$file" = "shared/Config/Features.luau" ]; then
					tr -d '\r' < "$SRC/$file" | sed -E 's/^(\t)(LuckP3|LuckP3Dev) = (true|false),/\1\2 = false,/'
				else
					tr -d '\r' < "$SRC/$file"
				fi
				printf '\n]==========]\n'
			done
		done
		tr -d '\r' < "$ME/donnees.luau"
		tr -d '\r' < "$ME/tests.luau"
	} > "$OUT"
	want="true"
	if [ "$v" = "off" ]; then want="false"; fi
	if [ "$v" != "depot" ] && [ "$(grep -cE "^	(LuckP3|LuckP3Dev) = $want," "$OUT")" != "2" ]; then
		echo "  $v : interrupteurs pas posés dans la copie"
		failed=$((failed + 1))
		continue
	fi
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$v] /"
		echo "  $v : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1))
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC" | sed "s/^/[$v] /" | head -60 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $v : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

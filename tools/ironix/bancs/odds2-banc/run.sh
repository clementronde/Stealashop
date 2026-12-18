#!/usr/bin/env bash
# Banc hors Studio odds2 (Cantin 18/12, Play : « pour le ×3 chance personnel, il y a le même pourcentage pour maintenant et
# après » ; « les odds de l'exclusive crate doivent être en relation avec la chance actuelle du joueur »).
# Features.OddsBoostFix / …Dev et Features.CrateLuck / …Dev. Vrais Shared/ChanceDetails, OpenLuck, LuckRecal, Config ; VRAI
# tirage : drawLuck, drawLuckV2, drawShelfContent extraits de StoreHeistService (comme chancesvraies), drawCrate extrait de
# MonetizationService. Attentes en littéraux calculés à part (attentes.py : les tables de Config recopiées à la main, une
# autre écriture de la règle, jamais ChanceDetails ni OpenLuck).
#   on    comme le dépôt : pour chaque zone et chaque caisse de son rayon, vue (Box, ForOffer Now / After) = littéral =
#         fréquences du vrai tirage, sans bonus, ×3 Luck, Server Luck ×2 / ×4 / ×8, ×2 Luck permanent, ×2 permanent + ×3 ;
#         meilleure caisse de la zone : Now = After ET tirage inchangé (règle AboveBox) ; caisse en dessous : After ≠ Now ET
#         tirage différent ; caisse exclusive : ×1 = 30 / 30 / 25 / 10 / 4 / 1 exactement, ×2, ×3, ×5 = littéraux = tirage,
#         textes des cases, vue = tirage ;
#   off   OddsBoostFix et CrateLuck coupés (et leurs …Dev) : After de la ×3 Luck = la dose seule (comme avant), caisse fixe
#         quelle que soit la chance, CrateTexts nil.
# Mutants : mutants.sh.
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
LABEL="banc odds2 (vue des chances = vrai tirage par zone et par caisse avec ×3 Luck, Server Luck, ×2 Luck ; caisse exclusive à la chance du joueur)"
if ! grep -q '^	CrateLuck = ' "$SRC/shared/Config/Features.luau" 2>/dev/null || ! grep -q '^	OddsBoostFix = ' "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "  ÉCHEC Features.OddsBoostFix ou CrateLuck absent de $ROOT"
	echo "$LABEL : 1 vérification(s), 1 échec(s)"
	exit 1
fi
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
total=0
failed=0
for v in ${VARIANTES:-on off}; do
	OUT="$TMP/run.$v.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		if [ -n "${DUMP:-}" ]; then echo "DUMP = true"; fi
		echo "VARIANTE = \"$v\""
		echo 'SOURCES = {}'
		for path in shared/Config/*.luau shared/ItemWeight.luau shared/ZoneBoxOdds.luau shared/OpenLuck.luau shared/LuckRecal.luau shared/Lockpick.luau shared/ItemOdds.luau shared/Format.luau shared/BoxZoneTag.luau shared/ChanceDetails.luau shared/ZoneBoxEverywhere.luau server/Services/StoreHeistService.luau server/Services/MonetizationService.luau; do
			for file in $(cd "$SRC" && ls $path 2>/dev/null); do
				printf 'SOURCES["%s"] = [==========[\n' "$file"
				if [ "$v" = "off" ] && [ "$file" = "shared/Config/Features.luau" ]; then
					tr -d '\r' < "$SRC/$file" | sed -E 's/^(\t)(OddsBoostFix|OddsBoostFixDev|CrateLuck|CrateLuckDev) = true,/\1\2 = false,/'
				else
					tr -d '\r' < "$SRC/$file"
				fi
				printf '\n]==========]\n'
			done
		done
		tr -d '\r' < "$ME/attentes.luau"
		tr -d '\r' < "$ME/tests.luau"
	} > "$OUT"
	if [ "$v" = "off" ] && [ "$(grep -cE '^	(OddsBoostFix|OddsBoostFixDev|CrateLuck|CrateLuckDev) = false,' "$OUT")" != "4" ]; then
		echo "  $v : interrupteurs pas coupés"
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
	if [ "${VERBOSE:-}" = "1" ] || [ -n "${DUMP:-}" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC" | sed "s/^/[$v] /" | head -60 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $v : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

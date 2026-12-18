#!/usr/bin/env bash
# Banc hors Studio chancesvraies (audit du 13/12, secteur colis P3 ; décision n° 2 de Cantin du 13/12 : les chances des boosts
# de luck, ×3 Luck et Server Luck ×2/×4/×8, montrées avant l'achat). Compare la vue « Détails des chances »
# (Shared/ChanceDetails : PartsOf, Box, ForOffer) au VRAI tirage du serveur : drawLuck, drawLuckV2 et drawShelfContent
# extraits de StoreHeistService, enchaînés comme startReveal (luck de l'admin abuse quand Reveal.EventLuck est coupé, méga
# tirage d'un admin multiplié après), 100 000 tirages par cas. Attentes en littéraux (mesurées sur le tirage du serveur,
# Config du 13/12) et écart vue / tirage ≤ 0,5 point. Vérifie aussi que les offres de Luck montrent leurs chances
# (Features.LuckOddsHidden et LuckOddsHiddenDev à false, Monetization.LuckOddsHidden faux en PROD comme en DEV).
# Rouge sur 53a1ef2d (vue sans l'admin abuse ni le méga tirage, offres de Luck sans chances), vert après.
#   bash run.sh [racine du dépôt]      VERBOSE=1 : lignes ok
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
LABEL="banc chancesvraies (vue des chances = tirage du serveur, admin abuse et méga tirage compris ; chances des offres de Luck montrées)"
if [ ! -f "$SRC/shared/ChanceDetails.luau" ]; then
	echo "$LABEL : SAUTÉ, pas de Shared/ChanceDetails dans $ROOT : 0 vérification(s), 0 échec(s)"
	exit 0
fi
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
OUT="$TMP/run.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
	echo 'SOURCES = {}'
	for path in shared/Config/*.luau shared/ItemWeight.luau shared/ZoneBoxOdds.luau shared/OpenLuck.luau shared/ItemOdds.luau shared/Format.luau shared/BoxZoneTag.luau shared/ChanceDetails.luau shared/ZoneBoxEverywhere.luau server/Services/StoreHeistService.luau server/Services/AdminTargetService.luau server/Services/AdminAbuseService.luau; do
		for file in $(cd "$SRC" && ls $path 2>/dev/null); do
			printf 'SOURCES["%s"] = [==========[\n' "$file"; tr -d '\r' < "$SRC/$file"; printf '\n]==========]\n'
		done
	done
	tr -d '\r' < "$ME/tests.luau"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then
	printf '%s\n' "$out" | tail -25
	echo "$LABEL : arrêté avant la fin (erreur ci-dessus) : 0 vérification(s), 1 échec(s)"
	exit 1
fi
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|^  " | head -80 || true; fi
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
echo "$LABEL : $line"
exit $((f > 0))

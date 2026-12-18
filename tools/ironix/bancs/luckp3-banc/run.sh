#!/usr/bin/env bash
# Banc hors Studio luckp3 (Cantin 18/12 ; Features.LuckP3 / LuckP3Dev, éteints ; Shared/LuckP3, Config/LuckP3 ; étude
# docs/claude/notes/luck-1812). Vrais Shared/LuckP3, ChanceDetails, OpenLuck, ItemOdds, ItemWeight, Config ; VRAI tirage
# (drawRarity, drawMutation, drawShelfContent extraits de StoreHeistService ; composition lue dans startReveal).
# Attentes : des LITTÉRAUX recopiés des CSV de l'étude (S-profils, S-mutations, S-rayons : calculés par le simulateur de
# l'étude, hors de src/), jamais recalculés par la règle testée.
#   on    LuckP3 et LuckP3Dev passés à true dans une copie de Features : rayons K3, part de la meilleure rareté par colis
#         (zones 1, 3, 6 ; 0/4 et 4/4 ; sans boost, ×3 Luck, Server ×8, cumul ×48), poids, mutations (0/4 à 4/4 et boosts),
#         coefficients, cumul et plafond des boosts, sans compétence = 0/4, déterminisme, vue = tirage du serveur (tirages),
#         vue d'achat (mutations et poids pour toute offre), cote « 1 IN N », caisse exclusive inchangée ;
#   off   comme le dépôt : rien de P3 ne s'applique (rayons = StockOdds, vue = publié, aucune ligne de poids).
# Mutants : mutants.sh.
#   bash run.sh [racine du dépôt]   VARIANTES="on off" ; VERBOSE=1 : lignes ok
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc luckp3 (Luck déterministe P3 : tirage = valeurs de l'étude, vue = tirage, coupé = publié)"
if ! grep -q '^	LuckP3 = ' "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "  ÉCHEC Features.LuckP3 absent de $ROOT"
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
		echo "VARIANTE = \"$v\""
		echo 'SOURCES = {}'
		for path in shared/Config/*.luau shared/ItemWeight.luau shared/ZoneBoxOdds.luau shared/OpenLuck.luau shared/LuckRecal.luau shared/LuckP3.luau shared/Lockpick.luau shared/ItemOdds.luau shared/Format.luau shared/BoxZoneTag.luau shared/ChanceDetails.luau shared/ZoneBoxEverywhere.luau server/Services/StoreHeistService.luau; do
			for file in $(cd "$SRC" && ls $path 2>/dev/null); do
				printf 'SOURCES["%s"] = [==========[\n' "$file"
				if [ "$v" = "on" ] && [ "$file" = "shared/Config/Features.luau" ]; then
					tr -d '\r' < "$SRC/$file" | sed -E 's/^(\t)(LuckP3|LuckP3Dev) = false,/\1\2 = true,/'
				else
					tr -d '\r' < "$SRC/$file"
				fi
				printf '\n]==========]\n'
			done
		done
		tr -d '\r' < "$ME/tests.luau"
	} > "$OUT"
	if [ "$v" = "on" ] && [ "$(grep -cE '^	(LuckP3|LuckP3Dev) = true,' "$OUT")" != "2" ]; then
		echo "  $v : interrupteurs pas allumés dans la copie"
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

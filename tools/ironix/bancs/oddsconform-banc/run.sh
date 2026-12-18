#!/usr/bin/env bash
# Banc hors Studio oddsconform (Cantin 18/12 ; Features.OddsConform / …Dev ; règle Roblox des objets payants au hasard ;
# étude luck-1812, partie D, C1 et C2). Vrais Shared/ChanceDetails, OpenLuck, LuckRecal, Lockpick, Config ; VRAI tirage
# (drawLuck, drawLuckV2, drawShelfContent extraits de StoreHeistService ; composition de la série lue dans startReveal et
# Pick.Resolve). Attente calculée à part : table du ×N et Combine (vrais modules), puis la règle du crochetage et du
# recalage écrite dans le banc (base + 1,5 k, tirage = base × finale ÷ (base + 6)), jamais ChanceDetails.
#   on    comme le dépôt : compétence (règle d'OpenPick.Windows) ; Box avec Picks 0 à 4 = attente, toutes zones, toutes
#         caisses, sans bonus, ×3 Luck, Server ×2 / ×8, ×2 Luck, ×2 + ×3 ; vrai tirage après une série = vue ; vues d'achat
#         ×3 Luck, Server ×2 / ×4 / ×8, ×2 Luck permanent (C1 : vue présente, After = dose × gamepass, déjà possédé, compte
#         restreint) pour chaque résultat 0/4 à 4/4, défaut 0/4, sans compétence (pas de série) ; texte de la carte ×3 Luck ;
#   off   OddsConform, OddsWithoutWith et leurs …Dev coupés : comme avant (pas de vue ×2 Luck, pas de crochetage dans la
#         vue, ancien texte).
#   ancien OddsWithoutWith et …Dev coupés seuls : vues d'achat « maintenant / après l'achat », comme avant (Cantin 18/12).
# OddsWithoutWith (Cantin 18/12, « avant la luck et après la luck ») : variante on, colonne Now = le tirage SANS le boost de
# l'offre (état du joueur sans ce boost), After = AVEC ; section 6 : même chose sur le jeu DEV (Luck P3 additive, vrai
# Shared/LuckP3), joueur de Cantin (dose ×3, gamepass ×2, Server ×2) : sommes 4 → 7, 5 → 7, 5 → 13.
# Mutants : mutants.sh.
#   bash run.sh [racine du dépôt]   VARIANTES="on off" ; VERBOSE=1 : lignes ok
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc oddsconform (vue des chances = tirage selon le crochetage ; vue du ×2 Luck permanent)"
if ! grep -q '^	OddsConform = ' "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "  ÉCHEC Features.OddsConform absent de $ROOT"
	echo "$LABEL : 1 vérification(s), 1 échec(s)"
	exit 1
fi
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
total=0
failed=0
for v in ${VARIANTES:-on ancien off}; do
	OUT="$TMP/run.$v.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		echo "VARIANTE = \"$v\""
		echo 'SOURCES = {}'
		for path in shared/Config/*.luau shared/ItemWeight.luau shared/ZoneBoxOdds.luau shared/OpenLuck.luau shared/LuckRecal.luau shared/Lockpick.luau shared/ItemOdds.luau shared/Format.luau shared/BoxZoneTag.luau shared/ChanceDetails.luau shared/LuckP3.luau shared/ZoneBoxEverywhere.luau server/Services/StoreHeistService.luau server/Services/Reveal/OpenPick.luau; do
			for file in $(cd "$SRC" && ls $path 2>/dev/null); do
				printf 'SOURCES["%s"] = [==========[\n' "$file"
				if [ "$v" = "off" ] && [ "$file" = "shared/Config/Features.luau" ]; then
					tr -d '\r' < "$SRC/$file" | sed -E 's/^(\t)(OddsConform|OddsConformDev|OddsWithoutWith|OddsWithoutWithDev) = true,/\1\2 = false,/'
				elif [ "$v" = "ancien" ] && [ "$file" = "shared/Config/Features.luau" ]; then
					tr -d '\r' < "$SRC/$file" | sed -E 's/^(\t)(OddsWithoutWith|OddsWithoutWithDev) = true,/\1\2 = false,/'
				else
					tr -d '\r' < "$SRC/$file"
				fi
				printf '\n]==========]\n'
			done
		done
		tr -d '\r' < "$ME/tests.luau"
	} > "$OUT"
	if [ "$v" = "off" ] && [ "$(grep -cE '^	(OddsConform|OddsConformDev|OddsWithoutWith|OddsWithoutWithDev) = false,' "$OUT")" != "4" ]; then
		echo "  $v : interrupteurs pas coupés"
		failed=$((failed + 1))
		continue
	fi
	if [ "$v" = "ancien" ] && [ "$(grep -cE '^	(OddsWithoutWith|OddsWithoutWithDev) = false,' "$OUT")" != "2" ]; then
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
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC" | sed "s/^/[$v] /" | head -60 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $v : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

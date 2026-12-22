#!/usr/bin/env bash
# Banc hors Studio l885 (L-885 points 2 et 3, Clément 13/12 : écran des chances UI_ChanceDetails, L-583, UI-025 ;
# Features.ChanceDropScreen / ChanceDropScreenDev). Vrai RobuxShopController, vrais Controllers/RobuxShop/ChanceView et
# TrainingTiers, vrai Shared/ChanceDetails, sur le faux Roblox du banc a39 et l'écran v2 du banc a208 (comme chancesvue, lus
# sur place dans le dossier des notes de bancs : NOTES_BANCS ou le défaut de bancs.sh). Jeu PROD (variantes Dev sans effet).
#   on       ChanceDropScreen allumé dans les sources en mémoire, version grise du code : titre « DROP CHANCES (%) », zone
#            d'ouverture = meilleure zone, colonne de colis complète (ZoneOdds), textes sans « < » et à 100 % exactement,
#            mention d'arrondi, pastille Odds de 44 px ;
#   clement  allumé, écran de Clément sans RoundNote : la mention suit Note ; ses éléments ne sont pas retouchés ;
#   clementavant  le même, OddsWithoutWith coupé (avant Cantin 18/12) : colonnes « Now » / « After buying » au lieu de « WITHOUT » / « WITH » ;
#   off      interrupteur comme le dépôt (coupé en PROD) : titre « Real chances (%) », zone de départ d'avant, textes de
#            ChanceDetails.Text, aucune mention, bouton de 0 px de large mini.
# Rouge sur la base 671f0ee6 (pas de ChanceDropScreen : une vérification échoue d'emblée).
#   bash run.sh [racine du dépôt]   VARIANTES="on off" : variantes choisies ; VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
if [ -n "${NOTES_BANCS:-}" ]; then B="$NOTES_BANCS"; else
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	B=""
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && B="$d"; done
fi
A39="$B/a164-banc/autres-bancs/a39-banc"
NAME="banc l885 (écran des chances : titre, meilleure zone, colis de la zone, arrondi à 100 %, pastille Odds)"
if [ ! -f "$A39/stubs.luau" ]; then
	echo "$NAME : arrêté, faux Roblox du banc a39 introuvable ($A39) : 0 vérification(s), 1 échec(s)"
	exit 1
fi
if ! grep -q 'ChanceDropScreen = ' "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "  ÉCHEC Features.ChanceDropScreen absent de $ROOT (écran des chances d'avant L-885)"
	echo "$NAME : 1 vérification(s), 1 échec(s)"
	exit 1
fi
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
FILES="shared client/Controllers/UI client/Controllers/RobuxShop client/Controllers/HudController.luau client/Controllers/RobuxShopController.luau"
total=0
failed=0
for v in ${VARIANTES:-on clement clementavant clementoff off}; do
	OUT="$TMP/run.$v.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$A39/stubs.luau" "$A39/ext29.luau" "$A39/ext38.luau"
		(cd "$SRC" && find $FILES -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		cat "$B/a208-banc/common.luau"
		echo "VARIANTE = \"$v\""
		tr -d '\r' < "$H/pre.luau"
		cat "$A39/setup.luau"
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	if ! perl "$B/pc3-lot98-bancs/uis/uis.pl" "$OUT"; then
		echo "  $v : uis.pl a échoué"
		failed=$((failed + 1))
		continue
	fi
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "  $v : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1))
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|^  " | head -60 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $v : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
done
echo "$NAME : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

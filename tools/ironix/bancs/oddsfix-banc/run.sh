#!/usr/bin/env bash
# Banc hors Studio oddsfix (Cantin 18/12 : « les odds […] ne sont pas du tout bonnes » ; Features.OddsViewFix / OddsViewFixDev).
# Vrai RobuxShopController, vrais Controllers/RobuxShop/ChanceView et TrainingTiers, vrai Shared/ChanceDetails, sur le faux
# Roblox du banc a39 et l'écran v2 du banc a208 (comme l885), avec une copie de l'écran UI_ChanceDetails de Clément relevé dans
# la place DEV le 18/12 (positions, Preview_* d'exemple, ColNow / ColAfter, aucun UIListLayout, pas de Shelf).
#   on    OddsViewFix comme le dépôt (allumé) : caisse = exactement ses 6 objets aux chances de Monetization.Crate.Odds
#         (littéraux), aucune ligne de rareté ni d'exemple ; ×2 Server Luck et ×3 Luck = lignes de rareté (Now et After égaux
#         à ChanceDetails.Box calculé à part), aucune ligne d'objet ; lignes l'une sous l'autre dans leur cadre ;
#   notint OddsRarityTint coupé : vue corrigée, pastilles de Clément non teintées (L-967).
#   l970, l970liste   l'écran avec Root.PickTabs et Root.Mutations de Clément (L-970), sans puis avec UIListLayout : onglets
#         Lockpick et mutations à leur place, mêmes chances que sur l'écran d'aujourd'hui ; incomplet : repli.
#         Toutes sauf off : titres de colonnes « WITHOUT » / « WITH » écrits dans ColNow et ColAfter (24/12), rendus coupé.
#   off   OddsViewFix et OddsViewFixDev coupés : comme avant (exemples de Clément restés, objets sur les offres de Luck).
# Rouge sur la base 9e9460b8 (pas d'OddsViewFix : arrêt d'emblée) ; mutants : mutants.sh.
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
NAME="banc oddsfix (vue des chances juste : caisse = ses 6 objets, offres de Luck = raretés, sans lignes d'exemple)"
if [ ! -f "$A39/stubs.luau" ]; then
	echo "$NAME : arrêté, faux Roblox du banc a39 introuvable ($A39) : 0 vérification(s), 1 échec(s)"
	exit 1
fi
if ! grep -q 'OddsViewFix = ' "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "  ÉCHEC Features.OddsViewFix absent de $ROOT (vue des chances d'avant le 18/12)"
	echo "$NAME : 1 vérification(s), 1 échec(s)"
	exit 1
fi
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
FILES="shared client/Controllers/UI client/Controllers/RobuxShop client/Controllers/HudController.luau client/Controllers/RobuxShopController.luau"
total=0
failed=0
for v in ${VARIANTES:-on avantp3 off notint l970 l970liste}; do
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

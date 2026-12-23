#!/usr/bin/env bash
# Banc boutiquev38 (L-1008, 23/12) : RobuxShopController sur l'écran v38 de Clément (un modèle par offre, DealsSection), faux Roblox
# d'a39. Sections, modèles et textes relevés dans la place DEV le 23/12 au soir (UI_RobuxShop_v2_F2R, lecture en Edit) ; les images
# sont des noms de banc. Un cas par offre en vente : section, modèle, textes, image, prix lu chez Roblox, produit acheté au clic.
#   v38 ; bouclier (en vente, Ids de banc) ; sansdeals (DealsSection absente) ; sansicone (Template sans Icon) ;
#   v26   la boutique d'aujourd'hui : relevé de toutes ses cartes, égal ligne à ligne à celui du code d'avant (attendu.v26.txt).
#   MUTANT=<n> (mutants.sh). Attentes en littéraux.
#   bash run.sh [racine du dépôt]      PASSES="…" ; VERBOSE=1
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc boutiquev38 (un modèle par offre, DealsSection, boutique v26 inchangée)"
A39="$NOTES/a164-banc/autres-bancs/a39-banc"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
total=0
failed=0
run() { # run <étiquette> <fichier assemblé>
	local label="$1" file="$2" out line c f
	out=$("$LUAU" "$(cygpath -w "$file")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$label] /"
		echo "  $label : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1))
		return
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to" | sed "s/^/[$label] /" | head -40 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $label : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
}
sources() { # sources <racine src> <liste de chemins sous src>
	(cd "$1" && find $2 -name '*.luau' | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}

CFILES="shared client/Controllers/UI client/Controllers/HudController.luau client/Controllers/RobuxShop client/Controllers/RobuxShopController.luau"
for PASS in ${PASSES:-v38 bouclier sansdeals sansicone v26}; do
	OUT="$TMP/bv38.$PASS.luau"
	{
		printf -- '--!nocheck\nBV38_PASS = "%s"\nBV38_MUTANT = %s\nSS_TEXT_SERVICE = {}\n' "$PASS" "${MUTANT:-0}"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$A39/stubs.luau" "$A39/ext29.luau" "$A39/ext38.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 TextService = SS_TEXT_SERVICE,/'
		sources "$SRC" "$CFILES"
		cat "$NOTES/a208-banc/common.luau"
		tr -d '\r' < "$ME/pre.luau"
		cat "$A39/setup.luau"
		if [ "$PASS" = "v26" ]; then
			# écran v26 et modèles de Clément du banc catalogue950 (tout ce qui précède sa section B1)
			tr -d '\r' < "$ME/../catalogue950-banc/tests.boutique.luau" | sed '/^-* B1 gamepass/,$d' | sed 's/^startClient()$/BV38_AVANT()\nstartClient()/'
			tr -d '\r' < "$ME/tests.v26.luau"
		else
			tr -d '\r' < "$ME/tests.luau"
		fi
	} > "$OUT"
	perl "$NOTES/pc3-lot98-bancs/uis/uis.pl" "$OUT" || { echo "  $PASS : uis.pl en échec"; failed=$((failed + 1)); continue; }
	if [ "$PASS" = "v26" ]; then
		# Même scénario sur le code d'avant la v38 : relevé écrit dans attendu.v26.txt (REFAIRE=1, sur le src de fa223840).
		"$LUAU" "$(cygpath -w "$OUT")" 2>&1 | tr -d '\r' > "$TMP/v26.out"
		grep '^SNAP ' "$TMP/v26.out" > "$TMP/v26.snap"
		if [ "${REFAIRE:-}" = "1" ]; then cp "$TMP/v26.snap" "$ME/attendu.v26.txt"; echo "  attendu.v26.txt refait"; exit 0; fi
		n=$(wc -l < "$TMP/v26.snap"); d=$(tr -d '\r' < "$ME/attendu.v26.txt" | diff - "$TMP/v26.snap" | grep -c '^[<>]')
		if [ "$n" -lt 500 ]; then tail -5 "$TMP/v26.out"; d=$((d + 1)); fi
		[ "$d" = "0" ] || { tr -d '\r' < "$ME/attendu.v26.txt" | diff - "$TMP/v26.snap" | head -8 | cut -c1-260; echo "[v26]   ÉCHEC boutique actuelle changée ($d lignes)"; }
		echo "  v26 : $n vérification(s), $d échec(s)"
		total=$((total + n)); failed=$((failed + d))
		continue
	fi
	run "$PASS" "$OUT"
done

echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

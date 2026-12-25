#!/usr/bin/env bash
# Banc coups2212 (Cantin 22/12, lot I) : L-988, coups corps entier et joie sur le coup qui casse (Features.FullBodyHits) ; L-986,
# coup de batte en zone safe vu par les clients (Features.SafeHitInPlace ; la règle du serveur est dans pvp2112).
# Vrais WindowService (serveur), WindowController, ShatterController, HitController, AnimationController, AnimPlayer, BodyHits et
# BatController sur le faux Roblox de la copie a44 du banc a16. Pistes d'animation simulées dans le temps (durées et marqueurs de
# la note de Clément, écrits à la main dans tests.luau).
#   on          tout allumé, réseau de 50 ms par trajet
#   lent        pareil, 150 ms par trajet
#   off         les deux interrupteurs coupés, animations de Clément posées : comme avant
#   vide        allumé, aucune des nouvelles animations ni effet ni son posés : comme avant, sans erreur
#   souffle     « on », avec Features.BatSeenHit (25/12) : le souffle de la batte part au clic et le marqueur ne le rejoue pas
#   mut-<nom>   « on » avec une ligne du vrai code cassée : au moins un échec attendu
#   bash run.sh [racine du dépôt] [scénarios…]   VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
shift || true
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc coups2212 (coups corps entier, joie sur la casse, coup en zone safe sur place)"
if ! grep -q "FullBodyHits = " "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, arbre sans Features.FullBodyHits : 0 vérification(s), 0 échec(s)"
	exit 0
fi
SCENARIOS="${*:-on lent off vide souffle mut-muet mut-confirme mut-qui mut-clics mut-relais mut-serveur mut-prevu mut-pousse}"
A16="$H/../notes/a44-banc/autres-bancs/a16-banc"
FILES="shared server/Services/WindowService.luau server/Services/Heist client/Controllers/WindowController.luau client/Controllers/ShatterController.luau client/Controllers/HitController.luau client/Controllers/BatController.luau"
OUTDIR="$(mktemp -d)"
trap 'rm -rf "$OUTDIR"' EXIT
sources() {
	(cd "$SRC" && find $FILES -name '*.luau' 2>/dev/null | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
total_checks=0
total_fails=0
for name in $SCENARIOS; do
	OUT="$OUTDIR/run.$name.luau"
	{
		echo "SCENARIO = \"$name\""
		cat "$A16/stubs.luau" "$A16/../../ext-carve.luau"
		sources
		printf 'REAL_ANIMATION_CONTROLLER = [==========[\n'
		tr -d '\r' < "$SRC/client/Controllers/AnimationController.luau"
		printf '\n]==========]\n'
		tr -d '\r' < "$H/pre.luau"
		tr -d '\r' < "$A16/tests.luau" | awk '/^-+ démarrage$/ { exit } { print }'
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "([0-9]+) vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; fi
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "scénario $name : arrêté avant la fin (erreur ci-dessus)"
		total_fails=$((total_fails + 1))
		continue
	fi
	c=$(printf '%s' "$line" | grep -oE '[0-9]+ vérification' | grep -oE '[0-9]+')
	f=$(printf '%s' "$line" | grep -oE '[0-9]+ échec' | grep -oE '[0-9]+')
	if [ "${name#mut-}" != "$name" ]; then
		total_checks=$((total_checks + 1))
		if [ "$f" = "0" ] || printf '%s\n' "$out" | grep -q "ÉCHEC erreur"; then
			echo "  ÉCHEC mutant $name : resté vert ou en erreur"
			total_fails=$((total_fails + 1))
		else
			echo "  mutant $name : rouge comme attendu ($f) : $(printf '%s\n' "$out" | grep -E "ÉCHEC" | head -1 | sed -E 's/.*ÉCHEC //')"
		fi
		continue
	fi
	printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true
	echo "  $name : $c contrôles, $f raté(s)"
	total_checks=$((total_checks + c))
	total_fails=$((total_fails + f))
done
echo "$LABEL : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))

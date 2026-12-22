#!/usr/bin/env bash
# Banc armes2212 (L-998, accord de Cantin 22/12) : onze armes jouent leurs propres animations (Features.WeaponOwnAnims) :
# 21 armes × (arrêt, marche) × (coup, attente) → le nom attendu, écrit à la main d'après la note de Clément
# (docs/claude/notes/2026-12-22_animations_armes_contrat.md) ; replis, interrupteur, sons, arrêts sur image ; contrat comparé
# à contrat.txt (les 64 lignes de la note, recopiées telles quelles).
# Vrais Config, HitVariants, BodyHits, ToolIdle, HitController, AnimationController, WindowService… : le monde et les pistes
# simulées du banc coups2212 (pre.luau), un Animate de Roblox réduit à toolnone.
#   on        tout posé
#   dev       DEV v2839 : les *_Full de Hit_Light, Hit_Crowbar et Hit_Sledge pas encore posées
#   partiel   une *_Full, un coup, des attentes absents
#   vide      aucun des 64 noms neufs posé : comme avant
#   coupe     tout posé, WeaponOwnAnims coupé : comme avant
#   mut:<nom>:<scénario>   le scénario avec une ligne du vrai code cassée : au moins un échec attendu
#   bash run.sh [racine du dépôt] [scénarios…]   VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
shift || true
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc armes2212 (animations propres de onze armes)"
if ! grep -q "WeaponOwnAnims = " "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, arbre sans Features.WeaponOwnAnims : 0 vérification(s), 0 échec(s)"
	exit 0
fi
MUTANTS="mut:marche:on mut:arret:on mut:repli:partiel mut:avant:vide mut:coupe:coupe mut:relais:on mut:son:on mut:hitstop:on mut:attcoupe:coupe mut:attrepli:vide mut:attmarche:on mut:attsaut:on mut:attboucle:on mut:attpriorite:on mut:attcorps:on"
SCENARIOS="${*:-on dev partiel vide coupe $MUTANTS}"
A16="$H/../notes/a44-banc/autres-bancs/a16-banc"
FILES="shared server/Services/WindowService.luau server/Services/Heist client/Controllers/WindowController.luau client/Controllers/ShatterController.luau client/Controllers/HitController.luau"
OUTDIR="$(mktemp -d)"
trap 'rm -rf "$OUTDIR"' EXIT
(cd "$SRC" && find $FILES -name '*.luau' 2>/dev/null | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }' > "$OUTDIR/sources"
total_checks=0
total_fails=0
for name in $SCENARIOS; do
	OUT="$OUTDIR/run.luau"
	{
		echo "SCENARIO = \"$name\""
		cat "$A16/stubs.luau" "$A16/../../ext-carve.luau" "$OUTDIR/sources"
		printf 'REAL_ANIMATION_CONTROLLER = [==========[\n'
		tr -d '\r' < "$SRC/client/Controllers/AnimationController.luau"
		printf '\n]==========]\nCONTRAT = [==========[\n'
		tr -d '\r' < "$H/contrat.txt"
		printf '\n]==========]\n'
		tr -d '\r' < "$H/pre.luau"
		tr -d '\r' < "$H/../coups2212-banc/pre.luau"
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
	if [ "${name#mut:}" != "$name" ]; then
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

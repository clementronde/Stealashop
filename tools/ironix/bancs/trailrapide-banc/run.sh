#!/usr/bin/env bash
# Banc trailrapide (Cantin 17/12, L-935 point 27, demande de Clément ; Features.AutoEquipFastestTrail /
# AutoEquipFastestTrailDev) : le trail possédé le plus rapide (Multiplier de Config/Cosmetics) s'équipe tout seul
# (CosmeticService) au chargement du profil et quand un trail plus rapide que celui porté est obtenu (Grant).
# Vrais CosmeticService, Config/Cosmetics, Config/Features, Config/DeepFreeze ; faux DataService, StatsService,
# ToolService, Net, CosmeticFx, Players, LiveFeatures (règle de Shared/LiveFeatures.On : X, ou XDev dans le jeu DEV).
# Passes :
#   on    jeu DEV, interrupteurs du fichier : allumé (achat plus rapide, plus lent, sans trail, chargement, choix à la
#         main, bandeau L-941, fenêtre de 5 s, Grant protégé, aura) ;
#   prod  jeu hors DEV, interrupteurs du fichier : éteint, exactement comme avant ;
#   off   copie de src où AutoEquipFastestTrailDev = false, jeu DEV : éteint, comme avant ;
#   egal  copie où Wind a le multiplicateur de Turbo (5) : égalité, celui porté reste ; sans trail, le premier possédé.
# Rouge sur la base c99e400d (ni interrupteur ni équipement automatique).
#   bash run.sh [racine du dépôt] [passes…]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"
shift || true
PASSES="${*:-on prod off egal}"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
LABEL="banc trailrapide (trail le plus rapide équipé tout seul, L-935 point 27)"
total=0
failed=0
TMP="${KEEP_TMP:-$(mktemp -d)}"; mkdir -p "$TMP"; [ -z "${KEEP_TMP:-}" ] && trap 'rm -rf "$TMP"' EXIT
F="$ROOT/src/shared/Config/Features.luau"
if ! grep -qE "^	AutoEquipFastestTrail = true," "$F" || ! grep -qE "^	AutoEquipFastestTrailDev = true," "$F"; then
	echo "ÉCHEC : interrupteurs AutoEquipFastestTrail = true (alignement du 17/12 tard ; avant : false) / AutoEquipFastestTrailDev = true absents de Config/Features"
	echo "$LABEL : 1 vérification(s), 1 échec(s)"
	exit 1
fi

wrap() { # $1 clé du module, $2 fichier
	echo "MODULES[\"$1\"] = function(script: any, require: any, os: any): any"
	tr -d '\r' < "$2" | sed -e 's/^export type /type /' -e 's/^--!strict$//'
	echo "end"
}
run() { # $1 nom de la passe, $2 fichier assemblé
	local out line c f w
	w="$2"; command -v cygpath >/dev/null 2>&1 && w="$(cygpath -w "$2")"
	out=$("$LUAU" "$w" 2>&1)
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" | head -30 || true; fi
	line=$(printf '%s\n' "$out" | grep -E "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -12
		echo "  $1 : arrêté avant la fin : 0 vérification(s), 1 échec(s)"
		failed=$((failed + 1))
		return
	fi
	c=$(printf '%s' "$line" | grep -oE "[0-9]+ vérification" | grep -oE "[0-9]+")
	f=$(printf '%s' "$line" | grep -oE "[0-9]+ échec" | grep -oE "[0-9]+")
	echo "  $1 : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
}

for pass in $PASSES; do
	SRC="$ROOT/src"
	DEV=true
	case "$pass" in
		prod) DEV=false # alignement du 17/12 tard : jeu non DEV, AutoEquipFastestTrail remis à false (…Dev seul n'allume pas la PROD)
			SRC="$TMP/src-prod"; rm -rf "$SRC"; mkdir -p "$SRC/shared/Config"
			cp "$ROOT/src/shared/Config/Features.luau" "$SRC/shared/Config/Features.luau"
			perl -pi -e 's/^(\t)AutoEquipFastestTrail = true,/${1}AutoEquipFastestTrail = false,/' "$SRC/shared/Config/Features.luau"
			grep -qE "^	AutoEquipFastestTrail = false," "$SRC/shared/Config/Features.luau" || { echo "  prod : ÉCHEC, AutoEquipFastestTrail introuvable"; failed=$((failed + 1)); continue; }
			;;
		off)
			SRC="$TMP/src-off"; rm -rf "$SRC"; mkdir -p "$SRC/shared/Config"
			cp "$ROOT/src/shared/Config/Features.luau" "$SRC/shared/Config/Features.luau"
			perl -pi -e 's/^(\t)AutoEquipFastestTrail(Dev)? = true,/${1}AutoEquipFastestTrail${2} = false,/' "$SRC/shared/Config/Features.luau"
			[ "$(grep -cE "^	AutoEquipFastestTrail(Dev)? = false," "$SRC/shared/Config/Features.luau")" = "2" ] || { echo "  off : ÉCHEC, AutoEquipFastestTrailDev introuvable"; failed=$((failed + 1)); continue; }
			;;
		egal)
			SRC="$TMP/src-egal"; rm -rf "$SRC"; mkdir -p "$SRC/shared/Config"
			cp "$ROOT/src/shared/Config/Cosmetics.luau" "$SRC/shared/Config/Cosmetics.luau"
			perl -pi -e 's/(\{ Id = "Wind", Kind = "Trail",.*?Multiplier = )3,/${1}5,/' "$SRC/shared/Config/Cosmetics.luau"
			grep -qE '\{ Id = "Wind", Kind = "Trail",.*Multiplier = 5,' "$SRC/shared/Config/Cosmetics.luau" || { echo "  egal : ÉCHEC, Wind introuvable"; failed=$((failed + 1)); continue; }
			;;
	esac
	pick() { # fichier de la copie de la passe s'il y est, sinon celui du dépôt
		if [ -f "$SRC/$1" ]; then echo "$SRC/$1"; else echo "$ROOT/src/$1"; fi
	}
	OUT="$TMP/trailrapide.$pass.luau"
	{
		printf -- '--!nocheck\nPASS = "%s"\nIS_DEV = %s\n' "$pass" "$DEV"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		echo "MODULES = {}"
		wrap "shared/Config/DeepFreeze" "$(pick shared/Config/DeepFreeze.luau)"
		wrap "shared/Config/Features" "$(pick shared/Config/Features.luau)"
		wrap "shared/Config/Cosmetics" "$(pick shared/Config/Cosmetics.luau)"
		wrap "server/Services/CosmeticService" "$(pick server/Services/CosmeticService.luau)"
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	run "$pass" "$OUT"
done

echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

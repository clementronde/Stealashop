#!/usr/bin/env bash
# Banc hud1612 (16/12, lot G : L-929 point 2, L-935 points 10, 11, 15, 17, 18 ; Features.HudFixes1612 / HudFixes1612Dev).
# Parties (chacune : allumé, coupé ; vrais contrôleurs sur les faux Roblox des bancs voisins) :
#   pastilles  EventPillsController : les bonus de BottomRow (HudMenuController.BonusList) en pastilles, sans ruban
#   gain       GainController : réclamation hors ligne sans gros « +$X » ni case qui vole ; petit « +$X » qui monte de la plaque
#   bulle      BubbleController : plus de liseré jaune sur une bulle payante (modèle de Clément et repli)
#   reglages   SettingsController : un tic par cran pendant le glissement d'un curseur
#   rythme     TreadmillRhythmController : le tic à chaque gain affiché, aussi sans bulle
# Les attentes sont des littéraux. Usage : bash run.sh [racine du dépôt]   VERBOSE=1
set -u
H="$(cd "$(dirname "$0")" && pwd)"
N="$H/../notes"
ROOT="${1:-}"
[ -z "$ROOT" ] && ROOT="$(cd "$H/../../../.." && pwd)"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
TMP="$(mktemp -d)"
trap 'rm -rf "${TMP:?}"' EXIT
total=0
failed=0
win() { if command -v cygpath >/dev/null 2>&1; then cygpath -w "$1"; else printf '%s' "$1"; fi; }
sources() { # sources <racine src> <fichiers ou dossiers…>
	local root="$1"; shift
	(cd "$root" && find "$@" -name '*.luau' | sort) | awk -v root="$root" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
count() { # count <nom> <sortie>
	local name="$1" out="$2" line c f
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|rror|attempt to" | head -40 || true; fi
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -20
		echo "  $name : arrêté avant la fin"
		failed=$((failed + 1))
		return
	fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $name : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
}
# Copie du code où les interrupteurs `names` valent $2 (true/false) ; affiche le dossier src.
copy_with() { # copy_with <dossier> <valeur> <interrupteurs…>
	local d="$1" v="$2"; shift 2
	cp -r "$SRC" "$d"
	for n in "$@"; do
		perl -pi -e "s/^(\\t)($n) = (true|false),/\${1}\${2} = $v,/" "$d/shared/Config/Features.luau"
		[ "$(grep -cE "^	$n = $v," "$d/shared/Config/Features.luau")" = "1" ] || { echo "interrupteur $n pas posé"; return 1; }
	done
}

# --- pastilles -------------------------------------------------------------------------------------------------
OUT="$TMP/pills.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	for f in shared/Config/AdminAbuse.luau shared/Config/LiveEvents.luau shared/Config/DeepFreeze.luau shared/Config/HudFixes1612.luau client/Controllers/EventPillsController.luau; do
		printf 'SOURCES["src/%s"] = [==========[\n' "$f"
		tr -d '\r' < "$SRC/$f"
		printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/pills-base.luau"
	tr -d '\r' < "$H/pills-tests.luau"
} > "$OUT"
count "pastilles" "$("$LUAU" "$(win "$OUT")" 2>&1)"

for part in gain bulle reglages rythme; do
	[ -f "$H/part-$part.sh" ] && . "$H/part-$part.sh"
done
echo "banc hud1612 (HUD et petits retours, lot G) : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

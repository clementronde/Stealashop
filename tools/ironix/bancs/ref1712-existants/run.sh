#!/usr/bin/env bash
# Banc ref1712-existants (lot REF-1712, D4 et D5) : les bancs existants de l'ouverture v22b, du crochetage et de la pub de
# chargement rejoués tels quels sur la configuration du DEV de référence (ref1712-commun/config.sh : UnboxCamera et
# UnboxCameraDev à false, anciennes ouvertures E2 et offres D2 coupées), dans un dépôt factice (src = la copie, plus les
# fichiers hors src que ces bancs lisent). Aucun banc n'est modifié.
#   vue dev  : cinemav22 (copie conforme et films), v22partout (caisse, colis offerts, roue), v22fixes, v22hote, t2tuto,
#              crochetarbre (rayon, niveaux 0, 1, 5, tuto), carrynotlost (inventaire plein), roll (notes) ;
#   vue prod : l911 (pub de chargement et pub du tapis ; ses passes posent elles-mêmes PreRollWait).
#   bash run.sh [racine du dépôt] [bancs…]      VERBOSE=1 : sortie complète de chaque banc
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"
shift || true
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="${NOTES_BANCS:-$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
LABEL="banc ref1712-existants (bancs de la v22b, du crochetage et de la pub de chargement sur le DEV de référence)"
B="$ME/.."
BANCS="${*:-cinemav22 v22partout v22fixes v22hote t2tuto crochetarbre carrynotlost roll l911}"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
depot() { # $1 vue : dépôt factice $TMP/depot-<vue>
	local R="$TMP/depot-$1" p
	[ -d "$R" ] && return 0
	mkdir -p "$R"
	bash "$B/ref1712-commun/config.sh" "$ROOT/src" "$R/src" "$1" || return 1
	for p in tools/clement/colis_ouverture_v22_demo.luau tools/ironix/sortie-v1-candidate.changements.tsv tools/ironix/commun; do
		if [ -e "$ROOT/$p" ]; then mkdir -p "$R/$(dirname "$p")" && cp -r "$ROOT/$p" "$R/$p"; fi
	done
}
total=0
failed=0
for b in $BANCS; do
	case "$b" in
	roll) script="$NOTES/roll-banc/run.sh"; vue=dev ;;
	l911) script="$B/l911-banc/run.sh"; vue=prod ;;
	*) script="$B/$b-banc/run.sh"; vue=dev ;;
	esac
	[ -f "$script" ] || { echo "  $b : script introuvable ($script) : 0 vérification(s), 1 échec(s)"; failed=$((failed + 1)); continue; }
	depot "$vue" || { echo "  $b : copie $vue impossible"; failed=$((failed + 1)); continue; }
	out=$(bash "$script" "$TMP/depot-$vue" 2>&1); code=$?
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC" | grep -v "WARN\]" | sed "s/^/[$b] /" | head -20 || true; fi
	line=$(printf '%s\n' "$out" | grep -E "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	c=$(printf '%s' "$line" | grep -oE "[0-9]+ vérification" | grep -oE "[0-9]+" | tail -1)
	f=$(printf '%s' "$line" | grep -oE "[0-9]+ échec" | grep -oE "[0-9]+" | tail -1)
	if [ -z "$line" ] || [ -z "$c" ] || [ "$c" -eq 0 ]; then
		printf '%s\n' "$out" | tail -8 | sed "s/^/[$b] /"
		echo "  $b ($vue) : aucune ligne de bilan, code $code : 0 vérification(s), 1 échec(s)"
		failed=$((failed + 1))
		continue
	fi
	[ "$code" -ne 0 ] && [ "$f" -eq 0 ] && f=1
	echo "  $b (vue $vue) : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

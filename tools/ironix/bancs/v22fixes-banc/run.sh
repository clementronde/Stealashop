#!/usr/bin/env bash
# Banc v22fixes (L-932 et L-935 point 1, Clément 16/12 : corrections fonctionnelles de l'ouverture des colis ; chantier de
# fidélité, lot A, passe A0, F-006 : reprises seules de la branche UnboxV22Fixes ; Features.UnboxV22Fixes / UnboxV22FixesDev ;
# Config/Lockpick.OnOpen.V22Fixes). Passes :
#   regle-on, regle-prodon, regle-prod, regle-off  (tests.regle.luau, faux arbre du banc crochetage) : vrais Config/Lockpick, Features,
#        Shared/Lockpick, UnboxPlan et server/Services/Reveal/OpenPick : (a) zone entre 30 et 60 % du tour, (d) départ de
#        l'aiguille, (e) série continuée après un raté, (h) plafond du serveur ; on = jeu DEV, prodon = jeu hors DEV (allumés),
#        prod = jeu hors DEV où UnboxV22Fixes = false, off = les deux à false (éteints). La durée réelle du film « Grosse » qui fixe le
#        plafond est mesurée par le banc cinemav22 (passe on, section plafond).
#   client  (LockpickController lu) : "Retry" traité comme un test suivant, rouge, son et secousse du raté.
# Rouge sur la base 4acf9248 / 56870949 (ni V22Fixes, ni Skip, ni Retry).
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="${NOTES_BANCS:-$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
CROCHET="$NOTES/crochetage-banc"
total=0
failed=0
TMP="${KEEP_TMP:-$(mktemp -d)}"; mkdir -p "$TMP"; [ -z "${KEEP_TMP:-}" ] && trap 'rm -rf "$TMP"' EXIT

wrap() { # $1 clé du module, $2 fichier
	echo "MODULES[\"$1\"] = function(script: any, require: any): any"
	tr -d '\r' < "$2" | sed -e 's/^export type /type /' -e 's/^--!strict$//'
	echo "end"
}
sources() { # $1 racine src, $2 liste de fichiers et de dossiers
	(cd "$1" && find $2 -name '*.luau' 2>/dev/null | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
# LockpickSnap (Cantin 21/12 : borne de l'heure d'appui 0,7 s) coupé dans ce banc, qui attend 0,3 s ; allumé : crochetsnap-banc.
AVANT="$TMP/src-avant"
cp -r "$ROOT/src" "$AVANT"
perl -pi -e 's/^(\t)LockpickSnap(Dev)? = true,/${1}LockpickSnap${2} = false,/' "$AVANT/shared/Config/Features.luau"
# 22/12 : UnboxV22Fixes vaut true partout (Cantin 17/12, f0cd3ef2) : copie où X = false (passe prod), puis où les deux = false (off).
PRODCOUPE="$TMP/src-prod"
cp -r "$AVANT" "$PRODCOUPE"
perl -pi -e 's/^(\t)UnboxV22Fixes = true,/${1}UnboxV22Fixes = false,/' "$PRODCOUPE/shared/Config/Features.luau"
grep -q "^	UnboxV22Fixes = false," "$PRODCOUPE/shared/Config/Features.luau" || echo "  (copie coupée : UnboxV22Fixes introuvable)"
COUPE="$TMP/src-off"
cp -r "$PRODCOUPE" "$COUPE"
perl -pi -e 's/^(\t)UnboxV22FixesDev = true,/${1}UnboxV22FixesDev = false,/' "$COUPE/shared/Config/Features.luau"
grep -q "^	UnboxV22FixesDev = false," "$COUPE/shared/Config/Features.luau" || echo "  (copie coupée : UnboxV22FixesDev introuvable)"

run() { # $1 nom de la passe, $2 fichier assemblé, $3 motif de la ligne de résumé
	local out line c f
	out=$("$LUAU" "$(cygpath -w "$2")" 2>&1)
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" | head -30 || true; fi
	line=$(printf '%s\n' "$out" | grep -E "$3" | tail -1)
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

for pass in regle-on regle-prodon regle-prod regle-off; do
	mode="${pass#regle-}"
	SRC="$AVANT"
	[ "$mode" = off ] && SRC="$COUPE"
	[ "$mode" = prod ] && SRC="$PRODCOUPE"
	OUT="$TMP/$pass.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "local VERBOSE = true"; else echo "local VERBOSE = false"; fi
		cat "$CROCHET/prelude.luau"
		for module in DeepFreeze Features LiveFeatures Lockpick Unbox Rarities Reveal ShelfOpen; do
			wrap "Config/$module" "$SRC/shared/Config/$module.luau"
		done
		wrap Lockpick "$SRC/shared/Lockpick.luau"
		wrap UnboxPlan "$SRC/shared/UnboxPlan.luau"
		wrap ZoneLuckScale "$SRC/shared/ZoneLuckScale.luau"
		wrap "Net/Definitions" "$SRC/shared/Net/Definitions.luau"
		wrap "Net/Validate" "$SRC/shared/Net/Validate.luau"
		wrap OpenPick "$SRC/server/Services/Reveal/OpenPick.luau"
		echo "V22_MODE = \"$mode\""
		# Plafonds d'avant (UnboxPlan.serverMaxSeconds de 967e44a4, relevés sur la base) : Common Small, Common Large, Secret Large.
		echo "H_SMALL, H_LARGE, H_SECRET = 29.740354491893537, 31.740354491893537, 46.67735449189353"
		tr -d '\r' < "$H/tests.regle.luau"
	} > "$OUT"
	run "$pass" "$OUT" "^banc v22fixes $mode : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$"
done

# Client : LockpickController lu (le faux Roblox du crochetage n'a pas d'écran) : "Retry" traité comme un test suivant.
OUT="$TMP/client.luau"
{
	echo "local VERBOSE = false"
	cat "$CROCHET/prelude.luau"
	printf 'SRC = [==========[\n'
	tr -d '\r' < "$ROOT/src/client/Controllers/LockpickController.luau"
	printf '\n]==========]\n'
	tr -d '\r' < "$H/tests.client.luau"
} > "$OUT"
run client "$OUT" "^banc v22fixes client : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$"

echo "banc v22fixes (corrections de l'ouverture L-932 / L-935, A0 : zone 30-60 %, départ, série continuée, plafond) : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

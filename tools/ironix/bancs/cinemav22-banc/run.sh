#!/usr/bin/env bash
# Banc cinemav22 (L-912, décision de Cantin du 15/12 : « copie conforme » de la démo v22b de Clément ;
# Features.UnboxCinemaV22 / UnboxCinemaV22Dev ; ShelfOpen/CinemaV22, ShelfOpen/CinemaV22Scene, RevealController.beginV22).
#   comparaison  compare.pl : le module redonne le fichier de Clément caractère pour caractère une fois ses blocs
#                « ADAPT L-912 » défaits ; rouge pour toute autre différence (auto-contrôle par valeurs changées) ;
#   on           tests.luau sur le faux Roblox d'a53 : interrupteur du DEV allumé, trois films (Commun, Or, Grosse) joués
#                jusqu'au bout avec un vrai résultat de serveur, réussites du crochetage sous la LUCK, rien ne reste ;
#   off          copie de src, UnboxCinemaV22Dev = false : éteint dans le DEV, l'ouverture d'aujourd'hui ;
#   prod         fichier réel, jeu hors DEV : éteint.
# Rouge sur la base 1afcd321 (module absent).
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
B53="$NOTES/a150-banc/autres-bancs/a53-banc"
total=0
failed=0
add() {
	local l
	l=$(printf '%s\n' "$1" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$l" ]; then
		failed=$((failed + 1))
		return
	fi
	total=$((total + $(printf '%s' "$l" | sed -E 's/^([0-9]+) vérif.*/\1/')))
	failed=$((failed + $(printf '%s' "$l" | sed -E 's/.*, ([0-9]+) échec.*/\1/')))
}
TMP="${KEEP_TMP:-$(mktemp -d)}"; mkdir -p "$TMP"; [ -z "${KEEP_TMP:-}" ] && trap 'rm -rf "$TMP"' EXIT

# 1. Comparaison ligne à ligne.
DEMO="$ROOT/tools/clement/colis_ouverture_v22_demo.luau"
MOD="$ROOT/src/client/Controllers/ShelfOpen/CinemaV22.luau"
if [ -f "$MOD" ] && [ -f "$DEMO" ]; then
	out=$(perl "$H/compare.pl" "$DEMO" "$MOD" 2>&1)
else
	out="banc cinemav22 comparaison : module ou démo absent : 0 vérification(s), 1 échec(s)"
fi
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|retrouvées" || true; fi
line=$(printf '%s\n' "$out" | grep -E "vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
echo "  ${line:-banc cinemav22 comparaison : arrêté avant la fin : 0 vérification(s), 1 échec(s)}"
add "${line:-x}"

# 2. Fonctionnement : on (src tel quel, jeu DEV), off (copie, UnboxCinemaV22Dev = false, jeu DEV), prod (src tel quel).
for pass in on off prod; do
	COPY="$TMP/src-$pass"
	rm -rf "$COPY"; cp -r "$ROOT/src" "$COPY"
	F="$COPY/shared/Config/Features.luau"
	if [ "$pass" = "off" ]; then
		perl -pi -e 's/^(\t)UnboxCinemaV22Dev = true,/${1}UnboxCinemaV22Dev = false,/' "$F"
		if ! grep -q "^	UnboxCinemaV22Dev = false," "$F"; then echo "  off : UnboxCinemaV22Dev introuvable : 0 vérification(s), 1 échec(s)"; failed=$((failed + 1)); continue; fi
	fi
	OUT="$TMP/cinemav22-$pass.luau"
	{
		printf -- '--!nocheck\nCV_PASS = "%s"\n' "$pass"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		tr -d '\r' < "$B53/stubs.luau"
		(cd "$COPY" && find shared client/Controllers/ShelfOpen client/Controllers/RevealController.luau -name '*.luau' | sort) | while read -r f; do
			printf 'SOURCES["%s"] = [==========[\n' "$f"
			tr -d '\r' < "$COPY/$f"
			printf '\n]==========]\n'
		done
		if [ "$pass" != "prod" ]; then
			# Jeu DEV (Config/ProductIds.IsDev) : le reste du module tel quel.
			echo 'SOURCES["shared/Config/ProductIds.luau"] = "return { IsDev = true, IsTest = false, PurchasesDisabled = true }"'
		fi
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error|Error|attempt" | head -30 || true; fi
	line=$(printf '%s\n' "$out" | grep -E "^banc cinemav22 $pass : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -15
		line="banc cinemav22 $pass : arrêté avant la fin : 0 vérification(s), 1 échec(s)"
	fi
	echo "  $line"
	add "$line"
done
echo "banc cinemav22 : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

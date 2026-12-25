#!/usr/bin/env bash
# Banc hautlibre (Cantin 24/12, Features.TopNoOverlap) : en haut de l'écran, jamais deux cartes l'une sur l'autre. Son cas : « je
# ramène un item et ça se chevauche avec la proposition d'acheter des trucs ». Vrais UiFeelController, Escape/SecuredBanner,
# UnlockBannerController, AnnounceController, ZoneBannerController, UI/TopSpace, UI/TopSlot, UI/OfferGate, Net, sur le faux Roblox
# de bandeau2212 (vraies positions à l'écran). Places et tailles relevées dans la place DEV le 24/12, à 844 × 390 et 1920 × 1080.
#   on      les deux cartes comparées à chaque image ; coupe : interrupteur coupé, le chevauchement d'avant est bien là
#   bash run.sh [racine du dépôt] [on-pc on-tel coupe-pc coupe-tel]   VERBOSE=1 ; MUTANT=<nom> ; mutants joués à la fin (MUTANTS=0 : sans)
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASEDIR="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASEDIR="$(cygpath -u "$BASEDIR")"
	for d in "$BASEDIR"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && { NOTES="$d"; break; }; done
fi
ROOT="${1:-$(git -C "$ME" rev-parse --show-toplevel)}"; ROOT="${ROOT%/src}"; shift || true
PARTS="${*:-on-pc on-tel coupe-pc coupe-tel}"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc hautlibre (haut de l'écran)"
B60="${NOTES:-}/a62-banc/autres-bancs/a60-banc"; A75="${NOTES:-}/a85-banc/autres-bancs/a75-banc"
if [ ! -f "$B60/stubs.luau" ]; then echo "$LABEL : faux Roblox introuvable : 0 vérification(s), 1 échec(s)"; exit 1; fi
if [ ! -f "$ROOT/src/client/Controllers/UI/TopSpace.luau" ]; then echo "$LABEL : SAUTÉ (arbre d'avant TopSpace), 0 vérification(s), 0 échec(s)"; exit 0; fi
TMP="$(mktemp -d)"; trap 'rm -rf "${TMP:?}"' EXIT
C=client/Controllers
FILES="shared $C/UI $C/Escape $C/HudController.luau $C/GainController.luau $C/UiFeelController.luau $C/NotifyController.luau $C/UnlockBannerController.luau $C/AnnounceController.luau $C/ZoneBannerController.luau $C/TutorialV4Controller.luau"
sources() {
	(cd "$1" && find $FILES -name '*.luau' 2>/dev/null | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
joue() { # <mode> <mutant ou vide> ; écrit la sortie
	local copy="$TMP/src-$1-${2:-rien}"
	mkdir -p "$copy"; (cd "$ROOT/src" && cp -r --parents $FILES "$copy" 2>/dev/null)
	[ "${1%-*}" = coupe ] && perl -pi -e 's/^(\tTopNoOverlap = )true,/${1}false,/' "$copy/shared/Config/Features.luau"
	if [ -n "$2" ]; then perl "$ME/mutant.pl" "$2" "$copy" || { echo "pas posé"; return; }; fi
	{
		echo "MODE = \"${1%-*}\" SIZE = \"${1#*-}\""; [ "${VERBOSE:-}" = 1 ] && echo "VERBOSE = true"
		cat "$B60/stubs.luau" "$B60/ext-motion.luau" "$B60/ext-a60.luau" "$A75/ext-a75.luau"
		tr -d '\r' < "$ME/../bandeau2212-banc/pre.luau"; tr -d '\r' < "$ME/../ecransvol-banc/pre.luau"; tr -d "\r" < "$ME/pre.luau"
		sources "$copy"
		cat "$B60/setup.luau" "$B60/setup-a60.luau" "$A75/setup-a75.luau"; tr -d '\r' < "$ME/tests.luau"
	} > "$copy.luau"
	timeout 300 "$LUAU" "$(cygpath -w "$copy.luau")" 2>&1
}
total=0; failed=0
for part in $PARTS; do
	out="$(joue "$part" "${MUTANT:-}")"
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -15; echo "  $part : arrêté avant la fin"; failed=$((failed + 1)); continue; fi
	if [ "${VERBOSE:-}" = 1 ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to" | head -40; fi
	c=${line%% *}; f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $part : $c contrôles, $f raté(s)"; total=$((total + c)); failed=$((failed + f))
done
if [ "${MUTANTS:-1}" = 1 ] && [ -z "${MUTANT:-}" ]; then
	for nom in $(perl "$ME/mutant.pl" liste); do (joue on-pc "$nom" > "$TMP/m-$nom.txt") & done
	wait
	for nom in $(perl "$ME/mutant.pl" liste); do
		total=$((total + 1))
		if grep -q "ÉCHEC" "$TMP/m-$nom.txt" && grep -qE "vérification\(s\), [0-9]+ échec" "$TMP/m-$nom.txt"; then
			echo "  mutant $nom : vu ($(grep -m1 ÉCHEC "$TMP/m-$nom.txt" | sed 's/ *ÉCHEC *//' | cut -c1-110))"
		else echo "  ÉCHEC mutant $nom : pas vu, arrêté ou pas posé"; failed=$((failed + 1)); fi
	done
fi
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

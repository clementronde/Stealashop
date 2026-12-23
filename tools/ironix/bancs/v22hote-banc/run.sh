#!/usr/bin/env bash
# Banc v22hote (chantier de fidélité du 16/12, lot A, passe A1 : F-002, F-011, F-013 ; Features.CinemaV22AisleFix /
# CinemaV22AisleFixDev, RevealHostFix1612 / RevealHostFix1612Dev). Vrais ShelfOpen/CinemaV22 (copie de la démo v22b),
# ShelfOpen/CinemaV22Scene, Reveal/HideShelves et UI/LocalHide sur le faux Roblox d'a53 (comme le banc cinemav22) ;
# RevealController lu comme du texte. Passes :
#   on   src tel quel, jeu DEV : (F-002) allée de 5 studs et un meuble en face : le film joue jusqu'au bout, le meuble caché
#        pendant le film puis rendu ; (F-011) fin du film : le film ne rend que le champ de vision (un seul écrivain de la
#        place de la caméra : RevealController.v22Land) ; (F-013) UI/LocalHide : compteur, re-masquage, valeur remise ;
#   off  copie de src, CinemaV22AisleFixDev et RevealHostFix1612Dev = false : comme avant (film arrêté par l'assert de la
#        démo devant le meuble, caméra remise par le film).
# Rouge sur la base 4acf9248 / 56870949 (film arrêté « Obstacle dans l'allée », UI/LocalHide absent).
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
B53="$NOTES/a150-banc/autres-bancs/a53-banc"
total=0
failed=0
# Interrupteurs du lot A (A1, A2, A3) coupés dans la passe off.
SWITCHES="CinemaV22AisleFix RevealHostFix1612 UnboxBoxScaleFloor RevealDeviceLevel UnboxV22Answers1612 CinemaV22PlayerSettings UnboxSoundScale"
TMP="${KEEP_TMP:-$(mktemp -d)}"; mkdir -p "$TMP"; [ -z "${KEEP_TMP:-}" ] && trap 'rm -rf "$TMP"' EXIT
for pass in on off; do
	COPY="$TMP/src-$pass"
	rm -rf "$COPY"; cp -r "$ROOT/src" "$COPY"
	F="$COPY/shared/Config/Features.luau"
	if [ "$pass" = "off" ]; then
		for sw in $SWITCHES; do
			# 23/12 : X aussi, allumé dans le fichier depuis le 17/12 (f0cd3ef2, « plus aucune différence entre dev et prod »).
			perl -pi -e "s/^(\\t)(${sw}|${sw}Dev) = true,/\${1}\${2} = false,/" "$F"
			[ "$(grep -cE "^	(${sw}|${sw}Dev) = false," "$F")" = "2" ] || { echo "  ÉCHEC off : ${sw} pas coupé dans la copie"; failed=$((failed + 1)); }
		done
	fi
	OUT="$TMP/v22hote-$pass.luau"
	{
		printf -- '--!nocheck\nHOTE_PASS = "%s"\n' "$pass"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		tr -d '\r' < "$B53/stubs.luau"
		(cd "$COPY" && find shared client/Controllers/ShelfOpen client/Controllers/Reveal/HideShelves.luau client/Controllers/Reveal/Unbox.luau client/Controllers/UI/LocalHide.luau client/Controllers/RevealController.luau -name '*.luau' 2>/dev/null | sort) | while read -r f; do
			printf 'SOURCES["%s"] = [==========[\n' "$f"
			tr -d '\r' < "$COPY/$f"
			printf '\n]==========]\n'
		done
		echo 'SOURCES["shared/Config/ProductIds.luau"] = "return { IsDev = true, IsTest = false, PurchasesDisabled = true }"'
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error|Error|attempt" | head -30 || true; fi
	line=$(printf '%s\n' "$out" | grep -E "^banc v22hote $pass : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -15
		line="banc v22hote $pass : arrêté avant la fin : 0 vérification(s), 1 échec(s)"
	fi
	echo "  $line"
	c=$(printf '%s' "$line" | grep -oE "[0-9]+ vérification" | grep -oE "[0-9]+")
	f=$(printf '%s' "$line" | grep -oE "[0-9]+ échec" | grep -oE "[0-9]+")
	total=$((total + c)); failed=$((failed + f))
done
echo "banc v22hote (lot A, A1 et A2 : film dans tout magasin, caméra rendue par un seul système, masquage local à compteur, caisse de zone, flash de mutation, plancher BoxScale, appareil figé, volume SFX du film, hauteur des sons) : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

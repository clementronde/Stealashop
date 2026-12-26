#!/usr/bin/env bash
# Banc barrezone9 (L-1005, Clément 24/12 ; Features.ZoneGoalV9) : barre vers la zone suivante, version 2. Vrais GainController,
# TreadmillRhythmController, TreadmillGoalController, ZoneGoalFx, HudController, TopSpace, ChaseController… sur le faux Roblox et les
# écrans du banc hautecran ; 60 images par seconde ; modèle v9 refait d'après la note (pas encore posé). Attendus en littéraux :
# docs/claude/notes/2026-12-24_barre_zone_code.md.
#   vol-pc vol-tel        les « + » : temps, courbes, départ, 5 par seconde, sommes exactes, compteur et barre ensemble
#   zones-pc zones-tel    les douze zones : couleurs, textes, fête, étoiles, zone d'après, tout ouvert
#   limites-pc limites-tel  descente (saut ; TreadmillMoveExit ; consignes d'après le tuto), RUN!, HUD recopié, deux zones d'un coup,
#                         vitesse déjà acquise, renaissance, effets réduits, interrupteur coupé en route, modèle incomplet
#   paires-pc paires-tel  les 220 suites de deux cartes du banc hautecran (RUN!, annonce, entrée de zone, fourgon, alerte de vol…), avec cette
#                         barre, ses « + » en vol et ses fêtes : jamais l'un sur l'autre
#   rythme-tel            la cadence du tapis, les foulées et le tic : IDENTIQUES barre allumée et coupée
#   coupe-pc coupe-tel    interrupteur coupé (modèle v9 et v8), ou modèle v8 : toutes les propriétés des écrans, image par image, IDENTIQUES à
#                         la version d'avant (commit BASE) ; sautée, et dite, si ce commit n'est pas dans le dépôt
#   bash run.sh [racine du dépôt] [parties…]   VERBOSE=1 ; MUTANT=<nom> ; mutants : mutants.sh
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASEDIR="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASEDIR="$(cygpath -u "$BASEDIR")"
	for d in "$BASEDIR"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && { NOTES="$d"; break; }; done
fi
ROOT="${1:-$(git -C "$ME" rev-parse --show-toplevel)}"; ROOT="${ROOT%/src}"; shift || true
PARTS="${*:-vol-pc vol-tel zones-pc zones-tel limites-pc limites-tel paires-pc paires-tel rythme-tel coupe-pc coupe-tel}"
BASE="${BASE:-2471646c}"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc barrezone9 (barre de zone, version 2)"
B60="${NOTES:-}/a62-banc/autres-bancs/a60-banc"; A75="${NOTES:-}/a85-banc/autres-bancs/a75-banc"
if [ ! -f "$B60/stubs.luau" ]; then echo "$LABEL : faux Roblox introuvable : 0 vérification(s), 1 échec(s)"; exit 1; fi
if ! grep -q "ZoneGoalV9 = " "$ROOT/src/shared/Config/Features.luau"; then echo "$LABEL : SAUTÉ (arbre d'avant ZoneGoalV9), 0 vérification(s), 0 échec(s)"; exit 0; fi
TMP="$(mktemp -d)"; trap 'rm -rf "${TMP:?}"' EXIT
C=client/Controllers
FILES="shared $C/UI $C/Escape $C/EventTop"
for n in Hud Gain UiFeel Notify Chase ChaseFeel UnlockBanner Announce AdminAnnouncement ZoneBanner EventTop TreadmillGoal TreadmillRhythm Wanted TheftAlert EventBanner; do FILES="$FILES $C/${n}Controller.luau"; done
sources() {
	(cd "$1" && find $FILES -name '*.luau' 2>/dev/null | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
copie() { # <src> <dossier> <on|off> : ZoneGoalV9 ; le reste comme au DEV pour ces écrans, les douze zones allumées
	mkdir -p "$2"; (cd "$1" && cp -r --parents $FILES "$2" 2>/dev/null)
	local v=true; [ "$3" = off ] && v=false
	perl -pi -e "s/^(\\tZoneGoalV9 = )(?:true|false),/\${1}$v,/; s/^(\\tZoneGoalV9Dev = )(?:true|false),/\${1}$v,/; s/^(\\t(?:TopBannerOrder|WantedFade|EventTop|WantedList|Zone7|Zone8|Zone9|Zone10|Zone11|Zone12) = )false,/\${1}true,/; s/^(\\t(?:EventDisplay|RobbedOneDisplay)(?:Dev)? = )true,/\${1}false,/" "$2/shared/Config/Features.luau" # L-1050 (25/12) coupé : bancs hautecran (partage) et braquee2512
}
programme() { # <src> <mode> <taille> <modèle>
	echo "MODE = \"$2\" SIZE = \"$3\" MODEL = \"$4\" OLD = false"; [ "${VERBOSE:-}" = 1 ] && echo "VERBOSE = true"
	cat "$B60/stubs.luau" "$B60/ext-motion.luau" "$B60/ext-a60.luau" "$A75/ext-a75.luau"
	for f in bandeau2212 ecransvol hautlibre hautecran; do tr -d '\r' < "$ME/../$f-banc/pre.luau"; done; tr -d '\r' < "$ME/pre.luau"
	sources "$1"
	echo "function ECRAN()"; tr -d '\r' < "$ME/../eventtop-banc/ecran.luau"; echo "end"
	cat "$B60/setup.luau" "$B60/setup-a60.luau" "$A75/setup-a75.luau"
	tr -d '\r' < "$ME/../hautecran-banc/scene.luau"; tr -d '\r' < "$ME/scene.luau"
	if [ "$2" = paires ]; then tr -d '\r' < "$ME/paires.luau"; tr -d '\r' < "$ME/../hautecran-banc/tests.luau"; else tr -d '\r' < "$ME/tests.luau"; fi
}
lancer() { # <src> <mode> <taille> <modèle> <sortie>
	programme "$1" "$2" "$3" "$4" > "$5.luau"
	timeout 900 "$LUAU" "$(cygpath -w "$5.luau")" > "$5.txt" 2>&1
}
traces() { # <partie> <nom> <avant> <après> <images au moins>
	local n; n=$(grep -c '^T ' "$3")
	if [ "$n" -ge "$5" ] && cmp -s <(grep '^T ' "$3") <(grep '^T ' "$4"); then echo "  ok   $2 : $n images identiques"; echo 1 >> "$TMP/$1.ok"
	else diff <(grep '^T ' "$3") <(grep '^T ' "$4") | cut -c1-300 | head -4; grep -hE "ERREUR|luau:[0-9]+:" "$3" "$4" | cut -c1-300 | head -4; echo "  ÉCHEC $2 : $n images, différentes"; echo 1 >> "$TMP/$1.ko"; fi
}
compte() { local ok=0 ko=0; [ -f "$TMP/$1.ok" ] && ok=$(wc -l < "$TMP/$1.ok"); [ -f "$TMP/$1.ko" ] && ko=$(wc -l < "$TMP/$1.ko"); echo "$((ok + ko)) vérification(s), $((ko)) échec(s)"; }
partie() { # <partie> ; écrit TMP/<partie>.txt
	local mode="${1%-*}" taille="${1#*-}" copy="$TMP/src-$1"
	copie "$ROOT/src" "$copy" on
	if [ -n "${MUTANT:-}" ]; then perl "$ME/mutant.pl" "$MUTANT" "$copy" || { echo "mutant pas posé" > "$TMP/$1.txt"; return; }; fi
	if [ "$mode" = paires ]; then perl -pi -e 's/^(\t(?:TutoAfterGuide|ArmoredVanBanner) = )false,/${1}true,/; s/^(\tNextZoneOffMatHidden = )true,/${1}false,/' "$copy/shared/Config/Features.luau"; fi
	if [ "$mode" = rythme ]; then
		cp -r "$copy" "$copy-off"; perl -pi -e 's/^(\tZoneGoalV9(?:Dev)? = )true,/${1}false,/' "$copy-off/shared/Config/Features.luau"
		lancer "$copy" rythme "$taille" v9 "$TMP/r-$1-on"; lancer "$copy-off" rythme "$taille" v9 "$TMP/r-$1-off"
		{ traces "$1" "rythme du tapis, barre allumée ou coupée" "$TMP/r-$1-off.txt" "$TMP/r-$1-on.txt" 1000; compte "$1"; } > "$TMP/$1.txt"
	elif [ "$mode" = coupe ]; then
		# 24/12 : hors du tapis, la barre se cache maintenant sans TutoAfterGuide (barrezone8) ; coupé ici, seule la version 2 est comparée
		perl -pi -e 's/^(\tNextZoneOffMatHidden(?:Dev)? = )true,/${1}false,/' "$copy/shared/Config/Features.luau"
		if ! git -C "$ROOT" cat-file -e "$BASE^{commit}" 2>/dev/null; then echo "SAUTÉ : commit $BASE absent, 0 vérification(s), 0 échec(s)" > "$TMP/$1.txt"; return; fi
		mkdir -p "$TMP/avant-$1"; git -C "$ROOT" archive "$BASE" src | tar -x -C "$TMP/avant-$1"
		perl -pi -e 's/#E8413C"\)/#FF7A75")/' "$TMP/avant-$1/src/shared/AdvicePanel.luau" # rouge voulu par Clément le 26/12
		copie "$TMP/avant-$1/src" "$TMP/avant-$1/copie" on
		cp -r "$copy" "$copy-off"; perl -pi -e 's/^(\tZoneGoalV9(?:Dev)? = )true,/${1}false,/' "$copy-off/shared/Config/Features.luau"
		for m in v9 v8; do lancer "$TMP/avant-$1/copie" trace "$taille" $m "$TMP/t-$1-$m-avant"; done
		lancer "$copy-off" trace "$taille" v9 "$TMP/t-$1-coupe9"; lancer "$copy-off" trace "$taille" v8 "$TMP/t-$1-coupe8"; lancer "$copy" trace "$taille" v8 "$TMP/t-$1-allume8"
		{
			traces "$1" "coupé, modèle v9" "$TMP/t-$1-v9-avant.txt" "$TMP/t-$1-coupe9.txt" 1000
			traces "$1" "coupé, modèle v8" "$TMP/t-$1-v8-avant.txt" "$TMP/t-$1-coupe8.txt" 1000
			traces "$1" "allumé, modèle v8" "$TMP/t-$1-v8-avant.txt" "$TMP/t-$1-allume8.txt" 1000
			compte "$1"
		} > "$TMP/$1.txt"
	else
		lancer "$copy" "$mode" "$taille" v9 "$TMP/$1"
		if [ "$mode" = limites ]; then lancer "$copy" nu "$taille" nu "$TMP/$1-nu"; { cat "$TMP/$1-nu.txt"; cat "$TMP/$1.txt"; } > "$TMP/$1.tout"; mv "$TMP/$1.tout" "$TMP/$1.txt"; fi
	fi
}
for part in $PARTS; do partie "$part" & done; wait
total=0; failed=0
for part in $PARTS; do
	want=1; [ "${part%-*}" = limites ] && want=2
	lines=$(grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" "$TMP/$part.txt")
	if [ "$(printf '%s\n' "$lines" | grep -c .)" -ne "$want" ]; then tail -15 "$TMP/$part.txt" | cut -c1-600; echo "  $part : arrêté avant la fin"; failed=$((failed + 1)); fi
	if [ "${VERBOSE:-}" = 1 ]; then cat "$TMP/$part.txt"; else grep -E "ÉCHEC|SAUTÉ|identiques|^[<>]" "$TMP/$part.txt" | cut -c1-600 | head -40; grep -E "ERREUR|attempt to" "$TMP/$part.txt" | cut -c1-600 | head -5; fi
	c=0; f=0
	while read -r line; do [ -n "$line" ] || continue; c=$((c + ${line%% *})); f=$((f + $(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/'))); done <<< "$lines"
	echo "  $part : $c contrôles, $f raté(s)"; total=$((total + c)); failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

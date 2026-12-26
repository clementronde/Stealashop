#!/usr/bin/env bash
# Banc hautecran (L-1045, Clément 24/12 ; Features.TopBannerOrder et WantedFade) : tout en haut de l'écran, un seul bandeau à la
# fois, et les cartes WANTED qui partent en douceur. Vrais ChaseController, ChaseFeelController, UiFeelController, ZoneBanner-,
# EventTop-, TreadmillGoal-, AdminAnnouncement-, Announce-, UnlockBanner-, Wanted-, TheftAlert-, EventBanner-, HudController,
# HudMask, Motion, TopSpace, TopSlot, Net, sur le faux Roblox de bandeau2212 ; écrans relevés dans la place DEV (scene.luau).
#   paires-pc paires-tel    chaque paire de bandeaux, dans les deux ordres, image par image : jamais l'un sur l'autre
#   seul-pc seul-tel        entrée de zone (12 zones, mouvements), RUN! (fondu), WANTED (deux cartes barrées à la suite, « +N »)
#   ancien-pc ancien-tel    écran d'entrée de zone d'avant, interrupteurs allumés
#   partage-pc partage-tel  L-1050 point 14 (Features.EventDisplay) : pendant l'entrée de zone, la rangée des événements juste dessous ; les autres
#                           parties la gardent coupée (elle se cache)
#   coupe-pc coupe-tel      interrupteurs coupés, attentes écrites à la main
#   trace-pc trace-tel      coupés : toutes les propriétés des écrans, image par image, IDENTIQUES à la version d'avant (commit BASE) ;
#                           sautée, et dite, si ce commit n'est pas dans le dépôt
#   bash run.sh [racine du dépôt] [parties…]   VERBOSE=1 ; MUTANT=<nom> ; mutants : mutants.sh
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASEDIR="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASEDIR="$(cygpath -u "$BASEDIR")"
	for d in "$BASEDIR"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && { NOTES="$d"; break; }; done
fi
ROOT="${1:-$(git -C "$ME" rev-parse --show-toplevel)}"; ROOT="${ROOT%/src}"; shift || true
PARTS="${*:-paires-pc paires-tel seul-pc seul-tel ancien-pc ancien-tel partage-pc partage-tel coupe-pc coupe-tel trace-pc trace-tel}"
BASE="${BASE:-fcdc2197}"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc hautecran (un seul bandeau en haut)"
B60="${NOTES:-}/a62-banc/autres-bancs/a60-banc"; A75="${NOTES:-}/a85-banc/autres-bancs/a75-banc"
if [ ! -f "$B60/stubs.luau" ]; then echo "$LABEL : faux Roblox introuvable : 0 vérification(s), 1 échec(s)"; exit 1; fi
if ! grep -q "TopBannerOrder = " "$ROOT/src/shared/Config/Features.luau"; then echo "$LABEL : SAUTÉ (arbre d'avant TopBannerOrder), 0 vérification(s), 0 échec(s)"; exit 0; fi
TMP="$(mktemp -d)"; trap 'rm -rf "${TMP:?}"' EXIT
C=client/Controllers
FILES="shared $C/UI $C/Escape $C/EventTop"
for n in Hud Gain UiFeel Notify Chase ChaseFeel UnlockBanner Announce AdminAnnouncement ZoneBanner EventTop TreadmillGoal Wanted TheftAlert EventBanner; do FILES="$FILES $C/${n}Controller.luau"; done
sources() {
	(cd "$1" && find $FILES -name '*.luau' 2>/dev/null | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
copie() { # <src> <dossier> <on|off> [partage] : interrupteurs posés, le reste comme au DEV pour ces écrans
	mkdir -p "$2"; (cd "$1" && cp -r --parents $FILES "$2" 2>/dev/null)
	local v=true; [ "$3" = off ] && v=false
	local p=false; [ "${4:-}" = partage ] && p=true
	perl -pi -e "s/^(\\t(?:EventDisplay|EventDisplayDev) = )(?:true|false),/\${1}$p,/; s/^(\\t(?:TopBannerOrder|WantedFade|RobberyAlertFirst|RobberyAlertFirstDev) = )(?:true|false),/\${1}$v,/; s/^(\\t(?:EventTop|WantedList|TutoAfterGuide|Zone7|Zone8|Zone9|Zone10|Zone11|Zone12) = )false,/\${1}true,/; s/^(\\tNextZoneOffMatHidden = )true,/\${1}false,/; s/^(\\tArmoredVanBanner = )false,/\${1}${VAN:-false},/; s/^(\\tRobbedOneDisplay(?:Dev)? = )true,/\${1}false,/" "$2/shared/Config/Features.luau" # RobbedOneDisplay (L-1050) : banc braquee2512
}
programme() { # <src> <mode> <taille>
	echo "MODE = \"$2\" SIZE = \"$3\" OLD = $([ "$2" = ancien ] && echo true || echo false)"; [ "${VERBOSE:-}" = 1 ] && echo "VERBOSE = true"
	cat "$B60/stubs.luau" "$B60/ext-motion.luau" "$B60/ext-a60.luau" "$A75/ext-a75.luau"
	tr -d '\r' < "$ME/../bandeau2212-banc/pre.luau"; tr -d '\r' < "$ME/../ecransvol-banc/pre.luau"; tr -d "\r" < "$ME/../hautlibre-banc/pre.luau"; tr -d "\r" < "$ME/pre.luau"
	sources "$1"
	echo "function ECRAN()"; tr -d '\r' < "$ME/../eventtop-banc/ecran.luau"; echo "end"
	cat "$B60/setup.luau" "$B60/setup-a60.luau" "$A75/setup-a75.luau"; tr -d '\r' < "$ME/scene.luau"; tr -d '\r' < "$ME/tests.luau"
}
lancer() { # <src> <mode> <taille> <sortie>
	programme "$1" "$2" "$3" > "$4.luau"
	timeout 900 "$LUAU" "$(cygpath -w "$4.luau")" > "$4.txt" 2>&1
}
partie() { # <partie> ; écrit TMP/<partie>.txt
	local mode="${1%-*}" taille="${1#*-}" etat=on copy="$TMP/src-$1"
	case "$mode" in coupe|trace) etat=off ;; esac
	VAN=false; [ "$mode" = paires ] && VAN=true # le fourgon, éteint partout, est rallumé ici pour vérifier son rang
	copie "$ROOT/src" "$copy" "$etat" "$mode"
	if [ -n "${MUTANT:-}" ]; then perl "$ME/mutant.pl" "$MUTANT" "$copy" || { echo "mutant pas posé" > "$TMP/$1.txt"; return; }; fi
	if [ "$mode" = trace ]; then
		if ! git -C "$ROOT" cat-file -e "$BASE^{commit}" 2>/dev/null; then echo "SAUTÉ : commit $BASE absent, 0 vérification(s), 0 échec(s)" > "$TMP/$1.txt"; return; fi
		mkdir -p "$TMP/avant-$1"; git -C "$ROOT" archive "$BASE" src | tar -x -C "$TMP/avant-$1"
		sed -i 's/#E8413C"),/#FF7A75"),/' "$TMP/avant-$1/src/shared/AdvicePanel.luau" # 26/12 : rouge de Clément, seul écart voulu
		copie "$TMP/avant-$1/src" "$TMP/avant-$1/copie" off
		lancer "$copy" trace "$taille" "$TMP/t-$1-apres"; lancer "$TMP/avant-$1/copie" trace "$taille" "$TMP/t-$1-avant"
		local n; n=$(grep -c '^T ' "$TMP/t-$1-avant.txt")
		if [ "$n" -gt 500 ] && cmp -s <(grep '^T ' "$TMP/t-$1-avant.txt") <(grep '^T ' "$TMP/t-$1-apres.txt"); then echo "trace : $n images identiques, 1 vérification(s), 0 échec(s)"
		else { diff <(grep '^T ' "$TMP/t-$1-avant.txt") <(grep '^T ' "$TMP/t-$1-apres.txt") | cut -c1-400 | head -4; grep -hE "ERREUR|luau:[0-9]+:" "$TMP/t-$1-avant.txt" "$TMP/t-$1-apres.txt" | cut -c1-300 | head -4; echo "  ÉCHEC trace : $n images, différentes de la version d'avant"; echo "1 vérification(s), 1 échec(s)"; }; fi > "$TMP/$1.txt"
		return
	fi
	lancer "$copy" "$mode" "$taille" "$TMP/$1"
}
for part in $PARTS; do partie "$part" & done; wait
total=0; failed=0
for part in $PARTS; do
	line=$(grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" "$TMP/$part.txt" | tail -1)
	if [ -z "$line" ]; then tail -15 "$TMP/$part.txt"; echo "  $part : arrêté avant la fin"; failed=$((failed + 1)); continue; fi
	if [ "${VERBOSE:-}" = 1 ]; then cat "$TMP/$part.txt"; else grep -E "ÉCHEC|ERREUR|attempt to|SAUTÉ|identiques|^[<>]" "$TMP/$part.txt" | head -40; fi
	c=${line%% *}; f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $part : $c contrôles, $f raté(s)"; total=$((total + c)); failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

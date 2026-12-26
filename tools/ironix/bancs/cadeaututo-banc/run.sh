#!/usr/bin/env bash
# Banc cadeaututo (Clément 26/12, docs/claude/notes/2026-12-26_hoverboard_fin_tuto.md ; Features.TutoGiftShown) : le Hoverboard de la fin
# du tuto se voit comme une récompense. Attentes en littéraux ; faux Roblox et écrans des bancs voisins. Parties :
#   serveur  vrai TutorialService : l'attribut du joueur (don au retour, Open Now, repris, exposé, vendu, volé), un seul don, pose à 9 s
#   ecran    vrais TutorialV4Controller et UI/TutoReward : l'écran d'un joueur de retour, « Unlocks in 3 minutes! », ce qui part au HUD
#   hud      vrais EventTopController, EventTop/*, EventPillsController, UI/TutoReward, UnboxController et leurs voisins du haut : vol de
#            l'image, case, événement en cours, « Your reward », annonce au déblocage, attente, exposé ou vendu
#   *-off    TutoGiftShown coupé : rien de tout ça
#   bash run.sh [racine du dépôt] [parties…]   VERBOSE=1 ; MUTANT=<nom> (mutants.txt) ; tous les mutants : mutants.sh
set -u
ME="$(cd "$(dirname "$0")" && pwd)"; R="$ME/.."
if [ -z "${NOTES:-}" ]; then
	BASEDIR="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASEDIR="$(cygpath -u "$BASEDIR")"
	for d in "$BASEDIR"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && { NOTES="$d"; break; }; done
fi
ROOT="${1:-$(git -C "$ME" rev-parse --show-toplevel)}"; ROOT="${ROOT%/src}"; shift || true
PARTS="${*:-serveur ecran hud serveur-off ecran-off hud-off}"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc cadeaututo"
B60="${NOTES:-}/a62-banc/autres-bancs/a60-banc"; A75="${NOTES:-}/a85-banc/autres-bancs/a75-banc"; A28="${NOTES:-}/a169-banc/autres-bancs/a28"
if [ ! -f "$B60/stubs.luau" ] || [ ! -f "$A28/stubs.luau" ]; then echo "$LABEL : faux Roblox introuvable : 0 vérification(s), 1 échec(s)"; exit 1; fi
if ! grep -q "TutoGiftShown = " "$ROOT/src/shared/Config/Features.luau"; then echo "$LABEL : SAUTÉ (arbre d'avant TutoGiftShown), 0 vérification(s), 0 échec(s)"; exit 0; fi
TMP="$(mktemp -d)"; trap 'rm -rf "${TMP:?}"' EXIT
cp -r "$ROOT/src" "$TMP/src"
if [ -n "${MUTANT:-}" ]; then
	IFS='|' read -r _ _ fichier motif <<< "$(grep "^$MUTANT|" "$ME/mutants.txt" | tr -d '\r')"
	cp "$TMP/src/$fichier" "$TMP/avant"; perl -0pi -e "$motif" "$TMP/src/$fichier"
	cmp -s "$TMP/avant" "$TMP/src/$fichier" && { echo "mutant pas posé"; exit 1; }
fi
C=client/Controllers
sources() { # <src> <fichiers…>
	local s="$1"; shift
	(cd "$s" && find "$@" -name '*.luau' 2>/dev/null | sort) | awk -v root="$(cygpath -m "$s")" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
programme() { # <src> <partie> <allumé>
	echo "ON = $3 VERBOSE = $([ "${VERBOSE:-}" = 1 ] && echo true || echo false)"
	case "$2" in
	serveur)
		cat "$A28/stubs.luau" "$A28/ext.luau" "$A28/ext28.luau"
		sources "$1" shared server/Services/TutorialService.luau $C/TutorialController.luau
		awk -v bot="$NOTES/a121-banc/bot.luau" -v extra="$NOTES/a124-banc/bot-extra.luau" -v pre="$R/tutov5-banc/pre.luau" '/^print\("== A\. Config\/Tutorial"\)/ { exit } /^-+ démarrage/ { while ((getline line < bot) > 0) print line; while ((getline line < extra) > 0) print line; while ((getline line < pre) > 0) print line } { print }' "$A28/tests.luau" | tr -d '\r'
		tr -d '\r' < "$ME/serveur.luau" ;;
	ecran)
		echo 'PASS = "finhover" SOURCES = {}'
		sources "$1" shared $C/UI $C/EventTop $C/TutorialV4Controller.luau $C/NotifyController.luau
		awk '/^local MESSAGE = / { exit } { print }' "$R/tutoreward2212-banc/tests.luau" | tr -d '\r'
		tr -d '\r' < "$ME/ecran.luau" ;;
	hud)
		echo 'MODE = "cadeau" SIZE = "tel" NEUF = "deux" OLD = false REAL_SIZE = "tel"'
		cat "$B60/stubs.luau" "$B60/ext-motion.luau" "$B60/ext-a60.luau" "$A75/ext-a75.luau"
		for x in bandeau2212 ecransvol hautlibre hautecran annonces2512; do tr -d '\r' < "$R/$x-banc/pre.luau"; done
		local n f=()
		for n in Hud Gain UiFeel Notify Chase ChaseFeel UnlockBanner Announce AdminAnnouncement ZoneBanner EventTop EventPills TreadmillGoal Wanted TheftAlert EventBanner Unbox; do f+=("$C/${n}Controller.luau"); done
		sources "$1" shared $C/UI $C/Escape $C/EventTop "${f[@]}"
		echo "function ECRAN()"; tr -d '\r' < "$R/eventtop-banc/ecran.luau"; echo "end"
		cat "$B60/setup.luau" "$B60/setup-a60.luau" "$A75/setup-a75.luau"
		tr -d '\r' < "$R/hautecran-banc/scene.luau"; tr -d '\r' < "$R/annonces2512-banc/scene.luau"; tr -d '\r' < "$ME/scene.luau"
		awk '/^-+ trace : / { exit } { print }' "$R/annonces2512-banc/tests.luau" | tr -d '\r'
		tr -d '\r' < "$ME/hud.luau" ;;
	esac
}
partie() { # <partie>[-off]
	local nom="${1%-off}" on=true copy="$TMP/src-$1"
	[ "$nom" != "$1" ] && on=false
	cp -r "$TMP/src" "$copy"
	# Le reste comme au DEV ; un seul interrupteur change d'une passe à l'autre.
	perl -pi -e "s/^(\\tTutoGiftShown(?:Dev)? = )(?:true|false),/\${1}$on,/; s/^(\\tTutorialGiftEarly(?:Dev)? = )true,/\${1}false,/; s/^(\\t(?:TutoHoverboardEnd|TutoRewardScreen|EventTop|TopBannerOrder) = )false,/\${1}true,/; s/^(\\tTutorialSkipInStudio = )true,/\${1}false,/" "$copy/shared/Config/Features.luau"
	programme "$copy" "$nom" "$on" > "$TMP/$1.luau"
	timeout 300 "$LUAU" "$(cygpath -w "$TMP/$1.luau")" > "$TMP/$1.txt" 2>&1
}
for part in $PARTS; do partie "$part" & done; wait
total=0; failed=0
for part in $PARTS; do
	line=$(grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" "$TMP/$part.txt" | tail -1)
	if [ -z "$line" ]; then tail -12 "$TMP/$part.txt" | cut -c1-400; echo "  $part : arrêté avant la fin"; failed=$((failed + 1)); continue; fi
	if [ "${VERBOSE:-}" = 1 ]; then cat "$TMP/$part.txt"; else grep -E "ÉCHEC|ERREUR" "$TMP/$part.txt" | cut -c1-400 | head -20; fi
	c=${line%% *}; f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $part : $c contrôles, $f raté(s)"; total=$((total + c)); failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0 || total == 0))

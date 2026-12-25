#!/usr/bin/env bash
# Banc robbedcards2512 (L-1050, Clément 25/12 ; Features.RobbedCards) : boutique braquée, un seul bloc en haut de l'écran du
# propriétaire : le bandeau avec le décompte, et une petite carte par voleur dessous.
#   ordres-pc ordres-tel     nouvel écran, image par image : un, trois, cinq voleurs, dans tous les ordres, frappés ou non : une carte
#                            chacun, 6 px sous le bandeau, jamais deux cartes l'une sur l'autre, croix seulement sur un frappé
#   verrou-pc verrou-tel     le décompte dans TimerPlate.Timer, UI_LockTrap jamais montré pendant Hunt, l'écran de duel, l'enfermé
#   verrouV0-pc verrouV0-tel le même, UI_LockTrap absent : la ligne de repli du code
#   voisins-pc voisins-tel   le bloc avec chaque autre carte du haut, dans les deux ordres
#   serveur                  vrais PvPService, WantedService, BatService… (serveur.sh, faux Roblox d'a32) : qui a une carte, et quand ; le
#                            même avec l'écran d'avant : banc braquee2512
#   contrat                  vrai ContractChecker sur l'écran d'avant, sur le nouveau, et sur un nouvel écran abîmé
#   ancien-pc ancien-tel     écran d'avant, interrupteur allumé : tous les écrans, image par image, IDENTIQUES à cette nuit (commit BASE)
#   coupe-pc coupe-tel       interrupteur coupé, nouvel écran : pareil
# Vrais TheftAlertController, WantedController, LockTrapController, HudMask, Motion, TopSpace et voisins, sur le faux Roblox du banc
# hautecran ; écrans d'avant relevés dans la place (hautecran/scene.luau), nouveaux supposés (ecran.luau).
#   bash run.sh [racine du dépôt] [parties…]   VERBOSE=1 ; MUTANT=<nom> ; mutants : mutants.sh
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASEDIR="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASEDIR="$(cygpath -u "$BASEDIR")"
	for d in "$BASEDIR"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && { NOTES="$d"; break; }; done
fi
ROOT="${1:-$(git -C "$ME" rev-parse --show-toplevel)}"; ROOT="${ROOT%/src}"; shift || true
PARTS="${*:-ordres-pc ordres-tel verrou-pc verrou-tel verrouV0-pc verrouV0-tel voisins-pc voisins-tel serveur contrat ancien-pc ancien-tel coupe-pc coupe-tel}"
BASE="${BASE:-c0f0f2d6d}"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc robbedcards2512 (boutique braquée, un seul bloc)"
B60="${NOTES:-}/a62-banc/autres-bancs/a60-banc"; A75="${NOTES:-}/a85-banc/autres-bancs/a75-banc"
if [ ! -f "$B60/stubs.luau" ]; then echo "$LABEL : faux Roblox introuvable : 0 vérification(s), 1 échec(s)"; exit 1; fi
if ! grep -q "RobbedCards = " "$ROOT/src/shared/Config/Features.luau"; then echo "$LABEL : SAUTÉ (arbre d'avant RobbedCards), 0 vérification(s), 0 échec(s)"; exit 0; fi
TMP="$(mktemp -d)"; trap 'rm -rf "${TMP:?}"' EXIT
C=client/Controllers
FILES="shared $C/UI $C/Escape $C/EventTop server/Services/ContractChecker.luau"
for n in Hud Gain UiFeel Notify Chase ChaseFeel UnlockBanner Announce AdminAnnouncement ZoneBanner EventTop TreadmillGoal Wanted TheftAlert EventBanner LockTrap Bat ShelfBox; do FILES="$FILES $C/${n}Controller.luau"; done
for n in TheftAlert Wanted PvP Bat Stats Display Plot Window Carry Tool SkillTree; do FILES="$FILES server/Services/${n}Service.luau"; done
FILES="$FILES server/Services/PvP"
sources() { # <src> <fichiers…>
	local s="$1"; shift
	(cd "$s" && find "$@" -name '*.luau' 2>/dev/null | sort) | awk -v root="$s" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
copie() { # <src> <dossier> <RobbedCards> : le reste comme au DEV pour ces écrans
	mkdir -p "$2"; (cd "$1" && cp -r --parents $FILES "$2" 2>/dev/null)
	perl -pi -e "s/^(\\t(?:RobbedCards|RobbedCardsDev) = )(?:true|false),/\${1}$3,/; s/^(\\t(?:TopBannerOrder|WantedFade|EventTop|WantedList|LockTrapGame|LockDuelIntro|LockChase|TutoAfterGuide|Zone7|Zone8|Zone9|Zone10|Zone11|Zone12) = )false,/\${1}true,/; s/^(\\t(?:NextZoneOffMatHidden|ArmoredVanBanner) = )true,/\${1}false,/" "$2/shared/Config/Features.luau"
}
programme() { # <src> <mode> <taille> <nouvel écran> <verrou>
	echo "MODE = \"$2\" SIZE = \"$3\" OLD = false NOUVEAU = $4 VERROU = \"$5\""; [ "${VERBOSE:-}" = 1 ] && echo "VERBOSE = true"
	cat "$B60/stubs.luau" "$B60/ext-motion.luau" "$B60/ext-a60.luau" "$A75/ext-a75.luau"
	for f in bandeau2212 ecransvol hautlibre hautecran robbedcards2512; do tr -d '\r' < "$ME/../$f-banc/pre.luau"; done
	sources "$1" shared $C server/Services/ContractChecker.luau
	echo "function ECRAN()"; tr -d '\r' < "$ME/../eventtop-banc/ecran.luau"; echo "end"
	cat "$B60/setup.luau" "$B60/setup-a60.luau" "$A75/setup-a75.luau"; tr -d '\r' < "$ME/../hautecran-banc/scene.luau"; tr -d '\r' < "$ME/ecran.luau"
	echo "function section(t) print(\"-- \" .. t) end"
	tr -d '\r' < "$ME/$6.luau"
}
lance() { timeout 580 "$LUAU" "$(cygpath -w "$1.luau")" > "$1.txt" 2>&1; }
partie() { # <partie> ; écrit TMP/<partie>.txt
	local mode="${1%-*}" taille="${1#*-}" copy="$TMP/src-$1" on=true
	[ "$mode" = coupe ] && on=false
	copie "$ROOT/src" "$copy" "$on"
	if [ -n "${MUTANT:-}" ]; then perl "$ME/mutant.pl" "$MUTANT" "$copy" || { echo "mutant pas posé" > "$TMP/$1.txt"; return; }; fi
	case "$mode" in
	serveur) mkdir -p "$TMP/depot-$1/tools/ironix"; cp "$ROOT/tools/ironix/sortie-v1-candidate.changements.tsv" "$TMP/depot-$1/tools/ironix/"; mv "$copy" "$TMP/depot-$1/src"; NOTES="$NOTES" bash "$ME/serveur.sh" "$TMP/depot-$1" "$TMP/$1"; return ;;
	contrat) programme "$copy" contrat pc true "" contrat > "$TMP/$1.luau"; lance "$TMP/$1"; return ;;
	verrouV0) programme "$copy" verrou "$taille" true V0 tests > "$TMP/$1.luau"; lance "$TMP/$1"; return ;;
	ancien | coupe)
		if ! git -C "$ROOT" cat-file -e "$BASE^{commit}" 2>/dev/null; then echo "SAUTÉ : commit $BASE absent, 0 vérification(s), 0 échec(s)" > "$TMP/$1.txt"; return; fi
		local neuf=false; [ "$mode" = coupe ] && neuf=true
		mkdir -p "$TMP/avant-$1"; git -C "$ROOT" archive "$BASE" src | tar -x -C "$TMP/avant-$1"
		bash "$ME/../annonces2512-banc/accorde-avant.sh" "$TMP/avant-$1/src"
		copie "$TMP/avant-$1/src" "$TMP/avant-$1/copie" true
		programme "$copy" trace "$taille" $neuf "" trace > "$TMP/t-$1-apres.luau"; lance "$TMP/t-$1-apres"
		programme "$TMP/avant-$1/copie" trace "$taille" $neuf "" trace > "$TMP/t-$1-avant.luau"; lance "$TMP/t-$1-avant"
		local n; n=$(grep -c '^T ' "$TMP/t-$1-avant.txt")
		if [ "$n" -gt 1500 ] && ! grep -qE "ERREUR|luau:[0-9]+:" "$TMP/t-$1-avant.txt" "$TMP/t-$1-apres.txt" && cmp -s <(grep '^T ' "$TMP/t-$1-avant.txt") <(grep '^T ' "$TMP/t-$1-apres.txt"); then echo "trace : $n images identiques, 1 vérification(s), 0 échec(s)"
		else { diff <(grep '^T ' "$TMP/t-$1-avant.txt") <(grep '^T ' "$TMP/t-$1-apres.txt") | cut -c1-400 | head -4; grep -hE "ERREUR|luau:[0-9]+:" "$TMP/t-$1-avant.txt" "$TMP/t-$1-apres.txt" | cut -c1-300 | head -4; echo "  ÉCHEC trace : $n images, différentes de cette nuit"; echo "1 vérification(s), 1 échec(s)"; }; fi > "$TMP/$1.txt"
		return ;;
	esac
	programme "$copy" "$mode" "$taille" true "" tests > "$TMP/$1.luau"; lance "$TMP/$1"
}
n=0
for part in $PARTS; do partie "$part" & n=$((n + 1)); [ $((n % ${EN_PARALLELE:-8})) = 0 ] && wait; done; wait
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

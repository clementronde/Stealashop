#!/usr/bin/env bash
# Banc chronoverrou2612 (L-1036, Clément 26/12, version A, accord de Cantin) : le chrono du verrou sur la carte à droite.
#   pc tel     vrais LockTrapController, TheftAlertController, WantedController, AnnounceController, HudMask, TopSlot… image par
#              image, sur le faux Roblox et les écrans du banc robbedcards2512, plus une carte UI_LockTrap.Counter (ecran.luau)
#   coupe      LockChase coupé, même écran : l'alerte reste en haut, aucun masque, aucune annonce retenue
#   alarme     (L-1057) sans écran de duel : Heist_Alarm au début du décompte, une fois, coupée à sa fin ; avec le duel (pc) : rien
#   mut-<nom>  « pc » avec une ligne du vrai code cassée : au moins un échec attendu
# Sans Counter (l'écran d'aujourd'hui) : bancs robbedcards2512, lockchase et volverrou2512.
#   bash run.sh [racine du dépôt] [parties…]   VERBOSE=1
set -u
ME="$(cd "$(dirname "$0")" && pwd)"; R="$ME/../robbedcards2512-banc"
if [ -z "${NOTES:-}" ]; then
	BASEDIR="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASEDIR="$(cygpath -u "$BASEDIR")"
	for d in "$BASEDIR"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && { NOTES="$d"; break; }; done
fi
ROOT="${1:-$(git -C "$ME" rev-parse --show-toplevel)}"; ROOT="${ROOT%/src}"; shift || true
PARTS="${*:-pc tel coupe alarme mut-duel mut-boucle mut-alerte mut-finie mut-rendue mut-annonce mut-tetes mut-fenetre}"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc chronoverrou2612 (chrono du verrou, carte à droite)"
B60="${NOTES:-}/a62-banc/autres-bancs/a60-banc"; A75="${NOTES:-}/a85-banc/autres-bancs/a75-banc"
if [ ! -f "$B60/stubs.luau" ]; then echo "$LABEL : faux Roblox introuvable : 0 vérification(s), 1 échec(s)"; exit 1; fi
if ! grep -q "HideAlert" "$ROOT/src/shared/Config/LockTrap.luau"; then echo "$LABEL : SAUTÉ (arbre d'avant la carte), 0 vérification(s), 0 échec(s)"; exit 0; fi
TMP="$(mktemp -d)"; trap 'rm -rf "${TMP:?}"' EXIT
C=client/Controllers
sources() {
	(cd "$1" && find shared $C -name '*.luau' | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
change() { # <fichier> <motif perl> : le motif doit changer le fichier
	cp "$1" "$1.avant"; perl -0pi -e "$2" "$1"; if cmp -s "$1" "$1.avant"; then return 1; fi; rm "$1.avant"
}
mutant() { # <nom> <src>
	local lock="$2/$C/LockTrapController.luau" alert="$2/$C/TheftAlertController.luau"
	case "$1" in
	alerte) change "$lock" 's/maskAlert\(aside and isOwner\(state\)\)/maskAlert(false)/' ;;
	finie) change "$alert" 's/mask\.SetShown\(screen, false\)/local _ = mask/' ;;
	rendue) change "$lock" 's/released = true/released = false/' ;;
	annonce) change "$lock" 's/return \(state == STATES\.Trapped or state == STATES\.Hunt\) and /return false and /' ;;
	tetes) change "$2/$C/WantedController.luau" 's/if not entry\.Leaving then\r?\n\t\t\ttable\.insert\(rows, entry\)/if false then\n\t\t\ttable.insert(rows, entry)/' ;;
	fenetre) change "$lock" 's/local aside = counter ~= nil and masked and not released/local aside = counter ~= nil and not released/' ;;
	duel) change "$lock" 's/ and not LiveFeatures\.On\("LockDuelIntro"\)//' ;;
	boucle) change "$lock" 's/playing:Destroy\(\)/local _ = playing/' ;;
	*) return 1 ;;
	esac
}
partie() {
	local copy="$TMP/src-$1" size=pc chase=true
	[ "$1" = tel ] && size=tel
	[ "$1" = coupe ] && chase=false
	mkdir -p "$copy/client"; cp -r "$ROOT/src/shared" "$copy/"; cp -r "$ROOT/src/$C" "$copy/client/"
	perl -pi -e "s/^(\\t(?:LockChase|LockChaseDev) = )(?:true|false),/\${1}$chase,/; s/^(\\t(?:TopBannerOrder|WantedFade|WantedList|RobbedCards|RobbedOneDisplay|LockTrapGame|LockDuelIntro|TopAnnounceQueue|RobberyAlertFirst|TutoAfterGuide) = )false,/\${1}true,/" "$copy/shared/Config/Features.luau"
	case "$1" in alarme|mut-boucle) perl -pi -e 's/^(\tLockDuelIntro(?:Dev)? = )true,/${1}false,/' "$copy/shared/Config/Features.luau" ;; esac
	case "$1" in mut-*) mutant "${1#mut-}" "$copy" || { echo "mutant pas posé"; return; } ;; esac > "$TMP/$1.txt"
	[ -s "$TMP/$1.txt" ] && return
	{
		echo "MODE = \"$1\" SIZE = \"$size\" OLD = false NOUVEAU = true VERROU = \"\""; [ "${VERBOSE:-}" = 1 ] && echo "VERBOSE = true"
		cat "$B60/stubs.luau" "$B60/ext-motion.luau" "$B60/ext-a60.luau" "$A75/ext-a75.luau"
		for f in bandeau2212 ecransvol hautlibre hautecran robbedcards2512; do tr -d '\r' < "$ME/../$f-banc/pre.luau"; done
		sources "$copy"
		echo "function ECRAN()"; tr -d '\r' < "$ME/../eventtop-banc/ecran.luau"; echo "end"
		cat "$B60/setup.luau" "$B60/setup-a60.luau" "$A75/setup-a75.luau"; tr -d '\r' < "$ME/../hautecran-banc/scene.luau"
		tr -d '\r' < "$R/ecran.luau"; tr -d '\r' < "$ME/tests.luau"
	} > "$TMP/$1.luau"
	timeout 580 "$LUAU" "$(cygpath -w "$TMP/$1.luau")" > "$TMP/$1.txt" 2>&1
}
for part in $PARTS; do partie "$part" & done; wait
total=0; failed=0
for part in $PARTS; do
	line=$(grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" "$TMP/$part.txt" | tail -1)
	if [ -z "$line" ]; then tail -15 "$TMP/$part.txt"; echo "  $part : arrêté avant la fin"; failed=$((failed + 1)); continue; fi
	[ "${VERBOSE:-}" = 1 ] && cat "$TMP/$part.txt"
	c=${line%% *}; f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	case "$part" in
	mut-*) total=$((total + 1)); if [ "$f" -gt 0 ]; then echo "  $part : vu, $(grep -m1 ÉCHEC "$TMP/$part.txt" | sed 's/ *ÉCHEC *//' | cut -c1-140)"; else echo "  ÉCHEC $part : pas vu"; failed=$((failed + 1)); fi ;;
	*) grep -E "ÉCHEC|ERREUR|attempt to" "$TMP/$part.txt" | head -30; echo "  $part : $c contrôles, $f raté(s)"; total=$((total + c)); failed=$((failed + f)) ;;
	esac
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

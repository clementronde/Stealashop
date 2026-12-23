#!/usr/bin/env bash
# Banc hud2212 (Cantin 22/12 ; L-977 point 2, L-979 point 4 ; Features.NextZoneAlways / …Dev, TutoPadCash / …Dev).
#   1. vrai TreadmillGoalController dans un faux arbre : objectif hors du tapis, cas où il se cache, « ZONE n OPEN », tailles ;
#   2. vrai texte de Pad.At / padReady (TutorialV4Controller) avec des plaques CanQuery = false, puis vrai TutorialV4.Resolve ;
#   3. vrai texte de accrue, cashOut, collectPad, onPadTouched, collectStanding et checkPads (DisplayService), horloge simulée.
# Passes : on (fichier tel quel, jeu DEV), off (les deux interrupteurs coupés : comme avant), base (Features et code tels
# quels, attendus « off » : pour lancer le banc sur l'arbre d'avant : bash run.sh <racine> base).
# MUTANTS=1 : chaque mutant (copie de src) doit être rouge.
#   bash run.sh [racine du dépôt] [passes…]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
shift || true
PASSES="${*:-on off}"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
G=client/Controllers/TreadmillGoalController.luau
T=client/Controllers/TutorialV4Controller.luau
D=server/Services/DisplayService.luau
F=shared/Config/Features.luau
jouer() { # <nom> <passe> : joue la copie $TMP/src-<nom>, écrit la sortie dans $TMP/<nom>.out
	local copy="$TMP/src-$1" out="$TMP/$1.luau"
	# L-1016 (Clément 23/12) : la barre seulement sur le tapis. Coupée ici : ce banc garde la règle d'avant (barre partout), qui
	# doit revenir telle quelle ; la nouvelle a son banc (barrezone8).
	perl -pi -e 's/^(\tNextZoneOffMatHidden(Dev)?) = true,/$1 = false,/' "$copy/$F"
	{
		printf -- '--!nocheck\nPASS = "%s"\nVERBOSE = %s\nSOURCES = {}\n' "$2" "$([ "${VERBOSE:-}" = 1 ] && echo true || echo false)"
		(cd "$copy" && { find shared -name '*.luau'; echo $G; echo $T; echo $D; } | sort) | while read -r f; do
			printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$copy/$f"; printf '\n]==========]\n'
		done
		tr -d '\r' < "$H/tests.luau"
	} > "$out"
	"$LUAU" "$(cygpath -w "$out")" > "$TMP/$1.out" 2>&1
}
total=0; failed=0
compter() { # <nom>
	local line
	line=$(grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" "$TMP/$1.out" | tail -1)
	if [ -z "$line" ]; then tail -15 "$TMP/$1.out" | sed "s/^/[$1] /"; echo "[$1] arrêté avant la fin"; failed=$((failed + 1)); return; fi
	grep -E "$([ "${VERBOSE:-}" = 1 ] && echo . || echo ÉCHEC)" "$TMP/$1.out" | sed "s/^/[$1] /"
	total=$((total + ${line%% *})); line="${line#*, }"; failed=$((failed + ${line%% *}))
}
for p in $PASSES; do
	cp -r "$SRC" "$TMP/src-$p"
	if [ "$p" = off ]; then
		for k in NextZoneAlways NextZoneAlwaysDev TutoPadCash TutoPadCashDev; do
			perl -pi -e "s/^(\t)$k = true,/\${1}$k = false,/" "$TMP/src-off/$F"
			grep -qE "^	$k = false," "$TMP/src-off/$F" || { echo "off : $k pas coupé"; failed=$((failed + 1)); }
		done
	fi
	jouer "$p" "$([ "$p" = base ] && echo off || echo "$p")"; compter "$p"
done
if [ "${MUTANTS:-}" = 1 ]; then
	mutant() { # <nom> <fichier> <perl>
		cp -r "$SRC" "$TMP/src-$1"
		perl -0pi -e "$3" "$TMP/src-$1/$2"
		cmp -s "$SRC/$2" "$TMP/src-$1/$2" && { echo "mutant $1 : rien changé"; failed=$((failed + 1)); return; }
		jouer "$1" on
		if grep -q "ÉCHEC" "$TMP/$1.out"; then echo "mutant $1 : rouge ($(grep -c ÉCHEC "$TMP/$1.out"))"; else echo "mutant $1 : ÉCHEC, reste vert (ou arrêté)"; tail -3 "$TMP/$1.out"; failed=$((failed + 1)); fi
		total=$((total + 1))
	}
	mutant tuto-ignore $G 's/type\(step\) == "number" and step > 0/false/'
	mutant taille-pleine $G 's/if place == "Small" then SMALL else 1/1/'
	mutant sans-annonce $G 's/if rank > last|if last and rank > last/if false/'
	mutant perdue-cachee $G 's/state\.open and shown and/state.open and/'
	mutant requete-spatiale $T 's/TutorialV4\.On\(Features, isDev, "TutoPadCash"\)/false/'
	mutant sans-debout $D 's/if now - litAt >= PAD_COOLDOWN then/if false then/'
	mutant sans-attente $D 's/if now - litAt >= PAD_COOLDOWN then/if true then/'
	mutant hors-tuto $D 's/or step <= 0\r?\n/or false\n/'
fi
echo "banc hud2212 (but toujours visible, argent montré au tuto) : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

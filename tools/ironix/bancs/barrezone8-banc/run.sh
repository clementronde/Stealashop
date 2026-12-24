#!/usr/bin/env bash
# Banc barrezone8 (L-1016, Clément 23/12 ; Features.NextZoneBarV8 et NextZoneOffMatHidden / …Dev) : barre de zone v8. Vrai
# TreadmillGoalController, faux Roblox de hud2212-banc, modèle relevé dans la place DEV : vitesse, tête, monument, grands nombres,
# arrivée, tout ouvert, portrait raté ou lent, seulement sur le tapis, tailles, tuto ; coupés ou ancien modèle = le contrôleur
# d'avant (controleur-avant.luau, commit c9476eb3), pas à pas. Le rendu réel reste à voir en jeu ; recouvrements : hudappareil.
#   bash run.sh [racine du dépôt]      VERBOSE=1 : tout ; MUTANTS=1 : chaque mutant (copie du contrôleur) doit être rouge
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
LABEL="banc barrezone8 (barre de zone v8)"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
G=client/Controllers/TreadmillGoalController.luau
bloc() { printf '%s = [==========[\n' "$1"; tr -d '\r' < "$2"; printf '\n]==========]\n'; }
{
	printf -- '--!nocheck\nPASS = "on"\nVERBOSE = %s\nSOURCES = {}\n' "$([ "${VERBOSE:-}" = 1 ] && echo true || echo false)"
	(cd "$SRC" && find shared -name '*.luau' | sort) | while read -r f; do bloc "SOURCES[\"$f\"]" "$SRC/$f"; done
	bloc AVANT "$H/controleur-avant.luau"
} > "$TMP/base.luau"
jouer() { # <contrôleur> <nom>
	{ cat "$TMP/base.luau"; bloc "SOURCES[\"$G\"]" "$1"; tr -d '\r' < "$H/../hud2212-banc/tests.luau" | sed '/^-- 1\. Objectif du HUD/,$d'; tr -d '\r' < "$H/tests.luau"; } > "$TMP/$2.luau"
	"$LUAU" "$(cygpath -w "$TMP/$2.luau")" > "$TMP/$2.out" 2>&1
}
jouer "$SRC/$G" vrai
line=$(grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" "$TMP/vrai.out" | tail -1)
[ -n "$line" ] || { tail -20 "$TMP/vrai.out"; echo "$LABEL : arrêté avant la fin : 0 vérification(s), 1 échec(s)"; exit 1; }
if [ "${VERBOSE:-}" = 1 ]; then cat "$TMP/vrai.out"; else grep ÉCHEC "$TMP/vrai.out"; fi
total=${line%% *}; failed="${line#*, }"; failed=${failed%% *}
if [ "${MUTANTS:-}" = 1 ]; then
	mutant() { # <nom> <perl>
		tr -d '\r' < "$SRC/$G" > "$TMP/$1.src"; cp "$TMP/$1.src" "$TMP/$1.ref"
		perl -0pi -e "$2" "$TMP/$1.src"
		total=$((total + 1))
		cmp -s "$TMP/$1.src" "$TMP/$1.ref" && { echo "mutant $1 : ÉCHEC, rien changé"; failed=$((failed + 1)); return; }
		jouer "$TMP/$1.src" "$1"
		if grep -q ÉCHEC "$TMP/$1.out"; then echo "mutant $1 : rouge ($(grep -c ÉCHEC "$TMP/$1.out"))"; else echo "mutant $1 : ÉCHEC, reste vert ou arrêté"; tail -3 "$TMP/$1.out"; failed=$((failed + 1)); fi
	}
	mutant avec-guide 's/LiveFeatures\.On\("NextZoneOffMatHidden"\)/LiveFeatures.On("NextZoneOffMatHidden") and LiveFeatures.On("TutoAfterGuide")/'
	mutant hors-tapis 's/local offMat = not onTreadmill and [^\n]*/local offMat = false/'
	mutant sans-arrivee 's/if offMat and not waited and \(not ready or [^\n]* == nil\) then/if offMat then/'
	mutant monument 's/`Zone\{zone\}`/"Zone2"/'
	mutant tete-sans-bornes 's/local x = math\.clamp\([^\n]*/local x = ratio/'
	mutant image-pas-prete 's/ok and ready == true and/ok and/'
	mutant portrait-sans-delai 's/ and os\.clock\(\) >= faceNext//'
	mutant ligne-sans-echelle 's/\tif scale\.Scale ~= 1 then\n\t\tscale\.Scale = 1\n\tend\n//'
	mutant titre-ouvert 's/if v8 then TEXT_V74\.Zone else TEXT_OPEN/TEXT_OPEN/'
	mutant pc 's/PC_SCALE_V8 = 1\.57/PC_SCALE_V8 = 1.27/'
	mutant toujours-v8 's/LiveFeatures\.On\("NextZoneBarV8"\) and Find/Find/'
	mutant coupe-en-route 's/ and hudV8 == v8//'
	mutant glisse-au-debut 's/v8 and hudShown and current == hud/v8/'
fi
echo "$LABEL : $total vérification(s), $failed échec(s)"
[ "$failed" = 0 ]

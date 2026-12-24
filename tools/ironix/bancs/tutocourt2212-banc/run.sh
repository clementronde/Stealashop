#!/usr/bin/env bash
# Banc tutocourt2212 (L-995 point 5, L-997 ; Cantin 22/12 : « Oui, fusionne » ; Features.TutorialShort / …Dev) : tuto à 8 consignes.
# Vrai TutorialV4Controller (avec Shared/TutorialV4 et Config/Tutorial) dans un faux arbre, joué image par image avec les étapes
# et indices de TutorialService : textes dans l'ordre, coches, clés, main sur la case, secours du saut, reprise à chaque étape,
# avec et sans SubLabel, tactile, souris et manette ; vrais textes de cheerStep (TutorialController) et variant (TutorialService).
# Passes : on (copie de src, TutorialShort allumé), off (fichiers tels quels : éteint partout, les textes d'aujourd'hui).
#   bash run.sh [racine du dépôt] [passes…]      VERBOSE=1 : sortie complète
#   TRACE=1 bash run.sh <racine> off             tout ce que le contrôleur montre, à comparer avec un autre arbre
#   MUTANTS=1 : chaque mutant (copie de src) doit être rouge.
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
shift || true
PASSES="${*:-on off}"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
C=client/Controllers/TutorialV4Controller.luau
T=client/Controllers/TutorialController.luau
S=server/Services/TutorialService.luau
R=shared/TutorialV4.luau
K=shared/Config/Tutorial.luau
F=shared/Config/Features.luau
allumer() { # <copie>
	perl -pi -e 's/^(\t)TutorialShort = false,/${1}TutorialShort = true,/' "$1/$F"
	grep -qE "^	TutorialShort = true," "$1/$F" || { echo "TutorialShort pas allumé"; failed=$((failed + 1)); }
}
jouer() { # <nom> <passe>
	local copy="$TMP/src-$1" out="$TMP/$1.luau"
	{
		printf -- '--!nocheck\nPASS = "%s"\nVERBOSE = %s\nTRACE = %s\nSOURCES = {}\n' "$2" "$([ "${VERBOSE:-}" = 1 ] && echo true || echo false)" "$([ "${TRACE:-}" = 1 ] && echo true || echo false)"
		(cd "$copy" && { find shared -name '*.luau'; echo $C; echo $T; echo $S; } | sort) | while read -r f; do
			printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$copy/$f"; printf '\n]==========]\n'
		done
		tr -d '\r' < "$H/tests.luau"
	} > "$out"
	"$LUAU" "$(cygpath -w "$out")" > "$TMP/$1.out" 2>&1
}
total=0; failed=0
cp -r "$SRC" "$TMP/depart"; SRC="$TMP/depart"; perl -pi -e 's/^(\tTutoNoJump(?:Dev)? = )true,/${1}false,/' "$SRC/$F" # L-1037 : les textes « JUMP » d'avant (la PROD) ; allumé : banc tutosaut
perl -pi -e 's/^(\tTutoFixes2212(?:Dev)? = )true,/${1}false,/' "$SRC/$F" # lot dix-minutes : le texte d'avant ; le nouveau : banc dixminutes
compter() { # <nom>
	local line
	line=$(grep -oE "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)" "$TMP/$1.out" | tail -1)
	if [ -z "$line" ]; then tail -15 "$TMP/$1.out" | sed "s/^/[$1] /"; echo "[$1] arrêté avant la fin"; failed=$((failed + 1)); return; fi
	grep -E -A2 "$([ "${VERBOSE:-}" = 1 ] && echo . || echo '^ÉCHEC|^TRACE')" "$TMP/$1.out" | grep -vE '^--$' | sed "s/^/[$1] /"
	echo "[$1] $line"
	total=$((total + ${line%% *})); line="${line#*, }"; failed=$((failed + ${line%% *}))
}
for p in $PASSES; do
	cp -r "$SRC" "$TMP/src-$p"
	[ "$p" = on ] && allumer "$TMP/src-on"
	jouer "$p" "$p"; compter "$p"
done
if [ "${MUTANTS:-}" = 1 ]; then
	mutant() { # <nom> <fichier> <perl> [passe]
		cp -r "$SRC" "$TMP/src-$1"
		perl -0pi -e "$3" "$TMP/src-$1/$2"
		cmp -s "$SRC/$2" "$TMP/src-$1/$2" && { echo "mutant $1 : rien changé"; failed=$((failed + 1)); return; }
		[ "${4:-on}" = on ] && allumer "$TMP/src-$1"
		jouer "$1" "${4:-on}"
		if grep -q "^ÉCHEC" "$TMP/$1.out" && grep -qE "^[0-9]+ vérification" "$TMP/$1.out"; then echo "mutant $1 : rouge ($(grep -c '^ÉCHEC' "$TMP/$1.out"))"; else echo "mutant $1 : ÉCHEC, reste vert (ou arrêté)"; tail -3 "$TMP/$1.out"; failed=$((failed + 1)); fi
		total=$((total + 1))
		rm -rf "$TMP/src-$1"
	}
	mutant secours-jamais $C 's/ctx\.jumpLate = V7S/ctx.jumpLate = false and V7S/'
	mutant secours-tout-de-suite $K 's/JumpDelay = 2,/JumpDelay = 0,/'
	mutant secours-5s $K 's/JumpDelay = 2,/JumpDelay = 5,/'
	mutant main-en-retard $R 's/g\.Demo = demoFor\(ctx\.input, false\) -- la main tout/g.Demo = g.Demo -- la main tout/'
	mutant manette-muette $R 's/if ctx\.input == "Gamepad" then\r?\n\t\t\treturn g/if false then\n\t\t\treturn g/'
	mutant vole-devient-vitrine $R 's/or ctx\.hint == "StealAgain" then/then/'
	mutant ancien-texte $R 's/OpenBox = "StealItem", //'
	mutant coche-au-premier-coup $C 's/if V7S\.Passed and result\.Text ~= wantedText then/if V7S.Passed then/'
	mutant coches-v7 $C 's/V7Rank\(step, hint, result\.Key, true\)/V7Rank(step, hint, result.Key)/'
	mutant coche-au-milieu $C 's/V7S\.PlaceCheck\(objective\)/local _ = nil/'
	mutant coche-collee $K 's/Gap = 19 \}/Gap = 0 }/'
	mutant son-premier-coup $T 's/passedStep == 1 or/false or/'
	mutant etiquette $S 's/return "V4Short"/return "V4"/'
	mutant toujours-court $C 's/ctx\.short = V7S\.Short/ctx.short = true/' off
fi
echo "banc tutocourt2212 (tuto à 8 consignes) : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

#!/usr/bin/env bash
# Banc tutosaut (L-1037, Clément 24/12 : « ne pas mettre jump off treadmill, mettre la prochaine étape » ; Features.TutoNoJump).
# Un joueur automatique joue le vrai tuto en ne suivant QUE la consigne, sans jamais sauter, sur le vrai tapis : TutorialService,
# TrainingService, TrainingController et TutorialV4Controller du dépôt, reliés (monde.luau). Il doit descendre du tapis, finir le tuto
# et arriver en zone 2 ; au clavier (touches relâchées sur le tapis) et au doigt (joystick jamais lâché).
#   dev      tout ce qui est allumé au DEV, TutoNoJump compris ; court : pareil avec TutorialShort (8 consignes) ;
#   coupe    TutoNoJump coupé : les textes « JUMP » d'avant, et ce joueur reste coincé sur le tapis (le défaut du 18/12) ;
#   regles   chaque règle seule (regles.luau) : quand avancer fait descendre, quand non.
# Puis un mutant par règle, sur une copie : le banc doit rougir.
#   bash run.sh [racine] [passes…]      VERBOSE=1 ; LISTE=1 : ce que le joueur lit ; MUTANTS=0 : sans les mutants
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; shift || true
PASSES="${*:-regles dev court coupe}"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
NAME="banc tutosaut"
B="$ROOT/tools/ironix/bancs"
NOTES="${NOTES_BANCS:-}"
if [ -z "$NOTES" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"; command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && NOTES="$d"; done
fi
rate() { echo "$NAME : $1 : 0 vérification(s), 1 échec(s)"; exit 1; }
grep -q "TutoNoJump = " "$ROOT/src/shared/Config/Features.luau" 2>/dev/null || rate "arbre sans TutoNoJump"
[ "$(tr -d '\r' < "$ROOT/src/shared/Config/Features.luau" | grep -cE "^	TutoNoJump(Dev)? = false,")" = 2 ] || rate "TutoNoJump : éteint partout depuis l'essai de Cantin du 24/12 (le tapis comme avant)"
A28="$NOTES/a169-banc/autres-bancs/a28"; A121="$NOTES/a121-banc"; A124="$NOTES/a124-banc"; PRE="$B/tutov5-banc/pre.luau"
HARNAIS="$NOTES/a134-banc/autres-bancs/a65/harness.luau"; EXT="$NOTES/a134-banc/autres-bancs/a115/ext.luau"
for f in "$A28/stubs.luau" "$A28/ext.luau" "$A28/ext28.luau" "$A28/tests.luau" "$A121/bot.luau" "$A124/bot-extra.luau" "$PRE" "$HARNAIS" "$EXT" "$B/dixminutes-banc/serveur.luau" "$B/dixminutes-banc/ecran.luau" "$B/tutocourt2212-banc/tests.luau"; do [ -f "$f" ] || rate "mise en place introuvable ($f)"; done
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
morceau() { printf '%s = [============[\n' "$1"; tr -d '\r'; printf '\n]============]\n'; }
{
	{
		cat "$A28/stubs.luau" "$A28/ext.luau" "$A28/ext28.luau"
		echo 'SOURCES = LES_SOURCES' # a28 repart d'une table vide
		awk -v bot="$A121/bot.luau" -v extra="$A124/bot-extra.luau" -v pre="$PRE" '/^print\("== A\. Config\/Tutorial"\)/ { exit } /^-+ démarrage/ { while ((getline line < bot) > 0) print line; while ((getline line < extra) > 0) print line; while ((getline line < pre) > 0) print line } { print }' "$A28/tests.luau"
		printf 'PASSE = "on"\nECRIRE = {}\n'
		tr -d '\r' < "$B/dixminutes-banc/serveur.luau" | awk '/^print\(`== A\./ { exit } { print }'
		printf 'PARTIE, EXPOSE = partie, expose\n'
	} | morceau CHUNK_S
	{
		tr -d '\r' < "$HARNAIS" | sed 's/^module("TrainingZone", shared, "shared\/TrainingZone.luau")$/module("LiveFeatures", shared, nil, { On = function(name) return FLAGS[name] == true end })\n&/'
		cat "$EXT"
	} | morceau CHUNK_M
	{
		printf 'PASS, TRACE, PASSE, COURT, VOIR = "off", false, "on", COURT, ""\n'
		awk '/^local HOME, STREET/ { exit } { print }' "$B/tutocourt2212-banc/tests.luau" | tr -d '\r' | sed 's/getfenv(0)/getfenv(1)/'
		echo "V, SCENES = vec, {}"
		tr -d '\r' < "$B/dixminutes-banc/ecran.luau" | awk '/^local noms = \{\}/ { exit } { print }'
		cat "$H/ecran.luau"
	} | morceau CHUNK_C
	tr -d '\r' < "$H/monde.luau"
} > "$T/monde.luau"
grep -q 'module("LiveFeatures"' "$T/monde.luau" || rate "faux LiveFeatures pas inséré (harnais changé ?)"
regler() { # <passe>
	local i e=()
	r() { e+=(-e "s/^\t$1 = [a-z]*,/\t$1 = $2,/" -e "s/^\t$1Dev = [a-z]*,/\t$1Dev = $2,/"); }
	for i in TutorialSkipInStudio BotShop TutoRewardScreen; do r $i false; done
	for i in TutorialV3 WeaponsV2 AurasRemoved TutorialV4 TutorialTrain5 TutorialBatLater TutorialSpawnSafe ItemsV3 TutorialSecondBoxLuck TutorialV5 TutorialV5Fix TutorialV7 TutorialGiftMessage TutorialGiftEarly TutoHotbarOnSafe TutoJumpHint TutoAfterGuide TutoFixes2212 TutoGiftMeasures TutoWhy; do r $i true; done
	r TutorialShort "$([ "$1" = court ] && echo true || echo false)"
	case "$1" in coupe) r TutoNoJump false ;; *) r TutoNoJump true ;; esac # regles aussi : le fichier l'a éteint partout (Cantin 24/12)
	sed "${e[@]}"
}
jouer() { # <src> <passe> <sortie>
	local suite=partie.luau; [ "$2" = regles ] && suite=regles.luau
	{
		printf -- '--!nocheck\nVERBOSE = %s\nLISTE = %s\nPASSE = "%s"\nCOURT = %s\nSOURCES = {}\n' "$([ "${VERBOSE:-}" = 1 ] && echo true || echo false)" "$([ "${LISTE:-}" = 1 ] && echo true || echo false)" "$2" "$([ "$2" = court ] && echo true || echo false)"
		(cd "$1" && find shared server/Services/TutorialService.luau server/Services/TrainingService.luau server/Services/MachineVariantService.luau client/Controllers/TutorialController.luau client/Controllers/TutorialV4Controller.luau client/Controllers/TreadmillGoalController.luau client/Controllers/TrainingController.luau -name '*.luau' | sort) | awk -v root="$(cygpath -m "$1")" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }' | regler "$2"
		echo 'LES_SOURCES = SOURCES'
		cat "$T/monde.luau"
		tr -d '\r' < "$H/$suite"
		echo 'print(`{checks} vérification(s), {fails} échec(s)`)'
	} > "$3.luau"
	"$LUAU" "$(cygpath -w "$3.luau")" > "$3" 2>&1
}
total=0; failed=0
for p in $PASSES; do
	jouer "$ROOT/src" "$p" "$T/$p.out"
	line=$(grep -oE "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)" "$T/$p.out" | tail -1)
	if [ -z "$line" ]; then tail -15 "$T/$p.out" | cut -c1-400 | sed "s/^/[$p] /"; echo "[$p] arrêté avant la fin"; failed=$((failed + 1)); continue; fi
	if [ "${VERBOSE:-}" = 1 ]; then cat "$T/$p.out"; else grep -E "^ÉCHEC|^LISTE" "$T/$p.out" | head -80; fi
	echo "  $p : $line"
	total=$((total + ${line%% *})); line="${line#*, }"; failed=$((failed + ${line%% *}))
done
C=client/Controllers/TutorialV4Controller.luau
R=shared/TutorialV4.luau
K=shared/Config/Tutorial.luau
S=server/Services/TutorialService.luau
mutant() { # <règle cassée> <passe> <fichier> <perl>
	total=$((total + 1))
	rm -rf "$T/copie"; cp -r "$ROOT/src" "$T/copie"; perl -0777 -pi -e "$4" "$T/copie/$3"
	if cmp -s "$ROOT/src/$3" "$T/copie/$3"; then echo "ÉCHEC mutant sans effet : $1"; failed=$((failed + 1)); return; fi
	jouer "$T/copie" "$2" "$T/mutant.out"
	if grep -q "^ÉCHEC" "$T/mutant.out" && grep -qE "^[0-9]+ vérification" "$T/mutant.out"; then echo "  mutant rouge : $1 ($(grep -c '^ÉCHEC' "$T/mutant.out"))"; else echo "ÉCHEC mutant resté vert ou arrêté : $1 : $(tail -2 "$T/mutant.out" | cut -c1-300)"; failed=$((failed + 1)); fi
}
if [ "${MUTANTS:-1}" = 1 ]; then
	mutant "avancer ne fait jamais descendre" dev $C 's/V7S\.Net\.Client\.TrainLeave:Fire\(\)/local _ = 0/'
	mutant "le texte JUMP revient à l'étape 7" dev $C 's/ and not TutorialV4\.On\(Features, isDev, "TutoNoJump"\)//'
	mutant "JUMP OFF revient après le tuto" dev $S 's/onTreadmill and not auditOn\("TutoNoJump"\)/onTreadmill/'
	mutant "le joystick jamais lâché ne compte plus" regles $K 's/WalkOff = \{ HeldTime = 1 \}/WalkOff = { HeldTime = 9999 }/'
	mutant "monté en marchant, il redescend aussitôt" regles $K 's/WalkOff = \{ HeldTime = 1 \}/WalkOff = { HeldTime = 0 }/'
	mutant "avancer fait descendre pendant l'entraînement" regles $R 's/StepOnTreadmill = true, StayOnTreadmill = true, BackOnTreadmill/BackOnTreadmill/'
	mutant "un message fait descendre" regles $R 's/AfterTell1 = true, AfterTell2 = true, //'
	mutant "une demande à chaque passe" regles $C 's/V7S\.MatAt, V7S\.MatStill = clock, false -- pas/local _ = 0 -- pas/'
	mutant "allumé quoi qu il arrive" coupe $C 's/ or not TutorialV4\.On\(Features, isDev, "TutoNoJump"\) then/ then/'
fi
echo "$NAME : $total vérification(s), $failed échec(s)"
exit $((failed > 0 || total == 0))

#!/usr/bin/env bash
# Banc tutov5 (L-905 : Clément a joué le tuto du DEV le 14/12 ; Features.TutorialV5 et PlaceIncomeFlyOff, variantes Dev).
# Deux parties, attentes écrites à la main (littéraux) :
#   1. pure.luau : Shared/TutorialV4 (consignes du tuto v5 : RUN TO YOUR SHOP!, second vol guidé, TUTORIAL COMPLETE!),
#      Config/Tutorial.V5, interrupteurs, et branchements lus dans les sources (TutorialController : rectangle de toute la
#      boutique, décalage des écrans, flèche Pointer ; TutorialV4Controller : case de l'arme achetée ; GainController : le
#      « +$X/s » de la pose coupé) ;
#      L-905 correctif du 14/12 soir (TutorialV5Fix) : chevrons et flèche 3D (calcul de pose extrait de TutorialV4Controller),
#      rectangle et main posés d'après les AbsolutePosition (focusTopLeft extrait), hauteur réelle de la boutique, HUD allégé
#      (Controllers/UI/HudMask, HideParts), allumé et coupé ;
#   2. sim.luau : vrai TutorialService sur la mise en place du banc tutov4 (a28 jusqu'à « == A. », faux BotService d'a121,
#      bot-extra d'a124, pre.luau copié du banc tutov4), deux passes, le jeu d'aujourd'hui au DEV (tuto v4 et ses variantes,
#      catalogue v3, 2e colis boosté) :
#        « off » : TutorialV5 éteint : le tuto v4 d'aujourd'hui, exactement (GO INSIDE, ligne SAFE, fin en 8 s, aucun cadeau) ;
#        « on »  : TutorialV5 allumé : points 1, 2, 7 et 8 de L-905.
# Arbre sans TutorialV5 : « SAUTÉ ».
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then
	L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done
	if [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ]; then
		base="${LOCALAPPDATA:-$HOME/AppData/Local}"; command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
		L1="${NOTES_BANCS:-}"
		if [ -z "$L1" ]; then for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && L1="$d"; done; fi
	fi
	[ -f "$L1/sortie-lot1-banc/coupe.sh" ] && exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"
fi
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc tutov5"
if ! grep -q "TutorialV5 = " "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$NAME : SAUTÉ (arbre d'avant le tuto v5), 0 vérification(s), 0 échec(s)"
	exit 0
fi
NOTES="${NOTES_BANCS:-}"
if [ -z "$NOTES" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"; command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && NOTES="$d"; done
fi
A121="$NOTES/a121-banc"
A28="$NOTES/a169-banc/autres-bancs/a28"
A124="$NOTES/a124-banc"
for f in "$A28/stubs.luau" "$A28/ext.luau" "$A28/ext28.luau" "$A28/tests.luau" "$A121/bot.luau" "$A124/bot-extra.luau"; do
	[ -f "$f" ] || { echo "$NAME : mise en place introuvable ($f) : 0 vérification(s), 1 échec(s)"; exit 1; }
done
T="$(mktemp -d)"
trap '[ -n "${KEEP:-}" ] || rm -rf "$T"' EXIT
[ -n "${KEEP:-}" ] && echo "dossier gardé : $T"
total_c=0
total_f=0
run_one() { # $1 = étiquette, $2 = fichier assemblé, $3 = motif de la ligne de résumé
	local out line c f
	# 22/12 (L-977) : cadeau tôt coupé (TutorialGiftEarly) : ce banc garde la preuve du cadeau de la fin ; allumé : debut2212-banc.
	sed -i 's/^\tTutorialGiftEarly = true,/\tTutorialGiftEarly = false,/; s/^\tTutorialGiftEarlyDev = true,/\tTutorialGiftEarlyDev = false,/' "$2"
	out=$("$LUAU" "$(cygpath -w "$2")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "$3" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "$NAME : $1 arrêté avant la fin (erreur ci-dessus), 0 vérification(s), 1 échec(s)"
		total_f=$((total_f + 1))
		return
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" | sed "s/^/[$1] /" || true; fi
	c=$(printf '%s' "$line" | sed -E 's/.* ([0-9]+) vérification.*/\1/; s/^([0-9]+) vérification.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	total_c=$((total_c + c))
	total_f=$((total_f + f))
}

# 1. Partie pure.
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	for f in $(cd "$SRC" && find shared -name '*.luau' | sort) server/Services/TutorialService.luau client/Controllers/TutorialController.luau client/Controllers/TutorialGuideController.luau client/Controllers/TutorialV4Controller.luau client/Controllers/GainController.luau client/Controllers/UI/HudMask.luau; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"
		tr -d '\r' < "$SRC/$f"
		printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/pure.luau"
} > "$T/pure.luau"
run_one pur "$T/pure.luau" "^banc tutov5 \(pur\) : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$"
# 1 bis. Coupé (L-905, correctif du 14/12 soir) : les vérifications d'avant le correctif (pure.luau.avant-tutov5fix) passent
# toujours sur l'arbre d'aujourd'hui : le tuto v5 sans TutorialV5Fix ne change pas.
if [ -f "$H/pure.luau.avant-tutov5fix" ]; then
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		echo "SOURCES = {}"
		for f in $(cd "$SRC" && find shared -name '*.luau' | sort) server/Services/TutorialService.luau client/Controllers/TutorialController.luau client/Controllers/TutorialGuideController.luau client/Controllers/TutorialV4Controller.luau client/Controllers/GainController.luau; do
			printf 'SOURCES["%s"] = [==========[\n' "$f"
			tr -d '\r' < "$SRC/$f"
			printf '\n]==========]\n'
		done
		tr -d '\r' < "$H/pure.luau.avant-tutov5fix"
	} > "$T/pure-avant.luau"
	run_one "pur-coupé" "$T/pure-avant.luau" "^banc tutov5 \(pur\) : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$"
fi

# 2. Simulation du serveur, passes off et on.
FILES="shared server/Services/TutorialService.luau client/Controllers/TutorialController.luau"
for pass in off on; do
	OUT="$T/sim.$pass.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$A28/stubs.luau" "$A28/ext.luau" "$A28/ext28.luau"
		(cd "$SRC" && find $FILES -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		awk -v bot="$A121/bot.luau" -v extra="$A124/bot-extra.luau" -v pre="$H/pre.luau" '/^print\("== A\. Config\/Tutorial"\)/ { exit } /^-+ démarrage/ { while ((getline line < bot) > 0) print line; while ((getline line < extra) > 0) print line; while ((getline line < pre) > 0) print line } { print }' "$A28/tests.luau"
		echo "V5_PASS = \"$pass\""
		tr -d '\r' < "$H/sim.luau"
	} > "$OUT"
	# Comme le faux luau.exe « skiptuto » du lanceur : la mise en place simule Studio, le tuto doit se lancer sur un profil neuf.
	sed -i 's/^\tTutorialSkipInStudio = true,/\tTutorialSkipInStudio = false,/' "$OUT"
	# Le jeu d'aujourd'hui, partout (PROD et DEV) : tuto v3, 21 armes (ventouse), auras retirées, pas de boutique du bot. La coupe
	# du lot 1 (sortie-lot1-banc) les remet à leur valeur d'avant ; les deux passes les reprennent comme dans le jeu.
	sed -i 's/^\tTutorialV3 = false,/\tTutorialV3 = true,/; s/^\tWeaponsV2 = false,/\tWeaponsV2 = true,/; s/^\tAurasRemoved = false,/\tAurasRemoved = true,/; s/^\tBotShop = true,/\tBotShop = false,/' "$OUT"
	# Le tuto du DEV d'aujourd'hui dans les deux passes : tuto v4 et ses variantes, catalogue v3, 2e colis boosté (L-882).
	sed -i 's/^\tTutorialV4 = false,/\tTutorialV4 = true,/; s/^\tTutorialTrain5 = false,/\tTutorialTrain5 = true,/; s/^\tTutorialBatLater = false,/\tTutorialBatLater = true,/; s/^\tTutorialSpawnSafe = false,/\tTutorialSpawnSafe = true,/; s/^\tItemsV3 = false,/\tItemsV3 = true,/; s/^\tTutorialSecondBoxLuck = false,/\tTutorialSecondBoxLuck = true,/' "$OUT"
	# 22/12 : ces passes prouvent le palier v5 ; allumé partout depuis le 17/12 (f0cd3ef2, Cantin : plus aucune différence entre
	# DEV et PROD), il se coupe ici, la passe « on » le rallume. Les paliers d'après (v7, message du cadeau) : tutov7, tutogift.
	# Un nom absent du fichier est une erreur : la passe serait fausse sans le dire.
	for f in TutorialV5 TutorialV5Fix TutorialV7 TutorialGiftMessage TutorialDirectRoll TutorialSpawnCamera; do
		grep -qE "^\s$f = (true|false)," "$OUT" || { echo "$NAME : interrupteur $f introuvable : 0 vérification(s), 1 échec(s)"; total_f=$((total_f + 1)); }
		sed -i "s/^\t$f = true,/\t$f = false,/" "$OUT"
	done
	n=$(grep -cE "^\s(TutorialV4|TutorialTrain5|TutorialBatLater|TutorialSpawnSafe|ItemsV3|TutorialSecondBoxLuck) = true," "$OUT")
	[ "$n" -ge 6 ] || { echo "$NAME : passe $pass, interrupteurs du DEV pas allumés ($n/6) : 0 vérification(s), 1 échec(s)"; total_f=$((total_f + 1)); continue; }
	if [ "$pass" = "on" ]; then
		sed -i 's/^\tTutorialV5 = false,/\tTutorialV5 = true,/' "$OUT"
		grep -qE "^\sTutorialV5 = true," "$OUT" || { echo "$NAME : passe on, TutorialV5 pas allumé : 0 vérification(s), 1 échec(s)"; total_f=$((total_f + 1)); continue; }
	else
		grep -qE "^\sTutorialV5 = false," "$OUT" || { echo "$NAME : passe off, TutorialV5 pas éteint : 0 vérification(s), 1 échec(s)"; total_f=$((total_f + 1)); continue; }
	fi
	run_one "$pass" "$OUT" "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$"
done
echo "$NAME : $total_c vérification(s), $total_f échec(s)"
exit $((total_f > 0))

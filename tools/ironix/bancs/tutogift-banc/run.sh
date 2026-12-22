#!/usr/bin/env bash
# Banc tutogift (L-941 a, Cantin 16/12 ; Features.TutorialGiftMessage, TutorialGiftMessageDev) : après « TUTORIAL COMPLETE! »
# (4 s), le message du cadeau 4 s dans la barre du tuto (« YOU GOT A GALAXY PROJECTOR! », « +$91,506/s » en vert,
# « UNLOCKS IN 15 MIN », pop), puis la fin. Attentes écrites à la main (littéraux). Pas de « SAUTÉ » : arbre sans l'interrupteur,
# banc rouge.
#   1. pure.luau : Config/Tutorial.V5, interrupteur, Shared/TutorialV4 (GiftMessage, Grouped, Resolve allumé et coupé),
#      revenu de base du Galaxy Projector (Config/Formulas), branchements lus dans les sources (serveur, client) ;
#   2. sim.luau : vrai TutorialService sur la mise en place du banc tutov5 (a28 jusqu'à « == A. », faux BotService d'a121,
#      bot-extra d'a124, pre.luau du banc tutov5), le tuto du DEV d'aujourd'hui (v4, v5, v7 et leurs variantes), deux passes :
#        « off » : TutorialGiftMessage éteint : TUTORIAL COMPLETE! 4 s puis la fin, exactement comme avant ;
#        « on »  : allumé : TUTORIAL COMPLETE! 4 s, TutorialGift 4 s, puis la fin ; jamais de message sans l'objet.
# Passe coupée des bancs d'avant (tutov5, tutov7 sur une copie de src, interrupteur à false) : coupe.sh.
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète ; KEEP=1 : fichiers assemblés gardés
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc tutogift"
NOTES="${NOTES_BANCS:-}"
if [ -z "$NOTES" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"; command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && NOTES="$d"; done
fi
A121="$NOTES/a121-banc"
A28="$NOTES/a169-banc/autres-bancs/a28"
A124="$NOTES/a124-banc"
PRE="$ROOT/tools/ironix/bancs/tutov5-banc/pre.luau"
for f in "$A28/stubs.luau" "$A28/ext.luau" "$A28/ext28.luau" "$A28/tests.luau" "$A121/bot.luau" "$A124/bot-extra.luau" "$PRE"; do
	[ -f "$f" ] || { echo "$NAME : mise en place introuvable ($f) : 0 vérification(s), 1 échec(s)"; exit 1; }
done
grep -q "TutorialGiftMessage = " "$SRC/shared/Config/Features.luau" 2>/dev/null \
	|| { echo "$NAME : arbre sans TutorialGiftMessage : 0 vérification(s), 1 échec(s)"; exit 1; }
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
	for f in $(cd "$SRC" && find shared -name '*.luau' | sort) server/Services/TutorialService.luau client/Controllers/TutorialV4Controller.luau; do
		[ -f "$SRC/$f" ] || continue
		printf 'SOURCES["%s"] = [==========[\n' "$f"
		tr -d '\r' < "$SRC/$f"
		printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/pure.luau"
} > "$T/pure.luau"
run_one pur "$T/pure.luau" "^banc tutogift \(pur\) : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$"

# 2. Simulation du serveur, passes off et on.
FILES="shared server/Services/TutorialService.luau client/Controllers/TutorialController.luau"
for pass in off on; do
	OUT="$T/sim.$pass.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$A28/stubs.luau" "$A28/ext.luau" "$A28/ext28.luau"
		(cd "$SRC" && find $FILES -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		awk -v bot="$A121/bot.luau" -v extra="$A124/bot-extra.luau" -v pre="$PRE" '/^print\("== A\. Config\/Tutorial"\)/ { exit } /^-+ démarrage/ { while ((getline line < bot) > 0) print line; while ((getline line < extra) > 0) print line; while ((getline line < pre) > 0) print line } { print }' "$A28/tests.luau"
		echo "GIFT_PASS = \"$pass\""
		tr -d '\r' < "$H/sim.luau"
	} > "$OUT"
	# Comme le faux luau.exe « skiptuto » du lanceur : la mise en place simule Studio, le tuto doit se lancer sur un profil neuf.
	sed -i 's/^\tTutorialSkipInStudio = true,/\tTutorialSkipInStudio = false,/' "$OUT"
	# Le jeu d'aujourd'hui partout et le tuto du DEV dans les deux passes (v4 et ses variantes, catalogue v3, 2e colis boosté,
	# tuto v5 et v7) : comme les bancs tutov5 et tutov7.
	sed -i 's/^\tTutorialV3 = false,/\tTutorialV3 = true,/; s/^\tWeaponsV2 = false,/\tWeaponsV2 = true,/; s/^\tAurasRemoved = false,/\tAurasRemoved = true,/; s/^\tBotShop = true,/\tBotShop = false,/' "$OUT"
	sed -i 's/^\tTutorialV4 = false,/\tTutorialV4 = true,/; s/^\tTutorialTrain5 = false,/\tTutorialTrain5 = true,/; s/^\tTutorialBatLater = false,/\tTutorialBatLater = true,/; s/^\tTutorialSpawnSafe = false,/\tTutorialSpawnSafe = true,/; s/^\tItemsV3 = false,/\tItemsV3 = true,/; s/^\tTutorialSecondBoxLuck = false,/\tTutorialSecondBoxLuck = true,/; s/^\tTutorialV5 = false,/\tTutorialV5 = true,/; s/^\tTutorialV7 = false,/\tTutorialV7 = true,/' "$OUT"
	# 22/12 : message allumé partout depuis le 17/12 (f0cd3ef2, Cantin : plus aucune différence entre DEV et PROD) : coupé ici, la
	# passe « on » le rallume.
	# Un nom absent du fichier est une erreur : la passe serait fausse sans le dire.
	for f in TutorialGiftMessage; do
		grep -qE "^\s$f = (true|false)," "$OUT" || { echo "$NAME : interrupteur $f introuvable : 0 vérification(s), 1 échec(s)"; total_f=$((total_f + 1)); }
		sed -i "s/^\t$f = true,/\t$f = false,/" "$OUT"
	done
	n=$(grep -cE "^\s(TutorialV4|TutorialTrain5|TutorialBatLater|TutorialSpawnSafe|ItemsV3|TutorialSecondBoxLuck|TutorialV5|TutorialV7) = true," "$OUT")
	[ "$n" -ge 8 ] || { echo "$NAME : passe $pass, interrupteurs du DEV pas allumés ($n/8) : 0 vérification(s), 1 échec(s)"; total_f=$((total_f + 1)); continue; }
	if [ "$pass" = "on" ]; then
		sed -i 's/^\tTutorialGiftMessage = false,/\tTutorialGiftMessage = true,/' "$OUT"
		grep -qE "^\sTutorialGiftMessage = true," "$OUT" || { echo "$NAME : passe on, TutorialGiftMessage pas allumé : 0 vérification(s), 1 échec(s)"; total_f=$((total_f + 1)); continue; }
	elif ! grep -qE "^\sTutorialGiftMessage = false," "$OUT"; then
		echo "$NAME : passe off, TutorialGiftMessage pas éteint : 0 vérification(s), 1 échec(s)"; total_f=$((total_f + 1)); continue
	fi
	run_one "$pass" "$OUT" "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$"
done
echo "$NAME : $total_c vérification(s), $total_f échec(s)"
exit $((total_f > 0))

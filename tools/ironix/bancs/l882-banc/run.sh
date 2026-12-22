#!/usr/bin/env bash
# Banc l882 (14/12, L-882 tranché par Clément le 13/12 soir, réponse 1 de L-892 ; Features.TutorialSecondBoxLuck et
# TutorialSecondBoxLuckDev, Config/Tutorial.SecondBoxLuck) : 1er colis du tuto = Jelly Double-Decker (inchangé), 2e colis
# (« STEAL ANOTHER ITEM ») = tirage boosté, une seule fois par profil ; 3e colis et joueurs hors tuto à la chance normale.
# Vrai TutorialService (et vrai TutorialController) sur la mise en place du banc tutov4 (copie a169 du banc a28 jusqu'à
# « == A. », faux BotService d'a121, bot-extra d'a124, pre.luau de tutov4-banc), deux passes :
#   « off » : TutorialSecondBoxLuck et sa variante Dev à false : l'accroche de chance rend ce qu'elle rendait avant ;
#   « on »  : TutorialSecondBoxLuck à true : ×10 au 2e colis seulement.
# Les deux passes jouent le jeu d'aujourd'hui (tuto v3 puis v4 avec ses interrupteurs, comme la passe on de tutov4).
# Attentes en littéraux (1,5 ; 10 ; Z2_BusEnGelatine ; chances de la zone 1 chiffrées à la main dans le rapport).
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète ; KEEP=1 : garder les fichiers assemblés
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
NAME="banc l882"
F="$SRC/shared/Config/Features.luau"
if ! grep -q "TutorialSecondBoxLuck = " "$F" 2>/dev/null; then
	echo "$NAME : SAUTÉ (arbre d'avant L-882), 0 vérification(s), 0 échec(s)"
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
PRE="$H/../tutov4-banc/pre.luau"
for f in "$A28/stubs.luau" "$A28/ext.luau" "$A28/ext28.luau" "$A28/tests.luau" "$A121/bot.luau" "$A124/bot-extra.luau" "$PRE"; do
	[ -f "$f" ] || { echo "$NAME : mise en place introuvable ($f) : 0 vérification(s), 1 échec(s)"; exit 1; }
done
T="$(mktemp -d)"
trap '[ -n "${KEEP:-}" ] || rm -rf "$T"' EXIT
[ -n "${KEEP:-}" ] && echo "dossier gardé : $T"
total_c=0
total_f=0

# 0. Valeurs livrées (lues dans le fichier, en littéraux) : allumé en PROD et dans le jeu DEV (17/12, f0cd3ef2, Cantin :
# « je ne veux plus aucune différence entre dev et prod »).
static_c=0
static_f=0
for want in "^\sTutorialSecondBoxLuck = true," "^\sTutorialSecondBoxLuckDev = true," ; do
	static_c=$((static_c + 1))
	if ! tr -d '\r' < "$F" | grep -qE "$want"; then echo "ÉCHEC : Features : ligne attendue $want"; static_f=$((static_f + 1)); fi
done
static_c=$((static_c + 1))
if ! tr -d '\r' < "$SRC/shared/Config/Tutorial.luau" | grep -qE "^\sSecondBoxLuck = 10,"; then echo "ÉCHEC : Config/Tutorial : SecondBoxLuck = 10 attendu"; static_f=$((static_f + 1)); fi
static_c=$((static_c + 1))
if ! tr -d '\r' < "$SRC/shared/Config/Tutorial.luau" | grep -qE "^\sShelfLuck = 1\.5,"; then echo "ÉCHEC : Config/Tutorial : ShelfLuck = 1.5 (1er colis) inchangé attendu"; static_f=$((static_f + 1)); fi
total_c=$((total_c + static_c))
total_f=$((total_f + static_f))

run_one() { # $1 = étiquette, $2 = fichier assemblé
	local out line c f
	out=$("$LUAU" "$(cygpath -w "$2")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "$NAME : $1 arrêté avant la fin (erreur ci-dessus), 0 vérification(s), 1 échec(s)"
		total_f=$((total_f + 1))
		return
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" | sed "s/^/[$1] /" || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérification.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $1 : $c contrôles, $f raté(s)"
	total_c=$((total_c + c))
	total_f=$((total_f + f))
}

FILES="shared server/Services/TutorialService.luau client/Controllers/TutorialController.luau"
for pass in off on; do
	OUT="$T/sim.$pass.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$A28/stubs.luau" "$A28/ext.luau" "$A28/ext28.luau"
		(cd "$SRC" && find $FILES -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		awk -v bot="$A121/bot.luau" -v extra="$A124/bot-extra.luau" -v pre="$PRE" '/^print\("== A\. Config\/Tutorial"\)/ { exit } /^-+ démarrage/ { while ((getline line < bot) > 0) print line; while ((getline line < extra) > 0) print line; while ((getline line < pre) > 0) print line } { print }' "$A28/tests.luau"
		echo "L882_PASS = \"$pass\""
		tr -d '\r' < "$H/sim.luau"
	} > "$OUT"
	# Comme tutov4 : la mise en place simule Studio, le tuto doit se lancer sur un profil neuf ; le jeu d'aujourd'hui (tuto v3,
	# 21 armes, auras retirées, pas de boutique du bot, tuto v4 et ses interrupteurs).
	sed -i 's/^\tTutorialSkipInStudio = true,/\tTutorialSkipInStudio = false,/' "$OUT"
	sed -i 's/^\tTutorialV3 = false,/\tTutorialV3 = true,/; s/^\tWeaponsV2 = false,/\tWeaponsV2 = true,/; s/^\tAurasRemoved = false,/\tAurasRemoved = true,/; s/^\tBotShop = true,/\tBotShop = false,/' "$OUT"
	sed -i 's/^\tTutorialV4 = false,/\tTutorialV4 = true,/; s/^\tTutorialTrain5 = false,/\tTutorialTrain5 = true,/; s/^\tTutorialBatLater = false,/\tTutorialBatLater = true,/; s/^\tTutorialSpawnSafe = false,/\tTutorialSpawnSafe = true,/' "$OUT"
	# Catalogue v3 (ItemsV3, partout depuis a497 ; la coupe du lot 1 le remet à false) : l'objet du tuto est le Jelly Double-Decker.
	sed -i 's/^\tItemsV3 = false,/\tItemsV3 = true,/' "$OUT"
	# 23/12 : la fin du tuto v4, sans les paliers d'après, allumés partout depuis le 17/12 (f0cd3ef2) : avec le v7 le tuto continue
	# jusqu'au second vol, et le cadeau (22/12) écrit aussi dans Tutorial.Gifts. Le ×10 au second vol du v5 est prouvé par le banc
	# tutov5 (sim, (7)). Un nom absent du fichier est une erreur : la passe serait fausse sans le dire.
	for f in TutorialV5 TutorialV5Fix TutorialV7 TutorialGiftMessage TutorialGiftEarly; do
		grep -qE "^\s$f = (true|false)," "$OUT" || { echo "$NAME : interrupteur $f introuvable : 0 vérification(s), 1 échec(s)"; total_f=$((total_f + 1)); }
		sed -i "s/^\t$f = true,/\t$f = false,/" "$OUT"
	done
	if [ "$pass" = "on" ]; then
		sed -i 's/^\tTutorialSecondBoxLuck = false,/\tTutorialSecondBoxLuck = true,/' "$OUT"
		n=$(grep -cE "^\sTutorialSecondBoxLuck = true," "$OUT")
	else
		sed -i 's/^\tTutorialSecondBoxLuck = true,/\tTutorialSecondBoxLuck = false,/; s/^\tTutorialSecondBoxLuckDev = true,/\tTutorialSecondBoxLuckDev = false,/' "$OUT"
		n=$(grep -cE "^\sTutorialSecondBoxLuck(Dev)? = false," "$OUT")
		[ "$n" -ge 2 ] && n=1 || n=0
	fi
	[ "$n" -ge 1 ] || { echo "$NAME : passe $pass, interrupteur pas posé : 0 vérification(s), 1 échec(s)"; total_f=$((total_f + 1)); continue; }
	run_one "$pass" "$OUT"
done
echo "$NAME : $total_c vérification(s), $total_f échec(s)"
exit $((total_f > 0))

#!/usr/bin/env bash
# devprod (11/12, DEV = PROD, Cantin) : ce banc suppose les interrupteurs de main d'avant l'alignement ; il tourne sur une copie de src où le relevé tools/ironix/sortie-v1-candidate.changements.tsv est remis à main (sortie-lot1-banc/coupe.sh) ; arbre sans relevé : tel quel.
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc a705 (02/12, L-705 : passant pirate de la zone 2, sans caddie). Vrais PasserbyService,
# Npc/NpcAvoid, Config (Passerby, Features, Witness, DeepFreeze), Contract (Animations, Find) ; faux Roblox propre
# (harness.luau, repris du harnais a100 des témoins, avec vrais CFrame, Clone, PivotTo, soudure, groupes de collision).
# Parties (cri du pirate à la casse, 11/12 : on, noshout, loin, Shout absente)
# Six parties, chacune dans son propre luau : off (PROD : rien), on (DEV : 3 passants, caddie soudé, balade, Look, Flee,
# nuit, collisions, pauses), noassets, nocircuit, noanchor (une ligne et rien d'autre), noflee (Walk accélérée).
# « SAUTÉ » sans PasserbyService (avant a705).
set -u
H="$(cd "$(dirname "$0")" && pwd)"
A590="${A590:-C:/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3/a590-banc}"
ROOT="${1:-/f/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc a705"
if [ ! -f "$SRC/server/Services/PasserbyService.luau" ]; then
	echo "$NAME (passants) : SAUTÉ, pas de PasserbyService : 0 vérification(s), 0 échec(s)"
	exit 0
fi
FILES="server/Services/PasserbyService.luau server/Services/Npc/NpcAvoid.luau"
for m in DeepFreeze Features Passerby Witness; do FILES="$FILES shared/Config/$m.luau"; done
for m in Animations Find; do FILES="$FILES shared/Contract/$m.luau"; done
FILES="$FILES shared/Anim/MarkerSounds.luau"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
total=0; fails=0
for part in off on cut noshout nomodel noprops; do
	OUT="$TMP/$part.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		echo "PART = \"$part\""
		if [ "$part" = "off" ]; then echo "IS_DEV_START = false"; else echo "IS_DEV_START = true"; fi
		echo "SOURCES = {}"
		printf '%s\n' $FILES | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		if [ "$part" = "cut" ]; then echo 'SOURCES["shared/Config/Features.luau"] = (string.gsub(SOURCES["shared/Config/Features.luau"], "PassersbyZ2Dev = true", "PassersbyZ2Dev = false"))'; fi
		if [ "$part" = "noshout" ]; then echo 'SOURCES["shared/Config/Features.luau"] = (string.gsub(SOURCES["shared/Config/Features.luau"], "PasserbyShoutOnBreakDev = true", "PasserbyShoutOnBreakDev = false"))'; fi
		tr -d '\r' < "$A590/harness.luau"
		echo "IS_DEV = IS_DEV_START"
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^$NAME $part : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "$NAME $part : arrêté avant la fin (erreur ci-dessus)"
		fails=$((fails + 1))
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; fi
	echo "$line"
	c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/'); f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	total=$((total + c)); fails=$((fails + f))
done
echo "$NAME (passants) : $total vérification(s), $fails échec(s)"
exit $((fails > 0))

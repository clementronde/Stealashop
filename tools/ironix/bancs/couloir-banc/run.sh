#!/usr/bin/env bash
# devprod (11/12, DEV = PROD, Cantin) : ce banc suppose les interrupteurs de main d'avant l'alignement ; il tourne sur une copie de src où le relevé tools/ironix/sortie-v1-candidate.changements.tsv est remis à main (sortie-lot1-banc/coupe.sh) ; arbre sans relevé : tel quel.
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc hors Studio de la vitesse réelle du couloir (Cantin 10/12 : « ×2,67, couloir seulement » ; Features.CorridorSpeedScale
# / CorridorSpeedScaleDev, Balance CORRIDOR_SPEED_SCALE = 2 452 / 918) :
#   1. config : les vraies tables de src/shared/Config (chargeur du simulateur), coupé (arbre tel quel) puis allumé (copie) :
#      marche, porteur, vigiles de jour, policier, vigiles de nuit, conducteur, poursuite × 2,671 (RushBrake × 2,671²) ; zone
#      safe, magasins, garde du corps, plancher de l'anti-triche, distances, durées et Speed affichée inchangés ;
#   2. couloir / couloiroff : vrais StatsService, AntiCheatService… (harnais a426 + magasin TEST de storespeed, échelle 1
#      d'a198) : dans la rue la marche × 2,671, dans la zone safe et dans un magasin PNJ la vitesse d'avant, aucune
#      détection aux passages ; coupé : facteur 1.
# « SAUTÉ » sur un arbre sans Features.CorridorSpeedScale.
#   bash run.sh [racine du dépôt]   VERBOSE=1 : lignes ok ; NOTES_BANCS=<dossier des notes de bancs> pour forcer
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
if [ -z "${NOTES_BANCS:-}" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && NOTES_BANCS="$d"
	done
fi
export NOTES_BANCS
if ! grep -q "CorridorSpeedScale = " "$ROOT/src/shared/Config/Features.luau" 2>/dev/null; then
	echo "banc couloir (vitesse réelle du couloir) : SAUTÉ, Features.CorridorSpeedScale absent (0 vérification(s), 0 échec(s))"
	exit 0
fi
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# 1. config
mkdir -p "$TMP/on"
cp -r "$ROOT/src" "$TMP/on/src"
sed -i -E 's/^(\t)CorridorSpeedScale = false,/\1CorridorSpeedScale = true,/' "$TMP/on/src/shared/Config/Features.luau"
emit() {
	awk -v key="$1" '{ sub(/\r$/, ""); lines = lines $0 "\n" } END { printf "SOURCES[\"%s\"] = [==========[\n%s]==========]\n", key, lines }' "$2"
}
assemble() { # <src> <fichier .luau> [préambule]
	local src="$1"
	{
		echo "--!nocheck"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		echo "SOURCES = {}"
		echo 'OPTIONS = { Graines = 1, Heures = 1, Rapport = "v2", Court = true }'
		for f in "$src"/shared/Config/*.luau; do emit "Config/$(basename "$f" .luau)" "$f"; done
		emit "Format" "$src/shared/Format.luau"
		tr -d '\r' < "$ROOT/tools/ironix/equilibrage/chargeur.luau" | grep -v '^charge(if OPTIONS'
		if [ -n "${3:-}" ]; then cat "$3"; fi
		tr -d '\r' < "$H/tests.config.luau"
	} > "$2"
}
assemble "$ROOT/src" "$TMP/off.luau"
"$LUAU" "$(cygpath -w "$TMP/off.luau")" > "$TMP/off.txt" 2>&1
if ! grep -q "^FACTOR_OFF = " "$TMP/off.txt"; then
	tail -20 "$TMP/off.txt"
	echo "banc couloir : passage coupé arrêté avant la fin (erreur ci-dessus) : 1 vérification(s), 1 échec(s)"
	exit 1
fi
tr -d '\r' < "$TMP/off.txt" | sed -n '/^OFF = {$/,/^FACTOR_OFF = /p' > "$TMP/off.lua"
assemble "$TMP/on/src" "$TMP/on.luau" "$TMP/off.lua"
"$LUAU" "$(cygpath -w "$TMP/on.luau")" > "$TMP/on.txt" 2>&1
line1=$(grep -E "^banc couloir \(config\) : [0-9]+ vérification" "$TMP/on.txt" | tail -1)
if [ -z "$line1" ]; then
	tail -20 "$TMP/on.txt"
	c1=1; f1=1
	echo "  config : arrêté avant la fin (erreur ci-dessus)"
else
	grep -E "ÉCHEC|^  ok" "$TMP/on.txt" || true
	if [ -n "${COULOIR_TABLE:-}" ]; then grep "^TABLE" "$TMP/on.txt" | cut -f2- > "$COULOIR_TABLE"; fi
	c1=$(printf '%s' "$line1" | sed -E 's/.* : ([0-9]+) vérification.*/\1/')
	f1=$(printf '%s' "$line1" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  config : $c1 contrôles, $f1 raté(s)"
fi

# 2. couloir / couloiroff (harnais a426, échelle 1 d'a198, comme le banc storespeed)
out2=$(bash "$NOTES_BANCS/a198-banc/echelle1.sh" "$H/etape1.sh" repo "$ROOT" 2>&1)
printf '%s\n' "$out2" | grep -vE "^banc couloir \(joueurs\)" || true
line2=$(printf '%s\n' "$out2" | grep -E "^banc couloir \(joueurs\) : [0-9]+ vérification" | tail -1)
if [ -z "$line2" ]; then
	c2=1; f2=1
else
	c2=$(printf '%s' "$line2" | sed -E 's/.* : ([0-9]+) vérification.*/\1/')
	f2=$(printf '%s' "$line2" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
fi
echo "banc couloir (vitesse réelle du couloir) : $((c1 + c2)) vérification(s), $((f1 + f2)) échec(s)"
exit $(((f1 + f2) > 0))

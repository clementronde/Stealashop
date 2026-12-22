#!/usr/bin/env bash
# Banc zone2easy (14/12, Cantin : « tu réduis la difficulté de la zone 2, juste la zone 2 ») : Features.Zone2Easy /
# Zone2EasyDev (Config/Zones, ZONE2_EASY). Vrais modules de src/shared dans un faux arbre ; interrupteurs du fichier, puis
# texte du fichier changé dans le banc. Coupé : les zones 1 à 6 d'avant, au nombre près ; allumé : zone 2 à 15K / 2 / 54 (Cantin 17/12 ; avant 30) et
# chaque chiffre des panneaux strictement croissant z1 < z2 < z3. Attendus écrits ici en dur (jamais recalculés avec la
# formule du jeu).
# Usage : bash run.sh <racine du dépôt>   VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
OUT="$(mktemp -d)/zone2easy.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	(cd "$SRC" && find shared -name '*.luau' | sort) | while read -r f; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$SRC/$f"; printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
# 22/12 (L-979) : Zone2Sign, Zone3Sign et Zone4Sign coupés : ce banc garde la preuve des 15K, 1,6M et 170M d'avant ; allumés (3 000, 300 000 et 60 M, rampe) : debut2212-banc.
sed -i 's/^\tZone2Sign = true,/\tZone2Sign = false,/; s/^\tZone2SignDev = true,/\tZone2SignDev = false,/; s/^\tZone3Sign = true,/\tZone3Sign = false,/; s/^\tZone3SignDev = true,/\tZone3SignDev = false,/; s/^\tZone4Sign = true,/\tZone4Sign = false,/; s/^\tZone4SignDev = true,/\tZone4SignDev = false,/' "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error|Error" || true; fi
line=$(printf '%s\n' "$out" | grep -E "^banc zone2easy : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -25; echo "banc zone2easy : arrêté avant la fin : 0 vérification(s), 1 échec(s)"; exit 1; fi
echo "$line"
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
exit $((f > 0))

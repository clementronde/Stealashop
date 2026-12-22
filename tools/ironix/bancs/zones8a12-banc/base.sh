#!/usr/bin/env bash
# Éteint = la révision d'avant (ed8186fb par défaut) : tout Config, le contrat, et ce que les règles calculent (prix, gains, revenus,
# chances du rayon, cotes) pour les zones 1 à 6, vidés dans un texte puis comparés, DEV et PROD. Les différences voulues sont listées
# dans VOULU ; toute autre ligne est un échec.   bash base.sh [racine] [révision]
set -u
H="$(cd "$(dirname "$0")" && pwd)"; ROOT="${1:-$(cd "$H/../../../.." && pwd)}"; REV="${2:-ed8186fb}"
LUAU="$HOME/.rokit/bin/luau.exe"; NAME="banc zones8a12 base"
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
mkdir -p "$T/avant" "$T/apres"
git -C "$ROOT" archive "$REV" src | tar -x -C "$T/avant" || { echo "$NAME : révision $REV introuvable : 0 vérification(s), 1 échec(s)"; exit 1; }
cp -r "$ROOT/src" "$T/apres/src"
for side in avant apres; do
	{
		echo "--!nocheck"; echo "VERBOSE = false"; echo "SOURCES = {}"
		(cd "$T/$side/src" && find shared -name '*.luau' | sort) | while read -r f; do
			printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$T/$side/src/$f"; printf '\n]==========]\n'
		done
		tr -d '\r' < "$H/tests.luau" | sed '/^-- Attendus par zone/,$d'
		tr -d '\r' < "$H/vide.luau"
	} > "$T/$side.luau"
	"$LUAU" "$(cygpath -w "$T/$side.luau")" 2>&1 | tr -d '\r' > "$T/$side.txt"
	tail -1 "$T/$side.txt" | grep -q "^FIN$" || { tail -5 "$T/$side.txt"; echo "$NAME : $side pas vidé : 0 vérification(s), 1 échec(s)"; exit 1; }
done
VOULU='Models\.(Item|List\.[0-9]+)\.Tolerated\.ITM_Z(8|9|1[0-2])_|Items\.OtherAssets\.ITM_Z(8|9|1[0-2])_|(Features|Defaults)\.Zone(8|9|1[0-2])(Dev)? = false|\.Exclude\.[0-9]+ = "?(Secret|Divine)|Contract/Attributes\.Zone\.Max = |Lockpick\.OnOpen\.ZoneUnits\.(8|9|1[0-2]) = |ZoneDisplay\.(Luck|Odds)Bounds\.(8|9|1[0-2])\.|BoxModel\.ByZone\.(8|9|1[0-2])\.|Contract/UI\.Screens\.22\.Elements\.[45]\.|Formulas\.ZoneSpeedBonus = '
diff "$T/avant.txt" "$T/apres.txt" | grep '^[<>]' > "$T/diff.txt"
grep -Ev "$VOULU" "$T/diff.txt" | head -40
n=$(wc -l < "$T/apres.txt" | tr -d ' '); bad=$(grep -Evc "$VOULU" "$T/diff.txt")
echo "différences voulues : $(grep -Ec "$VOULU" "$T/diff.txt")"
echo "$NAME : $n vérification(s), $bad échec(s)"; exit $((bad > 0))

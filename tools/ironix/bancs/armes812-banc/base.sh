#!/usr/bin/env bash
# Zones 8 à 12 éteintes = la révision d'avant L-993 (36eb4d65 par défaut) : tout Config, le contrat, prix, gains et chances, en DEV et
# en PROD, vidés dans un texte (vide.luau du banc zones8a12) puis comparés. Seule différence voulue : les 20 noms au contrat.
#   bash base.sh [racine] [révision]
set -u
H="$(cd "$(dirname "$0")" && pwd)"; ROOT="${1:-$(cd "$H/../../../.." && pwd)}"; REV="${2:-36eb4d65}"; Z="$H/../zones8a12-banc"
LUAU="$HOME/.rokit/bin/luau.exe"; NAME="banc armes812 base"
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
		tr -d '\r' < "$Z/tests.luau" | sed '/^-- Attendus par zone/,$d'
		tr -d '\r' < "$Z/vide.luau"
	} > "$T/$side.luau"
	"$LUAU" "$(cygpath -w "$T/$side.luau")" 2>&1 | tr -d '\r' > "$T/$side.txt"
	tail -1 "$T/$side.txt" | grep -q "^FIN$" || { tail -5 "$T/$side.txt"; echo "$NAME : $side pas vidé : 0 vérification(s), 1 échec(s)"; exit 1; }
done
diff "$T/avant.txt" "$T/apres.txt" | grep '^[<>]' > "$T/diff.txt"
VOULU='^> (DEV|PROD) Contract/Animations\.Player\.[0-9]+\.'
grep -Ev "$VOULU" "$T/diff.txt" | head -40
names=$(grep -E "$VOULU" "$T/diff.txt" | grep -c '\.Name = '); bad=$(grep -Evc "$VOULU" "$T/diff.txt")
echo "noms ajoutés au contrat : $names (40 attendus : 20 en DEV, 20 en PROD)"
[ "$names" = "40" ] || bad=$((bad + 1))
grep -q "^PROD Tools\.List\.21\.Id = \"MagmaHammer\"" "$T/apres.txt" || { echo "ÉCHEC : Config/Tools pas vidé"; bad=$((bad + 1)); }
echo "$NAME : $(wc -l < "$T/apres.txt" | tr -d ' ') vérification(s), $bad échec(s)"; exit $((bad > 0))

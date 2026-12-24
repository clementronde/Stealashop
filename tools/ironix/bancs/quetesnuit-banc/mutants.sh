#!/usr/bin/env bash
# Mutants du banc quetesnuit : chaque règle du vrai code cassée une par une (liste : MUTANTS de monde.luau, et profil.luau), rejouée
# sur le scénario qui la garde ; chacun doit rougir. Quatre à la fois.
#   bash mutants.sh [racine du dépôt] [mutants…]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(cd "$H/../../../.." && pwd)}"; ROOT="${ROOT%/src}"; shift || true
NAME="banc quetesnuitmut (mutants des quêtes de nuit)"
if ! grep -q "	NightQuests = " "$ROOT/src/shared/Config/Features.luau" 2>/dev/null; then
	echo "$NAME : SAUTÉ, pas de Features.NightQuests : 0 vérification(s), 0 échec(s)"; exit 0
fi
MUTANTS="${*:-$(tr -d '\r' < "$H/monde.luau" | sed -n '/^local MUTANTS = {/,/^}/p' | grep -oE '^	[a-z0-9]+ = \{' | tr -d ' ={\t') profilsauve profilecrit profilcoupe}"
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
for m in $MUTANTS; do
	bash "$H/run.sh" "$ROOT" "mut-$m" > "$T/$m" 2>&1 &
	while [ "$(jobs -rp | wc -l)" -ge 4 ]; do wait -n || true; done
done
wait
total=0; fails=0
for m in $MUTANTS; do
	total=$((total + 1))
	if grep -q "mutant mut-$m : rouge comme attendu" "$T/$m"; then grep "mutant mut-" "$T/$m"; else fails=$((fails + 1)); grep -v "^banc" "$T/$m" | tail -12; echo "  ÉCHEC $m : pas rouge"; fi
done
echo "$NAME : $total vérification(s), $fails échec(s)"
exit $((fails > 0))

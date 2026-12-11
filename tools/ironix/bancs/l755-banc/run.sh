#!/usr/bin/env bash
# Banc l755 (11/12, L-755 point 1 : compteur « 1 IN N » qui monte en continu pendant le défilement d'objets,
# Features.UnboxOddsCountUp / UnboxOddsCountUpDev). Vrais Config (Features, LiveFeatures, Unbox, Formulas…) et
# Shared/UnboxPlan (interrupteur coupé et allumé) ; compteur simulé image par image sur de vrais plans de défilement
# (UnboxPlan.roll, avec et sans feinte) ; textes de Reveal/Unbox. Échoue avant L-755 (ni countAnchors ni countAt).
# Usage : bash run.sh <racine du dépôt>
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
OUT="$(mktemp -d)/l755.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	for f in shared/Config/DeepFreeze.luau shared/Config/Rarities.luau shared/Config/Features.luau shared/Config/LiveFeatures.luau shared/Config/Reveal.luau shared/Config/Unbox.luau shared/Config/Formulas.luau shared/UnboxPlan.luau client/Controllers/Reveal/Unbox.luau; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"
		tr -d '\r' < "$ROOT/src/$f"
		printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error|Error" || true; fi
line=$(printf '%s\n' "$out" | grep -E "^banc l755 : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -25; echo "banc l755 : arrêté avant la fin : 0 vérification(s), 1 échec(s)"; exit 1; fi
echo "$line"
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
exit $((f > 0))

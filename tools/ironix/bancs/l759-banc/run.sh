#!/usr/bin/env bash
# Banc l759 (11/12, L-759 : la révélation « façon œuf » de L-706 jamais vue par Clément). Sans animation Grow<Classe>
# (jamais faite, L-520), Grow → Top durait le repli Config/Reveal.Fallback.GrowTime (0,8 / 1,6 / 2,4 s) : 1 ou 2 étapes du
# poids, ni paliers ni ressorts. Vrais Config/Reveal, Config/Unbox (RevealVfx.GrowWindow), Reveal/Logic, Reveal/GrowPlan et
# Reveal/RevealGrow : chronologie de repli rallongée, étapes et paliers joués par RevealGrow entre Grow et Top (boucle des
# marqueurs de repli de RevealController.stepStage), budgets des plafonds ; textes de RevealController. Échoue avant L-759.
# Usage : bash run.sh <racine du dépôt>
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
D="$(mktemp -d)"
trap 'rm -rf "${D:?}"' EXIT
OUT="$D/l759.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	for f in shared/Config/DeepFreeze.luau shared/Config/Rarities.luau shared/Config/Reveal.luau shared/Config/Unbox.luau client/Controllers/Reveal/Logic.luau client/Controllers/Reveal/GrowPlan.luau client/Controllers/Reveal/RevealGrow.luau client/Controllers/RevealController.luau; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"
		tr -d '\r' < "$ROOT/src/$f"
		printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|INFO|error|Error" || true; fi
line=$(printf '%s\n' "$out" | grep -E "^banc l759 : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -25; echo "banc l759 : arrêté avant la fin : 0 vérification(s), 1 échec(s)"; exit 1; fi
echo "$line"
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
exit $((f > 0))

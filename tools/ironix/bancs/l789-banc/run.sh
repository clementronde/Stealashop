#!/usr/bin/env bash
# Banc l789 (12/12, L-789 : c'est la caisse qui grandit, pas l'objet ; Features.RevealOnCrate / RevealOnCrateDev ;
# Config/Unbox.Crate). Vrais Config/Features, LiveFeatures, Unbox, Reveal, Rarities, Shared/UnboxPlan (interrupteur coupé
# et allumé), Reveal/GrowPlan et Reveal/RevealGrow (billboard du colis puis de l'objet) ; croissance du colis de
# Reveal/Unbox exécutée sur de faux objets (montée sur le colis, tenue, éclatement ; coupé : L-725 telle quelle) ;
# branchements de RevealController et Contract/UI relus. Échoue avant L-789 (ni Config/Unbox.Crate ni UnboxPlan.crate*).
# Usage : bash run.sh <racine du dépôt>   VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
D="$(mktemp -d)"
trap 'rm -rf "${D:?}"' EXIT
OUT="$D/l789.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	for f in shared/Config/DeepFreeze.luau shared/Config/Rarities.luau shared/Config/Features.luau shared/Config/LiveFeatures.luau \
		shared/Config/Reveal.luau shared/Config/Unbox.luau shared/Contract/UI.luau shared/UnboxPlan.luau \
		client/Controllers/Reveal/Unbox.luau client/Controllers/Reveal/GrowPlan.luau client/Controllers/Reveal/RevealGrow.luau \
		client/Controllers/RevealController.luau; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"
		[ -f "$ROOT/src/$f" ] && tr -d '\r' < "$ROOT/src/$f"
		printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error|Error" || true; fi
line=$(printf '%s\n' "$out" | grep -E "^banc l789 : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -25; echo "banc l789 : arrêté avant la fin : 0 vérification(s), 1 échec(s)"; exit 1; fi
echo "$line"
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
exit $((f > 0))

#!/usr/bin/env bash
# Banc unboxcamera (12/12, L-768 : mise en scène de l'ouverture du colis, VFX-005 essai 4 ; L-772 point 2 : colis agrandis).
# Vrai Reveal/UnboxCinema dans un faux Roblox (Instance, UDim2, Color3…), vrais Config/Unbox, Features, LiveFeatures et
# Contract/UI ; sources de RevealController, Reveal/Unbox, Reveal/RevealGrow et ShelfOpenController lues pour les
# branchements. Vérifie : séquence complète (rapprochement, orbite, pulsation, barres, flashs, secousses, assombrissement),
# tout retiré à la fin et à chaque interruption, rien qui bouge avec « Réduire les mouvements », adouci au téléphone,
# éléments d'UI absents → repli sans erreur, éléments de Clément remis comme avant, interrupteur coupé → comme avant,
# colis de 3,5 studs (cadrage, grossissement). Échoue avant L-768.
# Usage : bash run.sh <racine du dépôt>   VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
D="$(mktemp -d)"
trap 'rm -rf "${D:?}"' EXIT
OUT="$D/unboxcamera.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	for f in shared/Config/DeepFreeze.luau shared/Config/Unbox.luau shared/Config/Features.luau shared/Config/LiveFeatures.luau \
		shared/Contract/UI.luau client/Controllers/Reveal/UnboxCinema.luau client/Controllers/RevealController.luau \
		client/Controllers/Reveal/Unbox.luau client/Controllers/Reveal/RevealGrow.luau client/Controllers/ShelfOpenController.luau; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"
		[ -f "$SRC/$f" ] && tr -d '\r' < "$SRC/$f"
		printf '\n]==========]\n'
	done
	printf 'TSV = [==========[\n'; [ -f "$ROOT/tools/ironix/sortie-v1-candidate.changements.tsv" ] && tr -d '\r' < "$ROOT/tools/ironix/sortie-v1-candidate.changements.tsv"; printf '\n]==========]\n'
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error|Error" || true; fi
line=$(printf '%s\n' "$out" | grep -E "^banc unboxcamera : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -25; echo "banc unboxcamera : arrêté avant la fin : 0 vérification(s), 1 échec(s)"; exit 1; fi
echo "$line"
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
exit $((f > 0))

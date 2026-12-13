#!/usr/bin/env bash
# Banc unboxcinemav2 (14/12, L-843 point 1 : mise en scène de l'ouverture v2 ; Features.UnboxCinemaV2 / UnboxCinemaV2Dev ;
# Config/Unbox.Cinema.V2). Vrai Reveal/UnboxCinema dans un faux Roblox, vrais Config/Unbox, Features et LiveFeatures ;
# RevealController relu pour les branchements. Allumé (opts.V2) : distance caméra ≤ V2.Distance.Max à chaque image (caisse
# qui grandit, passage vers l'objet, objets de 0,5 à 12 studs), orbite d'un seul sens bornée (aucune en magasin étroit),
# secousses verticales seules en sinus et plus courtes, aucun halo à disques, Grow et Top de la caisse distincts de ceux de
# l'objet, objet qui ne tourne plus. Coupé (opts.V2 false ou absent) : les valeurs de la mise en scène de L-768 relevées sur
# 3d4b1ca5 (littéraux). Échoue avant L-843 (ni Cinema.V2 ni UnboxCinema.Distance).
# Usage : bash run.sh <racine du dépôt>   VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
D="$(mktemp -d)"
trap 'rm -rf "${D:?}"' EXIT
OUT="$D/unboxcinemav2.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	for f in shared/Config/DeepFreeze.luau shared/Config/Unbox.luau shared/Config/Features.luau shared/Config/LiveFeatures.luau \
		client/Controllers/Reveal/UnboxCinema.luau client/Controllers/RevealController.luau; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"
		[ -f "$SRC/$f" ] && tr -d '\r' < "$SRC/$f"
		printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error|Error" || true; fi
line=$(printf '%s\n' "$out" | grep -E "^banc unboxcinemav2 : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -25; echo "banc unboxcinemav2 : arrêté avant la fin : 0 vérification(s), 1 échec(s)"; exit 1; fi
echo "$line"
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
exit $((f > 0))

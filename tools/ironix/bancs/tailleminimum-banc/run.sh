#!/usr/bin/env bash
# Banc tailleminimum (Cantin 17/12 tard : « des items hyper petits en display, la taille minimale n'est pas respectée »,
# Galaxy Projector Rare sur DisplaySlot_08 de PLOT_Shop_03, 1,6 stud au lieu de 4 au moins).
# Cause : la place physique d'un présentoir (DisplayService.neighborRoom, étape 4 de Config/DisplaySize) comptait comme
# voisins toutes les places DisplaySlot_xx de la parcelle, y compris _09 à _20 de l'ancien gabarit (rayons 3 à 5, jamais
# montrés avec l'étage) ; _09 et _10 sont posées à 1 stud de _07 et _08 : tout objet de ces deux places était réduit à
# 1 stud de large (FitScale 0,18 pour le Galaxy Projector, 0,04 pour la Couronne de houx).
# Vrai code exécuté : Config/DisplaySize (MinSizeFixOn), Features, et dans DisplayService : CORNERS, fitFactor,
# neighborRoom, standBox, neighborSlots (absent avant le correctif) et le début de buildVisual (choix des voisins).
# Places : positions relevées le 17/12 dans Assets/Plots/PLOT_Shop (repère du gabarit), en littéraux.
#   bash run.sh [racine du dépôt] ; VERBOSE=1 écrit aussi les lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc tailleminimum (objet exposé sous le minimum de sa rareté, places de l'ancien gabarit comptées comme voisines)"
FILES="shared/Config/DeepFreeze.luau shared/Config/Rarities.luau shared/Config/Weight.luau shared/Config/Features.luau shared/Config/DisplaySize.luau shared/Config/ShopGrowth.luau shared/Config/Balance.luau server/Services/DisplayService.luau"
sources() {
	for f in $FILES; do printf '%s\n' "$f"; done | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
OUT="$T/run.tailleminimum.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	sources
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
line=$(printf '%s\n' "$out" | grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then
	printf '%s\n' "$out" | tail -25
	echo "$NAME : arrêté avant la fin (erreur ci-dessus) : 0 vérification(s), 1 échec(s)"
	exit 1
fi
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; fi
echo "$NAME : $line"
c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérification.*/\1/')
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
[ "$c" -gt 0 ] || exit 1
exit $((f > 0))

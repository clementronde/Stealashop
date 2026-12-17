#!/usr/bin/env bash
# Banc hors Studio luckrecal (Cantin 17/12 tard ; Features.LuckRecalLockpick / LuckRecalLockpickDev ; Shared/LuckRecal) :
# la chance du tirage d'un colis de rayon recalée sur l'avant-crochetage. Vrais Shared/LuckRecal, Lockpick, ItemWeight,
# Config/ShelfBoxes, ShelfOpen, Weight, Lockpick, Features. Critère : joueur ordinaire (aucun boost), 4 réussites sur 4 =
# joueur ordinaire avant le crochetage, à ±5 % relatifs, pour chaque rareté et pour les poids ≥ 250 kg, ≥ 1 t, ≥ 10 t.
# Attentes en littéraux, calculées à part (script Python hors dépôt, depuis les tables de Config du 17/12 ; voir
# agents-rapport/recalage-chance.md), jamais avec la formule testée. Passe coupée (jeu PROD : interrupteur à false) dans
# le même fichier : tout comme aujourd'hui. Mutant : mutant.sh (recalage retiré dans une copie : le banc doit rougir).
#   bash run.sh [racine du dépôt]      VERBOSE=1 : lignes ok
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc luckrecal (chance des colis de rayon recalée sur l'avant-crochetage : 4 réussites = avant, coupé = aujourd'hui)"
if [ ! -f "$SRC/shared/LuckRecal.luau" ]; then
	echo "$LABEL : SAUTÉ, pas de Shared/LuckRecal dans $ROOT : 0 vérification(s), 0 échec(s)"
	exit 0
fi
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
OUT="$TMP/run.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
	echo 'SOURCES = {}'
	for path in shared/Config/*.luau shared/ItemWeight.luau shared/LuckRecal.luau shared/Lockpick.luau server/Services/StoreHeistService.luau; do
		for file in $(cd "$SRC" && ls $path 2>/dev/null); do
			printf 'SOURCES["%s"] = [==========[\n' "$file"; tr -d '\r' < "$SRC/$file"; printf '\n]==========]\n'
		done
	done
	tr -d '\r' < "$ME/tests.luau"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then
	printf '%s\n' "$out" | tail -25
	echo "$LABEL : arrêté avant la fin (erreur ci-dessus) : 0 vérification(s), 1 échec(s)"
	exit 1
fi
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|^  " | head -80 || true; fi
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
echo "$LABEL : $line"
exit $((f > 0))

#!/usr/bin/env bash
# Banc bulle7 (14/12, Clément précisé par Cantin ; Features.BubbleSevenPaid / BubbleSevenPaidDev et StealHoldLonger /
# StealHoldLongerDev) : la bulle ×7 du tapis devient payante (produit Bubble7, 2 R$ V0, chance 3,5 %, total des chances 100,
# ×2 à ×5 gratuites) et voler un joueur demande un appui deux fois plus long (PvP.StealGrabTime 1 s → 2 s). Charge les vrais
# Config/* dans un faux arbre de modules, l'interrupteur posé par le texte de Features, quatre jeux : PROD coupé, PROD allumé,
# DEV (seul XDev allumé), PROD avec seulement XDev allumé. Attentes en littéraux.
#   bash run.sh [racine du dépôt]      VERBOSE=1 : lignes ok
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc bulle7 (bulle ×7 payante, appui du vol entre joueurs ×2)"
if ! grep -q "BubbleSevenPaid" "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, pas de Features.BubbleSevenPaid dans $ROOT : 0 vérification(s), 0 échec(s)"
	exit 0
fi
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
OUT="$TMP/run.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
	echo 'SOURCES = {}'
	for file in $(cd "$SRC" && ls shared/Config/*.luau server/Services/PvPService.luau client/Controllers/PvPController.luau client/Controllers/UnboxController.luau); do
		printf 'SOURCES["%s"] = [==========[\n' "$file"; tr -d '\r' < "$SRC/$file"; printf '\n]==========]\n'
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

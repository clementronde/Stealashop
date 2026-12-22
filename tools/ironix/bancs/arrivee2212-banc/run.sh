#!/usr/bin/env bash
# Banc arrivee2212 (L-1004, Clément et Cantin 22/12 ; Features.LoadingBreak / LoadingBreakDev) : l'arrivée dans le jeu. Vrais
# src/first (LoadingScreen, LoadingFlow, LoadingConfig, LoadingBreak), vrai Shared/CameraWall et vrai ArrivalService, sur un faux
# Roblox à images (harness.luau, monde.luau) : ordre et rang des coups, morceaux, caméra sur quatre écrans, première visite et
# suivantes, SKIP à chaque instant, chaque repli et chaque panne, interrupteur coupé, ancien profil. Attentes : tests.luau.
# Ne démontre pas : le rendu, le vrai avatar et ses accessoires, la vraie caméra de Roblox, un vrai chargement sur téléphone.
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète ; mutants : mutants.sh
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(cd "$H/../../../.." && pwd)}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
NAME="banc arrivee2212"
if [ ! -f "$SRC/first/LoadingBreak.luau" ]; then
	echo "$NAME : SAUTÉ (arbre d'avant L-1004), 0 vérification(s), 0 échec(s)"
	exit 0
fi
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
OUT="$TMP/run.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	for f in first/LoadingScreen.local.luau first/LoadingConfig.luau first/LoadingFlow.luau first/LoadingBreak.luau shared/CameraWall.luau shared/Config/Features.luau shared/Net/Definitions.luau shared/Contract/Animations.luau shared/Contract/UI.luau server/Services/ArrivalService.luau server/Services/DataService.luau server/Packages/ProfileStore.luau; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"
		tr -d '\r' < "$SRC/$f"
		printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/harness.luau"
	tr -d '\r' < "$H/monde.luau"
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
line=$(printf '%s\n' "$out" | grep -E "^$NAME : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then
	printf '%s\n' "$out" | tail -25
	echo "$NAME : arrêté avant la fin (erreur ci-dessus) : 0 vérification(s), 1 échec(s)"
	exit 1
fi
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; fi
echo "$line"
printf '%s' "$line" | grep -qE " 0 échec"

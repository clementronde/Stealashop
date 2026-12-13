#!/usr/bin/env bash
# Banc vandecompte (Cantin, 14/12 : « NEXT ZONE IN 14 seconds, il faut que le 14 secondes soit réactif : 14, 13, 12 ») :
# le vrai ArmoredVanController (faux Roblox : un fourgon, sa jauge avec Timer, horloge serveur simulée seconde par seconde)
# et le vrai Shared/VanCountdown. Interrupteur Features.VanCountdown / VanCountdownDev : passes « on », « dev » (jeu DEV
# ou non) et « off » (coupé : le Timer garde son texte fixe d'avant).
#   bash run.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc vandecompte (décompte du Timer de la jauge du fourgon)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
src() { printf 'local %s = [==========[\n' "$1"; tr -d '\r' < "$SRC/$2"; printf '\n]==========]\n'; }
OUT="$TMP/vandecompte.luau"
{
	src CTRL_SOURCE client/Controllers/ArmoredVanController.luau
	src CD_SOURCE shared/VanCountdown.luau
	src AVCFG_SOURCE shared/Config/ArmoredVan.luau
	src FREEZE_SOURCE shared/Config/DeepFreeze.luau
	src FEATURES_SOURCE shared/Config/Features.luau
	cat "$H/tests.luau"
} > "$OUT"
out="$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)"
printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|rror" || true
[ "${VERBOSE:-}" = "1" ] && printf '%s\n' "$out"
line=$(printf '%s\n' "$out" | grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then
	printf '%s\n' "$out" | tail -20
	echo "$NAME : arrêté avant la fin, 0 vérification(s), 1 échec(s)"; exit 1
fi
echo "$NAME : $line"
case "$line" in *", 0 échec(s)") exit 0 ;; *) exit 1 ;; esac

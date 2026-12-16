#!/usr/bin/env bash
# Banc murnuit (13/12, Cantin : portail de nuit parfois vu ouvert ou entrouvert chez un joueur, renvoyé au spawn s'il
# passe ; Features.NightWallClientSync / …Dev). Vrais Shared/ClientMotion et ClientMotionController sur un faux monde
# client (Model:PivotTo relatif au pivot local, streaming, réplication dans l'ordre de ClientMotion.Start) ; passes :
#   on   NightWallClientSyncDev allumé (jeu DEV) : chaque pièce du mur finit à sa place serveur, même arrivée en route ;
#   off  coupé : le comportement d'avant, exactement (pièce arrivée en route décalée).
# Hors dépôt : rien (pas de harnais partagé). « SAUTÉ » sans Shared/ClientMotion (avant a595).
#   bash run.sh [racine du dépôt]      VERBOSE=1 : chaque contrôle
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc murnuit (mur de nuit posé en absolu chez le client)"
if [ ! -f "$SRC/shared/ClientMotion.luau" ] || [ ! -f "$SRC/client/Controllers/ClientMotionController.luau" ]; then
	echo "$LABEL : SAUTÉ, pas de Shared/ClientMotion : 0 vérification(s), 0 échec(s)"
	exit 0
fi
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
src() { printf 'local %s = [==========[\n' "$1"; tr -d '\r' < "$SRC/$2"; printf '\n]==========]\n'; }
total=0
failed=0
for PASS in on off; do
	OUT="$TMP/murnuit.$PASS.luau"
	{
		printf -- 'BANC_PASS = "%s"\n' "$PASS"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		src CM_SOURCE shared/ClientMotion.luau
		src CTRL_SOURCE client/Controllers/ClientMotionController.luau
		src FEATURES_SOURCE shared/Config/Features.luau
		src TAGS_SOURCE shared/Contract/Tags.luau
		src NCS_SOURCE server/Services/NightCycleService.luau
		tr -d '\r' < "$ME/tests.luau" | sed '1{/^--!nocheck$/d}'
	} > "$OUT"
	out="$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)"
	line=$(printf '%s\n' "$out" | grep -oE "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -20 | sed "s/^/[$PASS] /"
		echo "  $PASS : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1))
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out" | sed "s/^/[$PASS] /"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to" | sed "s/^/[$PASS] /" || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $PASS : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

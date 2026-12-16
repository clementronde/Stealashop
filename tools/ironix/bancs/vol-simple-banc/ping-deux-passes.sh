#!/usr/bin/env bash
# T-116 (16/12, lot C) : enveloppe des bancs de poursuite qui affirment le facteur du ping (a193, a416, a420, chaseexit, cone,
# intercept). Deux passes du même banc :
#   1. l'arbre testé tel quel (ChasePingRoundTrip à sa valeur du fichier : false en PROD = × 2, les valeurs d'aujourd'hui) ;
#   2. une copie de src où ChasePingRoundTrip est inversé (true : GetNetworkPing = aller-retour, × 1). Les attentes de
#      chaque banc suivent l'interrupteur lu dans sa copie (littéraux, jamais Chase.LagPingFactor).
# Arbre sans la ligne ChasePingRoundTrip (avant le lot C) : passe 2 SAUTÉE, passe 1 seule (le banc d'avant).
# Le jeu des bancs n'est pas DEV : la variante …Dev n'y joue pas.
#   bash ping-deux-passes.sh <script du banc> [racine du dépôt] [autres arguments…]
set -u
SCRIPT="$1"
shift
ARG="${1:-/c/StealAShop}"
[ $# -gt 0 ] && shift
REPO="${ARG%/src}"
F="$REPO/src/shared/Config/Features.luau"
bash "$SCRIPT" "$REPO" "$@"
c1=$?
if grep -qE "^[[:space:]]ChasePingRoundTrip = false," "$F" 2>/dev/null; then
	from=false
	to=true
elif grep -qE "^[[:space:]]ChasePingRoundTrip = true," "$F" 2>/dev/null; then
	from=true
	to=false
else
	echo "passe ChasePingRoundTrip (T-116) : SAUTÉE, arbre sans l interrupteur"
	exit $c1
fi
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/tools/ironix"
cp -r "$REPO/src" "$TMP/src"
[ -f "$REPO/tools/ironix/sortie-v1-candidate.changements.tsv" ] && cp "$REPO/tools/ironix/sortie-v1-candidate.changements.tsv" "$TMP/tools/ironix/"
perl -pi -e "s/^(\\s)ChasePingRoundTrip = $from,/\${1}ChasePingRoundTrip = $to,/" "$TMP/src/shared/Config/Features.luau"
echo "=== passe 2 : ChasePingRoundTrip = $to (copie de src)"
if [ -n "${T116_PASSE2_ARGS:-}" ] && [ $# -eq 0 ]; then
	# Banc long (intercept, 6 à 7 min) : la passe 2 sur les scénarios où le ping compte, sous le délai du lanceur (600 s).
	echo "(passe 2 : $T116_PASSE2_ARGS)"
	# shellcheck disable=SC2086
	bash "$SCRIPT" "$TMP" $T116_PASSE2_ARGS
else
	bash "$SCRIPT" "$TMP" "$@"
fi
c2=$?
exit $((c1 != 0 || c2 != 0))

#!/usr/bin/env bash
# Banc b2-animsjoueur (chantier de fidélité, lot B2, F-029 ; Features.PlayerAnimsL526) : Collect à l'encaissement sur la plaque,
# Sleep après 120 s sans bouger (AfkController), rien du tout interrupteur coupé. Joue le vrai code (DisplayController.PlayCollectAnimation
# extrait du fichier, AfkController chargé entier) sur des bouchons Roblox.
#   on     interrupteur allumé : Collect et Sleep se jouent
#   coupe  interrupteur coupé : rien, exactement comme avant
#   bash run.sh [racine du dépôt]      VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
SRC="$ROOT/src"
LABEL="banc b2-animsjoueur (Collect et Sleep)"
[ -f "$LUAU" ] || { echo "$LABEL : $LUAU introuvable : 0 vérification(s), 1 échec(s)"; exit 1; }
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
total=0
failed=0
for PASS in on coupe; do
	if [ "$PASS" = "on" ]; then FLAG=true; else FLAG=false; fi
	OUT="$TMP/run.$PASS.luau"
	{
		echo "FLAG = $FLAG"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		echo "SOURCES = {}"
		# Contrat : les deux animations y sont (vérifié en texte, le fichier n'a pas de dépendance).
		for f in shared/Contract/Animations.luau shared/Config/Features.luau client/Controllers/DisplayController.luau; do
			echo "SOURCES[\"$f\"] = [==========["
			tr -d '\r' < "$SRC/$f" 2>/dev/null
			echo "]==========]"
		done
		echo "AFK_SOURCE = [==========["
		tr -d '\r' < "$SRC/client/Controllers/AfkController.luau" 2>/dev/null
		echo "]==========]"
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	out=$(timeout 300 "$LUAU" "$(cygpath -w "$OUT" 2>/dev/null || echo "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$PASS] /"
		echo "  $PASS : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1))
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" | sed "s/^/[$PASS] /" || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $PASS : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

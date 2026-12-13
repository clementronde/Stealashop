#!/usr/bin/env bash
# Banc bullegardee (audit du 13/12, secteur tapis, P1 ; Features.PaidBubbleKeep / PaidBubbleKeepDev) : une bulle payée
# (×10 à ×100) donne tous ses crédits de boost, même si le joueur saute, meurt, est sorti du tapis par un service
# (renaissance), ou part du jeu en cours de boost ; les crédits pas versés reviennent une seule fois (profil rechargé
# compris). Faux Roblox : harnais de la copie a134 du banc a65 (comme bullerythme, lu sur place dans les notes), sur une
# copie de src à SideEntryMargin = 1,5 (marge d'a310, comme bullerythme) ; vrais TrainingService, BubbleService,
# Config/Bubbles, Shared/TrainingZone. Interrupteurs : bouchon Shared/LiveFeatures (TreadmillRhythm allumé ;
# PaidBubbleKeep selon la passe). MonetizationService simulé : l'entrée du profil puis PaidGranted, comme son grant.
#   on     allumé : crédits rendus et versés une fois (saut, mort, Stop, départ et profil rechargé), bulle gratuite et fin
#          normale : rien de rendu, Credits abîmé borné ;
#   coupe  coupé : comme avant (le reste du boost payé est perdu à la fin de séance).
# Arbre sans TrainingService.BubbleBoost ou sans BubbleService.PaidGranted : « SAUTÉ ».
#   bash run.sh [racine du dépôt]      VERBOSE=1 : lignes ok
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
LABEL="banc bullegardee (bulle payée : crédits gardés à la fin de séance)"
if ! grep -q "function TrainingService.BubbleBoost" "$ROOT/src/server/Services/TrainingService.luau" 2>/dev/null \
	|| ! grep -q "function BubbleService.PaidGranted" "$ROOT/src/server/Services/BubbleService.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, bulles payantes pas encore fusionnées : 0 vérification(s), 0 échec(s)"
	exit 0
fi
LUAU="$HOME/.rokit/bin/luau.exe"
HARNESS="$NOTES/a134-banc/autres-bancs/a65/harness.luau"
for f in "$HARNESS" "$LUAU"; do
	[ -f "$f" ] || { echo "$LABEL : $f introuvable : 0 vérification(s), 1 échec(s)"; exit 1; }
done
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
cp -r "$ROOT/src" "$TMP/src"
sed -i -E 's/SideEntryMargin = [0-9.]+/SideEntryMargin = 1.5/' "$TMP/src/shared/Config/Training.luau"
SRC="$TMP/src"
FILES="server/Services/TrainingService.luau shared/TrainingZone.luau server/Services/MachineVariantService.luau shared/Config/Training.luau shared/Config/Upgrades.luau shared/Config/DeepFreeze.luau shared/Net/RateLimiter.luau shared/Config/Bubbles.luau server/Services/BubbleService.luau"
total=0
failed=0
for PASS in on coupe; do
	if [ "$PASS" = "on" ]; then KEEP=true; else KEEP=false; fi
	OUT="$TMP/run.$PASS.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		echo "RHYTHM_ON = true"
		echo "KEEP_ON = $KEEP"
		echo "SOURCES = {}"
		echo 'SOURCES["LIVE_STUB"] = "return { On = function(name) return (name == \"TreadmillRhythm\" and RHYTHM_ON == true) or (name == \"PaidBubbleKeep\" and KEEP_ON == true) end }"'
		printf '%s\n' $FILES | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		# Bouchon de Shared/LiveFeatures posé avant le chargement de TrainingService (qui le cherche à son require).
		sed 's/^local trainingScript = module("TrainingService"/module("LiveFeatures", shared, "LIVE_STUB")\n&/' "$HARNESS"
		tr -d '\r' < "$ME/tests.luau"
	} > "$OUT"
	# Pas de jeton ici : le lanceur en prend déjà un pour tout le banc (comme bullespayantes).
	out=$(timeout 300 "$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$PASS] /"
		echo "  $PASS : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1))
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to|^  mesure" | sed "s/^/[$PASS] /" || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $PASS : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

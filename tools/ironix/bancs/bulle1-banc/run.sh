#!/usr/bin/env bash
# Banc bulle1 (lot BULLE-1, mission « tests prioritaires » de Cantin du 17/12, circonstances rares) : la commande de chat
# « /bubble <N> » (BubbleTriggerService) force la ×N de la PROCHAINE bulle du tapis de l'admin ; le reste est le vrai code.
# Faux Roblox : harnais de la copie a134 du banc a65 (comme bullegardee, lu sur place dans les notes) ; vrais
# TrainingService, BubbleService, BubbleTriggerService, Config/Bubbles ; AdminService, Features, Admin, GameEnv,
# Monetization simulés (le banc fait varier l'environnement, l'admin et l'interrupteur).
#   normal   toutes les vérifications (voir tests.luau) ;
#   mutant   la garde (environnement + interrupteur + admin) retirée de Handle dans une copie : le banc DOIT devenir rouge
#            (au moins un échec), sinon le banc ne protège rien.
# Arbre sans BubbleService.ForceNext ou sans BubbleTriggerService : « SAUTÉ ».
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
ROOT="${1:-.}"
ROOT="${ROOT%/src}"
LABEL="banc bulle1 (commande /bubble : prochaine bulle du tapis forcée)"
if ! grep -q "function BubbleService.ForceNext" "$ROOT/src/server/Services/BubbleService.luau" 2>/dev/null \
	|| [ ! -f "$ROOT/src/server/Services/BubbleTriggerService.luau" ]; then
	echo "$LABEL : SAUTÉ, BULLE-1 pas encore fusionné : 0 vérification(s), 0 échec(s)"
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
FILES="server/Services/TrainingService.luau shared/TrainingZone.luau server/Services/MachineVariantService.luau shared/Config/Training.luau shared/Config/Upgrades.luau shared/Config/DeepFreeze.luau shared/Net/RateLimiter.luau shared/Config/Bubbles.luau server/Services/BubbleService.luau server/Services/BubbleTriggerService.luau"
total=0
failed=0
for PASS in normal mutant; do
	SRC="$TMP/src.$PASS"
	cp -r "$TMP/src" "$SRC"
	if [ "$PASS" = "mutant" ]; then
		sed -i 's/if not BubbleTriggerService.Allowed() or not isAuthorised(player) then/if false then/' "$SRC/server/Services/BubbleTriggerService.luau"
		if cmp -s "$SRC/server/Services/BubbleTriggerService.luau" "$TMP/src/server/Services/BubbleTriggerService.luau"; then
			echo "  mutant : la garde n'a pas été trouvée dans Handle (banc à mettre à jour)"
			failed=$((failed + 1))
			continue
		fi
	fi
	OUT="$TMP/run.$PASS.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		echo "SOURCES = {}"
		printf '%s\n' $FILES | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		cat "$HARNESS"
		tr -d '\r' < "$ME/tests.luau"
	} > "$OUT"
	out=$(timeout 300 "$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$PASS] /"
		echo "  $PASS : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1))
		continue
	fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	if [ "$PASS" = "mutant" ]; then
		printf '%s\n' "$out" | grep -E "ÉCHEC" | head -8 | sed "s/^/[mutant] /"
		if [ "$f" -gt 0 ]; then
			echo "  mutant (garde retirée) : $f échec(s) attendu(s), le banc devient rouge : bien détecté"
		else
			echo "  mutant (garde retirée) : le banc reste VERT : il ne protège pas la garde"
			failed=$((failed + 1))
		fi
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to|^  mesure" | sed "s/^/[$PASS] /" || true; fi
	echo "  $PASS : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

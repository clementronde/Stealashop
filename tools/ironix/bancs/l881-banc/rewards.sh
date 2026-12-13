#!/usr/bin/env bash
# Banc l881, partie récompenses (L-881 point 1 ; Features.RewardsUnboxTidy) : vrai RewardsController sur le harnais de
# playtime7-banc (faux Roblox d'a150-banc/autres-bancs/a53-banc et a166-banc des notes partagées). Playtime7 allumé (DEV).
#   on   RewardsUnboxTidy allumé ; off   coupé (comportement d'avant, constaté)
#   bash rewards.sh <racine du dépôt> <on|off>      NOTES=<dossier des notes partagées> (posé par run.sh)
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
N="${NOTES:?NOTES : dossier des notes partagées (run.sh le pose)}"
H="$N/a166-banc"
B="$N/a150-banc/autres-bancs/a53-banc"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SCEN="${2:-on}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
if grep -q "ShelfOpen = true" "$SRC/shared/Config/Features.luau"; then
	cp -r "$SRC" "$TMP/src"; sed -i 's/ShelfOpen = true,/ShelfOpen = false,/' "$TMP/src/shared/Config/Features.luau"; SRC="$TMP/src"
fi
FILES="shared server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau client/Controllers/RewardsController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
OUT="$TMP/run.luau"
{
	echo "SCENARIO = \"$SCEN\""; if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
	cat "$B/stubs.luau" "$B/ext29.luau" "$B/ext38.luau" "$B/ext46.luau" "$B/stub-anticheat.luau" "$B/ext51.luau" "$B/ext53.luau"
	(cd "$SRC" && find $FILES -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
	cat "$B/features.luau" "$B/setup51.luau" "$B/setup53.luau" "$H/setup166.luau"
	tr -d '\r' < "$ME/tests-rewards.luau"
} > "$OUT"
sed -i -E 's/^(\t)(Traps|Bodyguards|DoorGuard|CameraRadar|Cameras|Playtime7|HeistZoneReference) = false,/\1\2 = true,/' "$OUT"
# Notre interrupteur : X selon le scénario, XDev coupé (le harnais n'est pas le jeu DEV, mais on ne compte pas dessus).
if [ "$SCEN" = "on" ]; then V=true; else V=false; fi
sed -i -E "s/^(\t)RewardsUnboxTidy = (true|false),/\1RewardsUnboxTidy = $V,/; s/^(\t)RewardsUnboxTidyDev = (true|false),/\1RewardsUnboxTidyDev = false,/" "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error" | head -30; fi
line=$(printf '%s\n' "$out" | grep -E "^scénario .* : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -20; echo "  rewards-$SCEN : 0 vérification(s), 1 échec(s)"; exit 1; fi
c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/'); f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
echo "  rewards-$SCEN : $c vérification(s), $f échec(s)"
exit $((f > 0))

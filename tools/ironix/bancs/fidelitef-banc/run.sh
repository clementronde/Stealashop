#!/usr/bin/env bash
# Banc fidelitef (chantier de fidélité du 16/12, lot F, causes F-067 et F-052) : Features.SpeedBoostPulseOwner /
# SpeedBoostPulseOwnerDev (un seul propriétaire de l'échelle du SpeedBoostButton : HudMenuController donne le battement à
# Motion.Pulse) et Features.FitLimitTouchPad / FitLimitTouchPadDev (Motion.fitLimit mesure sans la marge UIPadding TouchPad).
# Vrais Motion, HudMenuController, AlertBadge et LiveFeatures dans le faux Roblox du banc a50 (tweens simulés, ext-a290).
# Trois mondes, un processus luau chacun : prod (jeu PROD, les deux X coupés par sed : 23/12, ils valent true partout
# depuis PROD = DEV, Cantin 17/12), dev (jeu DEV, par défaut : allumés), devoff (jeu DEV, X et …Dev coupés par sed). Pas de « SAUTÉ » : sur l'arbre d'avant le lot, le banc est rouge.
# Entrée du lanceur :  "fidelitef:$REPO/tools/ironix/bancs/fidelitef-banc/run.sh:$REPO"
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
N="$H/../notes"
B="$N/a50-banc"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
NAME="banc fidelitef (échelle des boutons : battement et fitLimit, lot F du 16/12)"
FILES="shared client/Controllers/UI client/Controllers/HudMenuController.luau server/Services/DataService.luau server/Services/ToolService.luau server/Services/ShopService.luau client/Controllers/WeaponShopController.luau client/Controllers/UpgradeController.luau"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
sources() {
	(cd "$SRC" && find $FILES -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
total=0; failed=0
# 16/12 (Cantin, L-941) : le battement est éteint dans le DEV (TreadmillSpeedOfferDev = false) ; le banc le rallume dans sa
# copie pour garder le contrôle du propriétaire unique de l'échelle (F-067) le jour où il revient. La PROD reste testée telle quelle.
for mode in prod dev devoff; do
	OUT="$TMP/$mode.luau"; [ -n "${KEEP:-}" ] && OUT="$KEEP.$mode.luau"
	{
		echo "WITH_COSMETIC = true"
		echo "MODE = \"$mode\""
		cat "$B/stubs.luau" "$B/ext-motion.luau" "$B/ext-a50.luau" "$N/a186-banc/ext-a186.luau" "$N/a189-banc/ext-a189.luau" "$N/a222-banc/ext-a222.luau" "$N/a290-banc/ext-a290.luau" \
			| if [ "$mode" = "prod" ]; then cat; else perl -0pe 's/(games\[side\] = \{\r?\n)/$1\t\tGameId = 10774974820,\n/g'; fi
		# DEV publié : achats coupés (Features.DevPublishedPurchases) ; le banc suppose les achats ouverts (comme hudoffres).
		sources | sed -e 's/^\tDevPublishedPurchases = [a-z]*,/\tDevPublishedPurchases = true,/' -e 's/^\tTreadmillSpeedOfferDev = false,/\tTreadmillSpeedOfferDev = true,/' | if [ "$mode" != "dev" ]; then sed -e 's/^\tSpeedBoostPulseOwner = true,/\tSpeedBoostPulseOwner = false,/' -e 's/^\tFitLimitTouchPad = true,/\tFitLimitTouchPad = false,/'; else cat; fi | if [ "$mode" = "devoff" ]; then sed -e 's/^\tSpeedBoostPulseOwnerDev = true,/\tSpeedBoostPulseOwnerDev = false,/' -e 's/^\tFitLimitTouchPadDev = true,/\tFitLimitTouchPadDev = false,/'; else cat; fi
		cat "$B/setup.luau" "$H/tests.luau"
	} > "$OUT"
	out=$("$HOME/.rokit/bin/luau.exe" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "$NAME : monde $mode arrêté avant la fin (erreur ci-dessus) : 0 vérification(s), 1 échec(s)"
		exit 1
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/'); f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	total=$((total + c)); failed=$((failed + f))
done
echo "$NAME : $total vérification(s), $failed échec(s)"
[ "$failed" = "0" ]

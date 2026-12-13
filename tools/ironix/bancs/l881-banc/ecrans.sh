#!/usr/bin/env bash
# Banc l881, partie écrans (L-881 points 5 et 6 ; Features.RewardsUnboxTidy) : vrais NotifyController, OfflineController,
# Motion, Appear et HudMask sur le harnais du banc a50 (faux Roblox et mise en place des notes partagées, tweens simulés
# d'a186 et d'a189), comme veilmask-banc. Un masque de scène « Reveal » (clé de Config/Reveal.MaskKey) tient lieu de
# l'ouverture d'un colis.
#   bash ecrans.sh <racine du dépôt> <on|off>      NOTES=<dossier des notes partagées> (posé par run.sh)
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
N="${NOTES:?NOTES : dossier des notes partagées (run.sh le pose)}"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"
SRC="$ROOT/src"
PASS="${2:-on}"
LUAU="$HOME/.rokit/bin/luau.exe"
B="$N/a50-banc"; X="$N/a186-banc"; Y="$N/a189-banc"
FILES="shared client/Controllers/UI client/Controllers/OfflineController.luau client/Controllers/NotifyController.luau server/Services/DataService.luau server/Services/ToolService.luau server/Services/ShopService.luau client/Controllers/WeaponShopController.luau client/Controllers/UpgradeController.luau"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
COPY="$TMP/src"
cp -r "$SRC" "$COPY"
F="$COPY/shared/Config/Features.luau"
if [ "$PASS" = "on" ]; then V=true; else V=false; fi
perl -pi -e "s/^(\\t)RewardsUnboxTidy = (true|false),/\${1}RewardsUnboxTidy = $V,/; s/^(\\t)RewardsUnboxTidyDev = (true|false),/\${1}RewardsUnboxTidyDev = false,/" "$F"
OUT="$TMP/run.luau"
{
	printf 'L881_PASS = "%s"\n' "$PASS"
	echo "WITH_COSMETIC = true"
	cat "$B/stubs.luau" "$B/ext-motion.luau" "$B/ext-a50.luau" "$X/ext-a186.luau" "$Y/ext-a189.luau"
	(cd "$COPY" && find $FILES -name '*.luau' | sort) | awk -v root="$COPY" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
	cat "$B/setup.luau"
	tr -d '\r' < "$ME/tests-ecrans.luau"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to|error" | head -30; fi
line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -20; echo "  ecrans-$PASS : 0 vérification(s), 1 échec(s)"; exit 1; fi
c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/'); f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
echo "  ecrans-$PASS : $c vérification(s), $f échec(s)"
exit $((f > 0))

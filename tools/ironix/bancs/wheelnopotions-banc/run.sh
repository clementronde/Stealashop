#!/usr/bin/env bash
# Banc wheelnopotions (Cantin 17/12, Features.WheelNoPotions / …Dev) : vrai Config/Wheel chargé dans un faux Roblox minimal
# (script.Parent = le dossier Config de la copie, require des modules par leur source). Passes :
#   on    WheelNoPotions forcé à true dans une copie de Features : 8 secteurs, aucune potion, deux « 30 MIN CASH »
#         (poids 5, Cash 30 min, icône WHEEL_Cash) aux places 4 et 7, les autres secteurs inchangés ;
#   off   fichier tel quel, jeu non DEV : les deux potions, comme avant.
#   (17/12, Cantin) WheelMinOnePercent forcé à true en « on » : avec la chance, aucun secteur sous 1 % ; « off » : 0 % possible, comme avant.
#   bash run.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
LABEL="banc wheelnopotions (roue sans potions)"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
if ! grep -qE "^	WheelNoPotions = true," "$SRC/shared/Config/Features.luau" || ! grep -qE "^	WheelNoPotionsDev = true," "$SRC/shared/Config/Features.luau"; then
	echo "ÉCHEC : interrupteurs WheelNoPotions (true depuis l'alignement du 17/12 tard, avant : false ; Dev true) absents"; echo "$LABEL : 1 vérification(s), 1 échec(s)"; exit 1
fi
total=0; failed=0
for PASS in on off; do
	OUT="$TMP/w.$PASS.luau"
	{
		printf -- '--!nocheck\nPASS = "%s"\nSOURCES = {}\n' "$PASS"
		for f in Wheel Features ProductIds DeepFreeze; do
			[ -f "$SRC/shared/Config/$f.luau" ] || continue
			printf 'SOURCES["%s"] = [==========[\n' "$f"
			if [ "$PASS" = "on" ] && [ "$f" = "Features" ]; then
				tr -d '\r' < "$SRC/shared/Config/$f.luau" | sed 's/^\tWheelNoPotions = false,/\tWheelNoPotions = true,/; s/^\tWheelMinOnePercent = false,/\tWheelMinOnePercent = true,/'
			elif [ "$PASS" = "off" ] && [ "$f" = "Features" ]; then # alignement du 17/12 tard : true dans le dépôt, la passe off les remet à false (jeu non DEV : …Dev ne compte pas)
				tr -d '\r' < "$SRC/shared/Config/$f.luau" | sed 's/^\tWheelNoPotions = true,/\tWheelNoPotions = false,/; s/^\tWheelMinOnePercent = true,/\tWheelMinOnePercent = false,/'
			else
				tr -d '\r' < "$SRC/shared/Config/$f.luau"
			fi
			printf '\n]==========]\n'
		done
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	w="$OUT"; command -v cygpath >/dev/null 2>&1 && w="$(cygpath -w "$OUT")"
	out=$("$LUAU" "$w" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -15 | sed "s/^/[$PASS] /"; echo "  $PASS : arrêté avant la fin"; failed=$((failed + 1)); continue; fi
	printf '%s\n' "$out" | grep -E "ÉCHEC" | sed "s/^/[$PASS] /" || true
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/'); f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $PASS : $c vérification(s), $f échec(s)"; total=$((total + c)); failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"

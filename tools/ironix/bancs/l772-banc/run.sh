#!/usr/bin/env bash
# Banc l772 (12/12, L-772) : panneau de zone couché au sol devant la vitre (ReqSignPoint Flat = true, Features.StoreReqSignFlat,
# SignPose.placeFlat, StoreReqSignController, BB_StoreInfo caché pour ce magasin) et Lid/Ribbon des colis facultatif et muet
# (Contract/Models). Faux Roblox : celui de la copie a83 du banc a52 (lu sur place), comme le banc a94. Deux passes :
# interrupteur allumé (F1 à F3, F5), puis StoreReqSignFlat coupé dans la copie de Config/Features (F4).
#   bash run.sh [racine du dépôt]   VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
NOTES="${NOTES_BANCS:-$HOME/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"
STUBS="$NOTES/a83-banc/autres-bancs/a52-banc/stubs.luau"
[ -f "$STUBS" ] || STUBS="$H/../notes/a83-banc/autres-bancs/a52-banc/stubs.luau"
LUAU="$HOME/.rokit/bin/luau.exe"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
total=0; fails=0
for off in false true; do
	OUT="$TMP/l772-$off.luau"
	{
		echo "FLAT_OFF = $off"
		cat "$STUBS"
		(cd "$SRC" && find shared client/Controllers/StoreInfoController.luau client/Controllers/StoreReqSignController.luau -name '*.luau' | sort) | while read -r f; do
			printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$SRC/$f"; printf '\n]==========]\n'
		done
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error|Error" || true; fi
	line=$(printf '%s\n' "$out" | grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)" | tail -1)
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -25; echo "banc l772 : arrêté avant la fin (FLAT_OFF = $off) : 0 vérification(s), 1 échec(s)"; exit 1; fi
	n=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/'); f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	total=$((total + n)); fails=$((fails + f))
done
# Aucun code (hors le contrat) ne cite Ribbon : rien ne l'exige.
# 14/12 : EventPillsController a son propre « Ribbon » (Frame de UI_EventPills, liste des boosts : L-843, L-851), sans rapport
# avec le Lid/Ribbon des colis ; il est écarté par son nom de fichier (un autre fichier qui cite Ribbon fait toujours rougir).
# 17/12 : Config/Features.luau cite aussi « Ribbon » dans l'interrupteur PurchaseRibbonOff (ruban des pastilles, pas des colis).
# 23/12 : le nom de cet interrupteur, cité ailleurs (commentaire d'EventTopController, L-1030), ne compte pas ; tout autre « Ribbon » si.
other=$(grep -r "Ribbon" "$SRC" --include=*.luau | sed 's/PurchaseRibbonOff//g' | grep "Ribbon" | sed 's/\.luau:.*/.luau/' | sort -u | grep -v -e "shared/Contract/Models.luau" -e "client/Controllers/EventPillsController.luau" -e "shared/Config/Features.luau" || true)
total=$((total + 1)); [ -z "$other" ] || { echo "ÉCHEC : Ribbon cité hors Contract/Models : $other"; fails=$((fails + 1)); }
echo "banc l772 : $total vérification(s), $fails échec(s)"
exit $((fails > 0))

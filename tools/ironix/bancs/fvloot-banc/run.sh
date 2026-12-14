#!/usr/bin/env bash
# Banc fvloot (Cantin, 14/12 : « On va mettre 2 secrets. Et le reste, tu vas mettre des items moins forts. Légendaire et
# épique. » ; Features.FortuneVaultLootMix / FortuneVaultLootMixDev) : butin de la Fortune Vault.
# Vrais FortuneTowerService, StoreHeistService, CarryService, WindowService… sur le faux Roblox du banc a202 (comme
# carrynotlost, partie prise) : FV_CASSES casses (vitrine posée puis ouverte par FortuneTowerService.Force, bloc V0 du
# côté Studio), chacune à chance ×1 (sans bonus) puis à ×30 (LiveEventShelfLuck = 30) ; les 6 caisses ouvertes par
# 6 joueurs (OpenShelfBox Begin / End), objets sortis lus sur le rayon. Puis un rayon de camion (AddEventShelf sans
# ExactRarity) à ×30 : sa rareté monte toujours.
# Passes : on (FortuneVaultLootMix = true dans une copie de src) et off (les deux à false : comme avant). Attentes en
# littéraux. Arbre sans l'interrupteur : « on » rougit (défaut reproduit), « off » passe.
# Entrée du lanceur :  "fvloot:$REPO/tools/ironix/bancs/fvloot-banc/run.sh:$REPO"
#   bash run.sh [racine du dépôt]   FV_PASSES="on off" ; FV_CASSES=40 ; VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
N="$NOTES"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc fvloot (Fortune Vault : 2 Secrets, 2 Légendaires, 2 Épiques, FortuneVaultLootMix)"
A202="$N/a202-banc"
BASE202="$N/a66-banc/autres-bancs/a30-banc"
HEAD202="$N/a114-banc/autres-bancs/a103-banc/head.luau"
A134="$N/a134-banc"
for f in "$BASE202/stubs.luau" "$BASE202/setup.luau" "$HEAD202" "$A202/pre.luau" "$A202/head.luau" "$N/a453-banc/harnais/head453.luau" "$N/f56-banc/patches/a202.sed"; do
	[ -f "$f" ] || { echo "$LABEL : fichier absent $f : 0 vérification(s), 1 échec(s)"; exit 1; }
done
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
total=0
failed=0
sources() {
	(cd "$1" && find $2 -name '*.luau' 2>/dev/null | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
FILES="shared server/Services/BatService.luau server/Services/CarryService.luau server/Services/GuardService.luau server/Services/StoreHeistService.luau server/Services/WindowService.luau server/Services/ToolService.luau server/Services/StatsService.luau server/Services/TruckEventService.luau server/Services/FortuneTowerService.luau client/Controllers/BatController.luau client/Controllers/HitController.luau client/Controllers/TruckController.luau"
for PASS in ${FV_PASSES:-on off}; do
	COPY="$TMP/src-$PASS"
	rm -rf "$COPY"
	cp -r "$SRC" "$COPY"
	F="$COPY/shared/Config/Features.luau"
	VALUE=$([ "$PASS" = "on" ] && echo true || echo false)
	perl -pi -e "s/^(\\t)(FortuneVaultLootMix|FortuneVaultLootMixDev) = (true|false),/\${1}\${2} = $VALUE,/" "$F"
	if [ "$PASS" = "on" ]; then
		got="$(grep -cE "^	FortuneVaultLootMix(Dev)? = true," "$F")"
		if [ "$got" != "2" ]; then echo "  $PASS : FortuneVaultLootMix absent de Features (défaut d'avant reproduit)"; failed=$((failed + 1)); continue; fi
	fi
	OUT="$TMP/fvloot.$PASS.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		echo "FV_PASS = \"$PASS\""
		echo "FV_CASSES = ${FV_CASSES:-40}"
		cat "$BASE202/stubs.luau"
		cat "$BASE202/../stub-anticheat.luau"
		sources "$COPY" "$FILES"
		cat "$A134/levier-force.luau"
		cat "$A134/coups-en-rafale.luau"
		cat "$A202/pre.luau"
		cat "$BASE202/setup.luau"
		cat "$HEAD202"
		cat "$A202/head.luau"
		cat "$N/a453-banc/harnais/head453.luau"
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	sed -E -i -f "$N/f56-banc/patches/a202.sed" "$OUT"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$PASS] /"
		echo "  $PASS : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1))
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|^  (×|camion|casses)" | sed "s/^/[$PASS] /" | head -60 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $PASS : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

#!/usr/bin/env bash
# Banc veilmask (T-814, 14/12 ; Features.VeilMaskFix / VeilMaskFixDev) : le voile noir UI_Veil ne reste pas à l'écran après
# l'ouverture d'un colis depuis la fenêtre des récompenses (UiMotionController éteint le voile par HudMask.SetShown).
# Modules RÉELS montés (Motion, Appear, HudMask, UiMotionController, Config) : aucun espion sur les fonctions testées.
#   on   interrupteur allumé : voile éteint pendant un masque -> pas rallumé au Pop ; voile normal hors masque inchangé ;
#   off  VeilMaskFix et VeilMaskFixDev coupés : comportement d'avant (le voile revient au Pop), constaté.
# Sur une base d'avant le correctif (interrupteur absent de Features), la passe « on » l'ajoute à la copie de src : elle rougit.
# Harnais des notes partagées (faux Roblox et mise en place du banc a50, tweens simulés d'a186 et d'a189).
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète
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
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc veilmask (voile et masque du HUD)"
B="$NOTES/a50-banc"
X="$NOTES/a186-banc"
Y="$NOTES/a189-banc"
if ! grep -q "WindowE" "$SRC/shared/Config/UiMotion.luau" 2>/dev/null || ! grep -q "function HudMask.SetShown" "$SRC/client/Controllers/UI/HudMask.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, pas de UiMotion.WindowE ou de HudMask.SetShown dans $SRC : 0 vérification(s), 0 échec(s)"
	exit 0
fi
FILES="shared client/Controllers/UI client/Controllers/UiMotionController.luau server/Services/DataService.luau server/Services/ToolService.luau server/Services/ShopService.luau client/Controllers/WeaponShopController.luau client/Controllers/UpgradeController.luau"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
total=0
failed=0
for PASS in on off; do
	COPY="$TMP/src-$PASS"
	cp -r "$SRC" "$COPY"
	F="$COPY/shared/Config/Features.luau"
	if [ "$PASS" = "on" ]; then V=true; else V=false; fi
	# Base d'avant le correctif : lignes absentes, ajoutées en tête de la table (le code n'en tient pas compte : rouge en « on »).
	grep -q "^	VeilMaskFix = " "$F" || perl -0pi -e 's/^(local Features = \{\r?\n)/$1\tVeilMaskFix = false,\n\tVeilMaskFixDev = false,\n/m' "$F"
	perl -pi -e "s/^(\\t)VeilMaskFix = (true|false),/\${1}VeilMaskFix = $V,/; s/^(\\t)VeilMaskFixDev = (true|false),/\${1}VeilMaskFixDev = $V,/" "$F"
	if ! grep -q "^	VeilMaskFix = $V," "$F" || ! grep -q "^	VeilMaskFixDev = $V," "$F"; then echo "  $PASS : interrupteurs pas posés"; failed=$((failed + 1)); continue; fi
	OUT="$TMP/run.$PASS.luau"
	{
		printf 'VM_PASS = "%s"\n' "$PASS"
		echo "WITH_COSMETIC = true"
		cat "$B/stubs.luau" "$B/ext-motion.luau" "$B/ext-a50.luau" "$X/ext-a186.luau" "$Y/ext-a189.luau"
		(cd "$COPY" && find $FILES -name '*.luau' | sort) | awk -v root="$COPY" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		cat "$B/setup.luau"
		tr -d '\r' < "$ME/tests.luau"
	} > "$OUT"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$PASS] /"
		echo "  $PASS : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1))
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to" | sed "s/^/[$PASS] /" | head -40 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $PASS : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

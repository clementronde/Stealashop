#!/usr/bin/env bash
# Banc hudmaskintent (F-074, lot C du chantier de fidélité, 16/12 ; Features.HudMaskIntent / HudMaskIntentDev) : un écran que
# son code éteint pendant un masque du HUD (poursuite, fenêtre) reste éteint à la fin du masque, sans image allumée ;
# l'intention de son code est gardée par HudMask (HudMask.Write) ; UI_ZoneBanner et UI_EventBanner n'ont plus besoin de leurs
# anciens correctifs locaux (a237, EventBannerResync).
# Modules RÉELS montés (HudMask, ZoneBannerController, EventBannerController, Config) : aucun espion sur les fonctions testées.
#   on   interrupteur allumé : extinction gardée pendant le masque, aucune image allumée à la fin, bannière à jour ;
#   off  HudMaskIntent et HudMaskIntentDev coupés : comportement d'avant (masque qui rallume, correctif local qui recoupe).
# Sur une base d'avant le correctif (interrupteur absent de Features), la passe « on » l'ajoute à la copie de src : elle rougit.
# Pastilles d'événement (EventPillsV4, EventPillsV4Dev) coupées dans les deux copies : la bannière montre l'événement live.
# Harnais des notes partagées (faux Roblox et mise en place du banc a50, tweens simulés d'a186 et d'a189), comme veilmask.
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
LABEL="banc hudmaskintent (intention gardée par le masque du HUD)"
B="$NOTES/a50-banc"
X="$NOTES/a186-banc"
Y="$NOTES/a189-banc"
if ! grep -q "function HudMask.SetShown" "$SRC/client/Controllers/UI/HudMask.luau" 2>/dev/null || [ ! -f "$SRC/client/Controllers/EventBannerController.luau" ]; then
	echo "$LABEL : SAUTÉ, pas de HudMask.SetShown ou d'EventBannerController dans $SRC : 0 vérification(s), 0 échec(s)"
	exit 0
fi
FILES="shared client/Controllers/UI client/Controllers/ZoneBannerController.luau client/Controllers/EventBannerController.luau server/Services/DataService.luau server/Services/ToolService.luau server/Services/ShopService.luau client/Controllers/WeaponShopController.luau client/Controllers/UpgradeController.luau"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
total=0
failed=0
for PASS in on off; do
	COPY="$TMP/src-$PASS"
	cp -r "$SRC" "$COPY"
	F="$COPY/shared/Config/Features.luau"
	if [ "$PASS" = "on" ]; then V=true; else V=false; fi
	# Base d'avant le correctif : lignes absentes, ajoutées en tête de la table (le code n'en tient pas compte : rouge en « on »).
	grep -q "^	HudMaskIntent = " "$F" || perl -0pi -e 's/^(local Features = \{\r?\n)/$1\tHudMaskIntent = false,\n\tHudMaskIntentDev = false,\n/m' "$F"
	perl -pi -e "s/^(\\t)HudMaskIntent = (true|false),/\${1}HudMaskIntent = $V,/; s/^(\\t)HudMaskIntentDev = (true|false),/\${1}HudMaskIntentDev = $V,/; s/^(\\t)EventPillsV4 = (true|false),/\${1}EventPillsV4 = false,/; s/^(\\t)EventPillsV4Dev = (true|false),/\${1}EventPillsV4Dev = false,/" "$F"
	if ! grep -q "^	HudMaskIntent = $V," "$F" || ! grep -q "^	HudMaskIntentDev = $V," "$F"; then echo "  $PASS : interrupteurs pas posés"; failed=$((failed + 1)); continue; fi
	OUT="$TMP/run.$PASS.luau"
	{
		printf 'HMI_PASS = "%s"\n' "$PASS"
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
# Lu (F-074) : plus aucune écriture directe d'Enabled dans les deux contrôleurs du lot C, hors repli sans HudMask (setEnabled)
# et l'ancien correctif a237 gardé pour l'interrupteur coupé. Une écriture directe ajoutée échappe au masque : rouge.
lu() { total=$((total + 1)); local n; n=$(grep -cE '\.Enabled = ' "$SRC/$2"); if [ "$n" = "$3" ]; then [ "${VERBOSE:-}" = "1" ] && echo "  ok   lu : $1"; else echo "  ÉCHEC lu : $1 ($n au lieu de $3)"; failed=$((failed + 1)); fi; }
lu "ZoneBannerController : 2 écritures directes d'Enabled (repli, a237 coupé)" client/Controllers/ZoneBannerController.luau 2
lu "EventBannerController : 1 écriture directe d'Enabled (repli)" client/Controllers/EventBannerController.luau 1
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

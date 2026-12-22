#!/usr/bin/env bash
# Le faux Roblox d'a32 suppose les interrupteurs d'avant l'alignement (comme l1001, l898) : copie de src par sortie-lot1-banc/coupe.sh, puis
# chaque passe pose les interrupteurs qu'elle teste. La partie index lit le src donné, tel quel (vrai catalogue : 12 objets par zone).
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then export PETITSECRANS_SRC="$(cd "${1:-/c/StealAShop}" && pwd)/src"; L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc petitsecrans (22/12, lot petits-ecrans, Features.SmallScreens2212 et BubbleScreenSize) : vrai code, faux Roblox. Trois parties :
#   ecrans  L-801 (Upgrades, avec le vrai SkillTreeService), L-337 (CrateLoop), L-456 points 2 et 3 (bulle), L-607 (contour),
#           L-489 point 1 (TitleShadow), L-927 (GIVE), L-350 c (WinGlow) ;
#   alerte  L-898 (objet volé en 3D), sur les vrais services de vol ;
#   index   L-930 (canevas de l'Index), écran validé de Clément (tools/clement/f2r_ui_index_code_pret.luau), 6 puis 7 zones.
# Passes : on (allumé), off (coupé : comme avant), taille (en plus, BubbleScreenSize), zone7 (Index, zone 7 allumée). Arbre sans l'interrupteur (base) : il est ajouté à la copie, « on » rougit sur ce
# qui n'est pas branché et « off » reste vert. Fonctions privées : rendues par un ajout en fin de copie (__bench), code inchangé.
#   bash run.sh [racine du dépôt] [ecrans alerte index]      VERBOSE=1 : sortie complète
# Entrée du lanceur :  "petitsecrans:$REPO/tools/ironix/bancs/petitsecrans-banc/run.sh:$REPO"
set -u
H="$(cd "$(dirname "$0")" && pwd)"
NOTES="${NOTES_BANCS:-}"
if [ -z "$NOTES" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"; command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && NOTES="$d"; done
fi
O="$NOTES/a37-banc/autres-bancs/a32-banc"
B="$NOTES/a117-banc/autres-bancs/a40-v3"
A53="$NOTES/a53-banc"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
shift || true
SRC="$ROOT/src"
COUPE="$SRC"
PLEIN="${PETITSECRANS_SRC:-$SRC}"
LUAU="$HOME/.rokit/bin/luau.exe"
PARTS="${*:-ecrans alerte index}"
LABEL="banc petitsecrans (SmallScreens2212)"
PRET="$H/../../../clement/f2r_ui_index_code_pret.luau"
for f in "$O/setup.luau" "$B/setup.luau" "$PRET"; do [ -f "$f" ] || { echo "$LABEL : $f introuvable : 0 vérification(s), 1 échec(s)"; exit 1; }; done
sources() {
	(cd "$SRC" && find "$@" -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
OUTDIR="$(mktemp -d)"
trap 'rm -rf "$OUTDIR"' EXIT
# faux Roblox d'a32, plus deux services et la classe ViewportFrame
sed 's/^\t\tContentProvider = ContentProvider,$/\t\tContentProvider = ContentProvider,\n\t\tGuiService = { ReducedMotionEnabled = false },\n\t\tUserInputService = { InputBegan = newSignal(), InputChanged = newSignal(), LastInputTypeChanged = newSignal(), TouchEnabled = false, KeyboardEnabled = true },/; s/^\tFrame = { "GuiObject", "GuiBase2d" },$/&\n\tViewportFrame = { "GuiObject", "GuiBase2d" },/' "$O/stubs.luau" > "$OUTDIR/stubs.luau"
{ grep -q "GuiService = {" "$OUTDIR/stubs.luau" && grep -q "ViewportFrame = {" "$OUTDIR/stubs.luau"; } || { echo "$LABEL : services pas ajoutés au faux Roblox : 0 vérification(s), 1 échec(s)"; exit 1; }
VOL="server/Services/TheftAlertService.luau server/Services/PvPService.luau server/Services/BatService.luau server/Services/StatsService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/WindowService.luau server/Services/CarryService.luau client/Controllers/TheftAlertController.luau client/Controllers/BatController.luau client/Controllers/ShelfBoxController.luau"
total=0; failed=0
for part in $PARTS; do
	PASSES="on off"
	SRC="$COUPE"
	[ "$part" = "ecrans" ] && PASSES="on taille off"
	[ "$part" = "index" ] && PASSES="on zone7 off" && SRC="$PLEIN"
	for pass in $PASSES; do
		OUT="$OUTDIR/$part.$pass.luau"
		{
			printf -- '--!nocheck\nSCENARIO = "%s"\n' "$pass"
			if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
			if [ "$part" = "index" ]; then
				cat "$B/stubs.luau" "$B/ext29.luau" "$B/ext38.luau" "$B/stub-anticheat.luau" "$A53/ext51.luau" "$B/ext67.luau"
				sources shared server/Services/{IndexService,MonetizationService,DataService,DisplayService,PlotService,TrainingService,UnboxService,StatsService,ToolService,ShopService,PvPService,ContractChecker,CosmeticService,InventoryService}.luau client/Controllers/IndexController.luau client/Controllers/UI/Motion.luau
				cat "$H/commun.luau"
				printf 'setFeature("Index", true)\nsetFeature("IndexF2R", true)\nsetFeature("IndexPreferV19", true)\n'
				[ "$pass" = "zone7" ] && printf 'setFeature("Zone7", true)\n'
				python -X utf8 "$H/../indexf2r-banc/f2r_gui.py" "$(cygpath -w "$PRET")" "$(cygpath -w "$OUTDIR/gui.luau")" > /dev/null
				cat "$B/setup.luau" "$A53/autres-bancs/compat51.luau" "$B/lib67.luau" "$OUTDIR/gui.luau"
			else
				cat "$OUTDIR/stubs.luau" "$O/ext29.luau" "$O/ext32.luau" "$O/../stub-anticheat.luau"
				if [ "$part" = "ecrans" ]; then
					sources shared client/Controllers/UI $VOL server/Services/SkillTreeService.luau server/Services/ArmoredVanService.luau client/Controllers/{UpgradesListController,BubbleController,WheelController,UpgradeController,AdminController}.luau
				else
					sources shared client/Controllers/UI $VOL
				fi
				cat "$H/commun.luau" "$O/setup.luau"
			fi
			cat "$H/tests.$part.luau"
		} | tr -d '\r' > "$OUT"
		out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
		line=$(printf '%s\n' "$out" | grep -E "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
		if [ -z "$line" ]; then
			printf '%s\n' "$out" | tail -25
			echo "  $part $pass : arrêté avant la fin (erreur ci-dessus)"
			failed=$((failed + 1)); continue
		fi
		if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" | sed "s/^/[$part $pass] /" || true; fi
		c=$(printf '%s' "$line" | grep -oE '[0-9]+ vérification' | grep -oE '[0-9]+')
		f=$(printf '%s' "$line" | grep -oE '[0-9]+ échec' | grep -oE '[0-9]+')
		echo "  $part $pass : $c contrôles, $f raté(s)"
		total=$((total + c)); failed=$((failed + f))
	done
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

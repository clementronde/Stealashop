#!/usr/bin/env bash
# Banc sonsevents2512 (L-1057, Clément 25/12, Features.MomentSounds) : les sons des événements et des scènes home run et police, avec le vrai
# code, sur les faux Roblox de bancs existants. Trois variantes : sons posés ; aucun son posé ; sons posés et interrupteur coupé.
#   ecrans   (eventtop-banc)     Event_Start, un seul par début, pas à l'arrivée, le son propre du thème l'emporte ; Event_DiscoEnd
#   decor    (discovolcan-banc)  volcan, météores (quatre impacts à la fois au plus), caisse de la boule
#   scenes   (scenes2412-banc)   home run court et long, mur, vol coupé, arrestation
# Entrée du lanceur :  "sonsevents2512:$REPO/tools/ironix/bancs/sonsevents2512-banc/run.sh:$REPO"
#   bash run.sh [racine du dépôt] [parties…]      VERBOSE=1 : lignes ok ; SORTIE=<dossier> : programmes et sorties gardés
set -u
ME="$(cd "$(dirname "$0")" && pwd)"; BANCS="$ME/.."
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && { NOTES="$d"; break; }; done
fi
N="${NOTES:-}"
ROOT="${1:-$(git -C "$ME" rev-parse --show-toplevel)}"; ROOT="${ROOT%/src}"; shift || true
SRC="$ROOT/src"; LUAU="$HOME/.rokit/bin/luau.exe"; LABEL="banc sonsevents2512 (sons des événements et du home run, L-1057)"
PARTIES="${*:-ecrans-pose ecrans-absent ecrans-coupe decor-pose decor-absent decor-coupe
courtsons-H-pose courtsons-V-pose courtsons-H-absent courtsons-V-coupe courtsonsmur-V-pose courtsonscoupe-H-pose courtsonscoupe-V-coupe
sonslong-H-pose sonslong-V-pose sonspolice-P-pose sonspolice-P-absent}"
if [ ! -f "$SRC/shared/Cutscene/Sounds.luau" ]; then echo "$LABEL : SAUTÉ, arbre d'avant : 0 vérification(s), 0 échec(s)"; exit 0; fi
A32="$N/a37-banc/autres-bancs/a32-banc"; A30="$N/a66-banc/autres-bancs/a30-banc"
[ -f "$A32/setup.luau" ] && [ -f "$A30/stubs.luau" ] || { echo "$LABEL : faux Roblox introuvable ($N) : 0 vérification(s), 1 échec(s)"; exit 1; }
if [ -n "${SORTIE:-}" ]; then TMP="$SORTIE"; mkdir -p "$TMP"; else TMP="$(mktemp -d)"; trap 'rm -rf "${TMP:?}"' EXIT; fi
propre() { tr -d '\r' < "$1"; }
sources() { # <fichiers et dossiers de src>
	(cd "$SRC" && find "$@" -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
S=server/Services C=client/Controllers
COUPE='if VARIANTE == "coupe" then local n; SOURCES["shared/Config/Features.luau"], n = string.gsub(SOURCES["shared/Config/Features.luau"], "(\n%s+MomentSoundsD?e?v? = )true,", "%1false,"); assert(n == 2, "interrupteur introuvable") end'
ecrans() {
	echo "VERBOSE = $([ "${VERBOSE:-}" = 1 ] && echo true || echo false) VARIANTE = \"$1\" SOURCES = {} SONS = {}"
	sources shared $C/UI/HudMask.luau $C/UI/TopSlot.luau $C/UI/TopSpace.luau $C/UI/HudDevice.luau $C/EventTop $C/EventTopController.luau $C/EventPillsController.luau $C/EventThemeController.luau $S/EventTopService.luau
	# Le faux Roblox d'eventtop, avec des sons (Play, Ended), Lighting, SoundService et Debris.
	propre "$BANCS/eventtop-banc/monde.luau" | perl -0pe '
		s/function s:Fire\(/function s:Once(fn) return s:Connect(fn) end\n\tfunction s:Fire(/ or die;
		s/Activated = signal\(\),/Activated = signal(), Ended = signal(), ChildRemoved = signal(), TextTransparency = 0, AbsoluteSize = Vector2.new(0, 0), AbsolutePosition = Vector2.new(0, 0),/ or die;
		s/function Node:Destroy\(\)/function Node:Play() table.insert(SONS, { t = CLOCK, name = self.Name, parent = self.Parent.Name, sound = self }) end\nfunction Node:Destroy()/ or die;
		s/ReplicatedStorage = rs, StarterGui/Lighting = Instance.new("Lighting"), SoundService = Instance.new("SoundService"), Debris = { AddItem = function() end }, ReplicatedStorage = rs, StarterGui/ or die;
		s/if opts.start then opts.start\(W\) end/W.rs, W.controllers = rs, controllers\n\tif opts.start then opts.start(W) end/ or die;'
	echo "function compte() return checks, fails end"
	propre "$BANCS/eventtop-banc/ecran.luau"; propre "$ME/ecrans.luau"
}
decor() {
	printf -- '--!nocheck\nSCENARIO = "on" DEPART = "rue" VARIANTE = "%s"\n' "$1"
	[ "${VERBOSE:-}" = 1 ] && echo "VERBOSE = true"
	cat "$A30/stubs.luau" "$A30/../stub-anticheat.luau"
	sources shared $S/BatService.luau $S/CarryService.luau $S/GuardService.luau $S/StoreHeistService.luau $S/WindowService.luau $S/ToolService.luau $S/StatsService.luau $S/TruckEventService.luau $S/Heist $S/ItemRainService.luau $S/EventActionsService.luau $C/BatController.luau $C/HitController.luau $C/TruckController.luau $C/SkyController.luau $C/EventThemeController.luau $C/EventDecorController.luau $C/EventDecor
	echo "$COUPE"
	propre "$BANCS/discovolcan-banc/pre.luau"
	cat "$N/a134-banc/levier-force.luau" "$N/a134-banc/coups-en-rafale.luau" "$N/a202-banc/pre.luau" "$A30/setup.luau"
	cat "$N/a114-banc/autres-bancs/a103-banc/head.luau" "$N/a202-banc/head.luau" "$N/a453-banc/harnais/head453.luau"
	propre "$BANCS/discovolcan-banc/client.luau"
	propre "$BANCS/discovolcan-banc/tests.luau" | awk '/^if MODE ~= "on" then/ { exit } { print }'
	propre "$ME/decor.luau"
}
scenes() { # <scénario> <vue> <variante>
	local vue; case "$2" in H) vue=Hitter ;; V) vue=Victim ;; P) vue=Police ;; esac
	[ "${VERBOSE:-}" = 1 ] && echo "VERBOSE = true"
	echo "SCENARIO = \"$1\" VIEW = \"$vue\" SHOP = 4 SWITCHES = \"on\" LABEL = \"$1-$2-$3\" VARIANTE = \"$3\""
	cat "$A32/stubs.luau" "$A32/ext29.luau" "$A32/ext32.luau"; propre "$BANCS/scenes2412-banc/ext.luau"; cat "$A32/../stub-anticheat.luau"
	sources shared $S/TheftAlertService.luau $S/PvPService.luau $S/BatService.luau $S/StatsService.luau $S/DisplayService.luau $S/PlotService.luau $S/WindowService.luau $S/CarryService.luau $S/SkillTreeService.luau $S/GlassThrowService.luau $S/LockTrapService.luau $S/NightCycleService.luau $S/GuardService.luau $S/CutsceneService.luau $C/UI $C/GlassThrow $C/Cutscene $C/CutsceneController.luau $C/TheftAlertController.luau $C/BatController.luau $C/ShelfBoxController.luau
	echo "$COUPE"
	# Les six boutiques à leur place, comme scenes2412-banc/run.sh.
	propre "$A32/setup.luau" | sed -E \
		-e 's/^makeShop\(1, .*/makeShop(1, CFrame.new(-42, 0, 217))/' \
		-e 's/^makeShop\(2, .*/makeShop(2, CFrame.new(-143.099, 0, 147.785) * CFrame.Angles(0, math.rad(-45), 0))/' \
		-e 's/^makeShop\(3, .*/makeShop(3, CFrame.new(-201, 0, 40) * CFrame.Angles(0, math.rad(-90), 0))/' \
		-e 's/^makeShop\(4, .*/makeShop(4, CFrame.new(-201, 0, -40) * CFrame.Angles(0, math.rad(-90), 0))/' \
		-e 's/^makeShop\(5, .*/makeShop(5, CFrame.new(-143.099, 0, -147.785) * CFrame.Angles(0, math.rad(-135), 0)) makeShop(6, CFrame.new(-42, 0, -217) * CFrame.Angles(0, math.pi, 0))/'
	propre "$BANCS/scenes2412-banc/monde.luau"
	propre "$BANCS/scenes2412-banc/tests.luau"; propre "$BANCS/scenes2412-banc/court.luau"; propre "$ME/scenes.luau"
	printf 'RUN[SCENARIO]()\nsummary(`scénario {LABEL}`)\n'
}
partie() {
	local f="$TMP/$1.luau"
	case "$1" in
		ecrans-*) ecrans "${1#*-}" > "$f" ;;
		decor-*) decor "${1#*-}" > "$f"; sed -E -i -f "$N/f56-banc/patches/a202.sed" "$f" ;;
		*) local a b c; IFS=- read -r a b c <<< "$1"; scenes "$a" "$b" "$c" > "$f" ;;
	esac
	timeout 200 "$LUAU" "$(cygpath -w "$f")" > "$TMP/$1.txt" 2>&1
}
n=0
for p in $PARTIES; do partie "$p" & n=$((n + 1)); [ $((n % ${EN_PARALLELE:-7})) = 0 ] && wait; done; wait
total=0; failed=0
for p in $PARTIES; do
	line="$(grep -E "^PARTIE |[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" "$TMP/$p.txt" | tail -1)"
	case "$line" in
		"") grep -vE "^    \[|^TRACE|^ *ok " "$TMP/$p.txt" | tail -14 | cut -c1-300; echo "  $p : arrêté avant la fin"; failed=$((failed + 1)); continue ;;
		PARTIE*) c=$(echo "$line" | cut -d' ' -f2); f=$(echo "$line" | cut -d' ' -f3) ;;
		*) c=$(printf '%s' "$line" | sed -E 's/^(.* )?([0-9]+) vérification.*/\2/'); f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/') ;;
	esac
	if [ "${VERBOSE:-}" = 1 ]; then cat "$TMP/$p.txt"; else grep -E "ÉCHEC|ERREUR" "$TMP/$p.txt" | cut -c1-300 | head -20; fi
	echo "  $p : $c contrôles, $f raté(s)"
	total=$((total + c)); failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
[ "$failed" -eq 0 ]

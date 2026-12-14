#!/usr/bin/env bash
# Comme les bancs voisins (DEV = PROD, 11/12) : le faux Roblox d'a32 suppose les interrupteurs de main d'avant l'alignement ; le
# banc tourne sur une copie de src où le relevé tools/ironix/sortie-v1-candidate.changements.tsv est remis à main
# (sortie-lot1-banc/coupe.sh) ; chaque scénario pose ensuite lui-même les interrupteurs qu'il teste (tests.luau).
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc l898 (13/12, L-898 : alerte de vol v4 et bloc POLICE, UI-021 v4 ; Features.TheftAlertV4 / TheftAlertV4Dev). Deux parties, chacune
# sur son faux Roblox, passes « on » (interrupteur allumé, …Dev coupé) et « off » (coupé : comme avant) :
#   alerte  vrais TheftAlertController, PvPService, PlotService… (faux Roblox d'a32, comme l824) : faux UI_TheftAlert v4 de Clément ;
#           « HIT THEM! », icône ICON_<ItemId>, revenu « $X/s », aucun chrono, Banner@PoliceStackY avec le bloc POLICE (bouchon
#           HudController), intrusion sans objet, objet sans icône ; coupé : rien d'ajouté n'est touché ;
#   hud     vrai HudController (harnais d'a21-hud, copie a126, bouchon HeistController d'a149) : « POLICE\n9s » ou « POLICE IN 9s »,
#           rouge à 3 s et dégradés gardés, IsPoliceTimerShown.
# Arbre sans Features.TheftAlertV4 : « on » rougit (défaut reproduit), « off » passe pour la partie hud.
# Entrée du lanceur :  "l898:$REPO/tools/ironix/bancs/l898-banc/run.sh:$REPO"
#   bash run.sh [racine du dépôt] [parties : alerte hud]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
NOTES="${NOTES_BANCS:-}"
if [ -z "$NOTES" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"; command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && NOTES="$d"; done
fi
O="$NOTES/a37-banc/autres-bancs/a32-banc"
N="$H/../notes"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
shift || true
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
PARTS="${*:-alerte hud}"
LABEL="banc l898 (alerte de vol v4 et bloc POLICE)"
[ -f "$O/setup.luau" ] || { echo "$LABEL : mise en place d'a32 introuvable ($O) : 0 vérification(s), 1 échec(s)"; exit 1; }
sources() {
	(cd "$SRC" && find "$@" -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
OUTDIR="$(mktemp -d)"
trap 'rm -rf "$OUTDIR"' EXIT
total=0; failed=0
tally() { # $1 libellé, $2 sortie
	local line c f
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$2"; else printf '%s\n' "$2" | grep -E "ÉCHEC|ERREUR" | sed "s/^/[$1] /" || true; fi
	line=$(printf '%s\n' "$2" | grep -E "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then printf '%s\n' "$2" | tail -25; echo "  $1 : arrêté avant la fin"; failed=$((failed + 1)); return; fi
	c=$(printf '%s' "$line" | grep -oE '[0-9]+ vérification' | grep -oE '[0-9]+')
	f=$(printf '%s' "$line" | grep -oE '[0-9]+ échec' | grep -oE '[0-9]+')
	echo "  $1 : $c contrôles, $f raté(s)"
	total=$((total + c)); failed=$((failed + f))
}
for part in $PARTS; do
	for pass in on off; do
		OUT="$OUTDIR/$part.$pass.luau"
		if [ "$part" = "alerte" ]; then
			FILES="shared client/Controllers/UI server/Services/TheftAlertService.luau server/Services/PvPService.luau server/Services/BatService.luau server/Services/StatsService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/WindowService.luau server/Services/CarryService.luau client/Controllers/TheftAlertController.luau client/Controllers/BatController.luau client/Controllers/ShelfBoxController.luau"
			{
				echo "SCENARIO = \"$pass\""
				cat "$O/stubs.luau" "$O/ext29.luau" "$O/ext32.luau"
				cat "$O/../stub-anticheat.luau"
				sources $FILES
				cat "$O/setup.luau"
				tr -d '\r' < "$H/tests.alert.luau"
			} > "$OUT"
		else
			H21="$N/a126-banc/autres-bancs/a21-hud"
			FILES="shared client/Controllers/UI client/Controllers/HudController.luau client/Controllers/SkyController.luau"
			if [ "$pass" = "on" ]; then V=true; else V=false; fi
			{
				echo "SCENARIO = \"$pass\""
				cat "$H21/stubs.luau" "$N/a62-banc/autres-bancs/ext-motion.luau"
				sources $FILES
				# l'interrupteur : posé sur la copie de Features lue par le faux Roblox
				printf 'do local t = SOURCES["shared/Config/Features.luau"]\nfor _, n in { "TheftAlertV4", "TheftAlertV4Dev" } do local v = (n == "TheftAlertV4") and %s or false\n t = string.gsub(t, "\\n(%%s+)" .. n .. " = %%a+,", "\\n%%1" .. n .. " = " .. tostring(v) .. ",") end\nSOURCES["shared/Config/Features.luau"] = t end\n' "$V"
				cat "$N/a165-banc/autres-bancs/a149/hud-stub.luau"
				sed -n '16,120p' "$H21/tests.luau" | sed 's/new("TextLabel", { Name = "HeistTimer", Text = "HEIST: 7s", Visible = false }, hud)/new("TextLabel", { Name = "HeistTimer", Text = "HEIST: 7s", Visible = false, TextColor3 = CLEMENT_TIMER_COLOR }, hud)/'
				tr -d '\r' < "$H/tests.hud.luau"
			} > "$OUT"
			# remote ReturnToBase retiré par a438 : plus rien à écouter (même correctif que les bancs voisins d'a21-hud)
			perl -0 -pi -e 's/\nNetS\.Server\.ReturnToBase:Connect\(function\(player\)\n\tif player == P1 then\n\t\tpressed \+= 1\n\tend\nend\)\n/\n/' "$OUT"
		fi
		out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
		tally "$part $pass" "$out"
	done
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

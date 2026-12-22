#!/usr/bin/env bash
# Banc reseau2112 (Cantin 21/12, lot N3 réseau et téléphone) : cinq corrections de coût, chacune comparée à l'ancien chemin.
#   van     vrai ArmoredVanController, VanCountdown, VanBillboard : même texte et même taille à chaque image, moins de calculs
#   porte   vrai PlotDoorController : mêmes positions des vantaux à chaque image, moins de lectures de distance
#   hud     vrai HudController : mêmes textes à chaque image (compte à rebours, chrono, potion), moins de lectures
#   pnj     vrai Npc/FarPace, garde farStroll de WitnessService, vrai PasserbyService (faux Roblox du banc a590)
#   caisse  DisplayService.registerAttributeOff, et aucun écran ne lit CashRegister
# Passes : on (interrupteurs allumés), off (les cinq à false dans la copie : chemin d'avant), puis un mutant par correction
# (copie de src) qui doit rougir.
#   bash run.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(cd "$H/../../../.." && pwd)}"; ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
A590="${A590:-C:/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3/a590-banc}"
NAME="banc reseau2112 (réseau et téléphone, lot N3)"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
total=0; failed=0
SWITCHES="HudIdleLite|VanBarsLite|PlotDoorLite|NpcFarPace|RegisterAttributeOff"
src() { printf 'local %s = [==========[\n' "$1"; tr -d '\r' < "$2"; printf '\n]==========]\n'; }
lire() { # lire <copie> : FEATURES = les dix lignes de la copie
	printf 'local FEATURES = {'
	tr -d '\r' < "$1/shared/Config/Features.luau" | sed -nE "s/^\t(($SWITCHES)(Dev)?) = (true|false),$/ \1 = \4,/p" | tr '\n' ' '
	printf '}\n'
}
passe() { # passe <copie> <on|off> <partie> -> "vérifications échecs"
	local C="$1" OUT="$TMP/$3.luau" out line
	{
		lire "$C"; echo "local EXPECT_ON = $([ "$2" = on ] && echo true || echo false)"
		if [ "$3" = client ]; then
			src VAN "$C/client/Controllers/ArmoredVanController.luau"
			src COUNTDOWN "$C/shared/VanCountdown.luau"
			src BILLBOARD "$C/shared/VanBillboard.luau"
			src VANCFG "$C/shared/Config/ArmoredVan.luau"
			src FREEZE "$C/shared/Config/DeepFreeze.luau"
			src PERFLITE "$C/shared/PerfLite.luau"
			src DOOR "$C/client/Controllers/PlotDoorController.luau"
			src HUD "$C/client/Controllers/HudController.luau"
			tr -d '\r' < "$C/server/Services/DisplayService.luau" | sed -n '/^local function registerAttributeOff/,/^end/p' > "$TMP/reg.luau"
			src REGISTER "$TMP/reg.luau"
			tr -d '\r' < "$H/client.luau"
		else
			src FARPACE "$C/server/Services/Npc/FarPace.luau"
			tr -d '\r' < "$C/server/Services/WitnessService.luau" | sed -n '/^local function strolling/,/^end/p; /^local function farStroll/,/^end/p' > "$TMP/stroll.luau"
			src STROLL "$TMP/stroll.luau"
			echo "SOURCES = {}"
			for f in server/Services/PasserbyService server/Services/Npc/NpcAvoid shared/Config/DeepFreeze shared/Config/Features shared/Config/Passerby shared/Config/Witness shared/Contract/Animations shared/Contract/Find; do
				printf 'SOURCES["%s.luau"] = [==========[\n' "$f"; tr -d '\r' < "$C/$f.luau"; printf '\n]==========]\n'
			done
			tr -d '\r' < "$A590/harness.luau"
			tr -d '\r' < "$H/pnj.luau"
		fi
	} > "$OUT"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -15 >&2; echo "0 999"; return; fi
	[ "${4:-}" = muet ] || printf '%s\n' "$out" | grep -E "ÉCHEC|mesure" >&2
	printf '%s\n' "$line" | sed -E 's/^([0-9]+) .*, ([0-9]+) .*/\1 \2/'
}
for PASS in on off; do
	COPY="$TMP/src-$PASS"; cp -r "$ROOT/src" "$COPY"
	[ "$PASS" = off ] && perl -pi -e "s/^(\\t(?:$SWITCHES)(?:Dev)?) = true,/\$1 = false,/" "$COPY/shared/Config/Features.luau"
	for part in client pnj; do
		r=$(passe "$COPY" "$PASS" "$part"); echo "  passe $PASS, $part : ${r% *} vérification(s), ${r#* } échec(s)"
		total=$((total + ${r% *})); failed=$((failed + ${r#* }))
	done
done
# Aucun écran ne lit CashRegister : le seul lecteur est l'API de DisplayController, que personne n'appelle.
n=$(grep -rlE '"CashRegister"' "$ROOT/src/client" | grep -v "DisplayController.luau" | wc -l)
m=$(grep -rE 'OnRegisterChanged|DisplayController\.GetRegister|[Dd]isplay\w*\.GetRegister' "$ROOT/src/client" | grep -v "DisplayController.luau" | wc -l)
total=$((total + 2)); [ "$n" = 0 ] || { echo "  ÉCHEC CashRegister lu par $n autre(s) fichier(s) client"; failed=$((failed + 1)); }
[ "$m" = 0 ] || { echo "  ÉCHEC OnRegisterChanged / GetRegister utilisés par le client"; failed=$((failed + 1)); }
total=$((total + 1)); tr -d '\r' < "$ROOT/src/server/Services/DisplayService.luau" | grep -qF 'if shown ~= account.shownRegister and not registerAttributeOff() then' || { echo "  ÉCHEC DisplayService : garde absente"; failed=$((failed + 1)); }
mutant() { # mutant <nom> <partie> <fichier> <expression perl>
	local COPY="$TMP/src-mutant" r avant
	rm -rf "$COPY"; cp -r "$ROOT/src" "$COPY"; avant=$(md5sum < "$COPY/$3")
	perl -0pi -e "$4" "$COPY/$3"
	total=$((total + 1))
	if [ "$avant" = "$(md5sum < "$COPY/$3")" ]; then echo "  ÉCHEC mutant $1 : non appliqué"; failed=$((failed + 1)); return; fi
	r=$(passe "$COPY" on "$2" muet 2>/dev/null); r=${r#* }
	echo "  mutant $1 : $r échec(s) (attendu > 0, pas 999)"
	{ [ "$r" -gt 0 ] && [ "$r" != 999 ]; } || { echo "  ÉCHEC mutant $1 : le banc ne rougit pas"; failed=$((failed + 1)); }
}
mutant "texte du fourgon en retard" client shared/VanCountdown.luau 's/return waiting \+ math\.max\(/return waiting + 1 + math.max(/'
mutant "taille du fourgon figée trop près" client client/Controllers/ArmoredVanController.luau 's/distance > bar\.Gui\.MaxDistance \+ LITE_MARGIN/distance > 100/'
mutant "porte relue trop tard" client client/Controllers/PlotDoorController.luau 's/LITE_SPEED = 400/LITE_SPEED = 20/; s/LITE_MAX_WAIT = 0\.1/LITE_MAX_WAIT = 5/'
mutant "chrono du HUD oublié" client client/Controllers/HudController.luau 's/if shownSeconds ~= nil or shownPolice or next\(timers\) ~= nil then/if false then/'
mutant "potion du HUD oubliée" client client/Controllers/HudController.luau 's/if \(potion ~= nil and potion > now\) ~= strengthPotionOn then/if false then/'
mutant "PNJ ralenti près d'un joueur" pnj server/Services/Npc/FarPace.luau 's/<= NEAR then/< 0 then/'
mutant "PNJ ralenti dans un virage" pnj server/Services/Npc/FarPace.luau 's/flatDistance\(goal, position\) <= GOAL_MARGIN/false/'
echo "$NAME : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

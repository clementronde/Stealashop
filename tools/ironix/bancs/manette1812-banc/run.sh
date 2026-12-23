#!/usr/bin/env bash
# Banc manette1812 (Cantin 18/12 : adaptation à la manette, Features.GamepadSupport / GamepadSupportDev). Vrais Config/DeepFreeze,
# Gamepad, Features, Lockpick, Shared/Gamepad, Contract/Find, Controllers/GamepadController et Controllers/UI/LockpickSkin sur
# un faux arbre Roblox ; passe allumée et passe coupée (LiveFeatures.On faux) dans tests.luau (pas de banc manette d'avant :
# a419 n'en a pas). Échoue sur l'arbre d'avant (pas de GamepadSupport, de Popups ni de Gamepad.Clickable).
# L-974 : vrais StarterPackOfferController et PollController (B ferme l'offre et le sondage) ; banc d'avant : tests.luau.avant-l974.
# 23/12 : cartes (Config/Gamepad.Cards), sondage pendant une fuite, sortie du HUD ; mutants : MUTANTS=1.
# Usage : bash run.sh <racine du dépôt>
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
OUT="$(mktemp -d)/manette1812.luau"
FILES="shared/Config/Tutorial.luau shared/Config/DeepFreeze.luau shared/Config/Gamepad.luau shared/Config/Features.luau shared/Config/Lockpick.luau shared/Gamepad.luau shared/Contract/Find.luau client/Controllers/GamepadController.luau client/Controllers/UI/LockpickSkin.luau client/Controllers/UI/Motion.luau client/Controllers/RewardsController.luau client/Controllers/LockpickController.luau client/Controllers/StarterPackOfferController.luau client/Controllers/PollController.luau client/Controllers/HudMenuController.luau client/Controllers/PromptDynamicController.luau shared/Config/Monetization.luau shared/Config/Boosts.luau"
for f in $FILES; do
	if [ ! -f "$ROOT/src/$f" ]; then
		echo "banc manette1812 : $f absent : 0 vérification(s), 1 échec(s)"
		exit 1
	fi
done
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	for f in $FILES; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"
		tr -d '\r' < "$ROOT/src/$f"
		printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error|Error" || true; fi
line=$(printf '%s\n' "$out" | grep -E "^banc manette1812 : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -25; echo "banc manette1812 : arrêté avant la fin : 0 vérification(s), 1 échec(s)"; exit 1; fi
if [ -n "${MUTANTS:-}" ]; then # 23/12 : chaque mutant doit être rouge
	M="$(mktemp -d)"; trap 'rm -rf "$M"' EXIT
	mutant() { # <nom> <fichier> <perl>
		rm -rf "$M/src"; mkdir -p "$M"; cp -r "$ROOT/src" "$M/src"
		perl -0pi -e "$3" "$M/src/$2"
		if cmp -s "$M/src/$2" "$ROOT/src/$2"; then echo "mutant $1 : ÉCHEC, rien changé"; bad=1; return; fi
		if o=$(MUTANTS= bash "$H/run.sh" "$M"); then echo "mutant $1 : ÉCHEC, reste vert"; bad=1
		elif printf '%s' "$o" | grep -q "arrêté avant"; then echo "mutant $1 : ÉCHEC, arrêté"; bad=1
		else echo "mutant $1 : rouge ($(printf '%s\n' "$o" | grep -c "^ÉCHEC"))"; fi
	}
	bad=0; G=client/Controllers/GamepadController.luau
	mutant sondage-prend-la-main $G 's/elseif cards\[gui\] or playing\(\) then/elseif cards[gui] then/'
	mutant poursuite-garde $G 's/if not cards\[gui\] and selected and selected:IsDescendantOf\(gui\) then/if false then/'
	mutant carte-pendant-pose $G 's/inventory\.GetState\(\)\.Placing ~= nil/false/'
	mutant select-ignore-carte $G 's/elseif selected and entered and card and/elseif false and card and selected and/'
	mutant hud-sans-sortie $G 's/\tif selected then\s*select\(nil\)\s*return true\s*end/\t/'
	mutant close-faux-pris $G 's/ and fn\(\) ~= false then/ and (fn() or true) then/'
	mutant dessin-de-croix $G 's/return false -- le dessin cliquable/local _ = nil -- le dessin/'
	mutant revenge-fenetre shared/Config/Gamepad.luau 's/(\t\tUI_Poll = \{)/\t\tUI_Revenge = { Module = "TheftScreensController", Close = "Close" },\n$1/'
	mutant rangee-hors-marge client/Controllers/HudMenuController.luau 's/size\.Y \/ 2, tv\.Y\)/size.Y \/ 2, 0)/'
	mutant invite-hors-marge client/Controllers/PromptDynamicController.luau 's/math\.max\(Settings\.ScreenMargin, tv\.X\)/Settings.ScreenMargin/'
	[ "$bad" = 0 ] || exit 1
fi
echo "$line"
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
exit $((f > 0))

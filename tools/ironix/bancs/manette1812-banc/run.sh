#!/usr/bin/env bash
# Banc manette1812 (Cantin 18/12 : adaptation à la manette, Features.GamepadSupport / GamepadSupportDev). Vrais Config/DeepFreeze,
# Gamepad, Features, Lockpick, Shared/Gamepad, Contract/Find, Controllers/GamepadController et Controllers/UI/LockpickSkin sur
# un faux arbre Roblox ; passe allumée et passe coupée (LiveFeatures.On faux) dans tests.luau (pas de banc manette d'avant :
# a419 n'en a pas). Échoue sur l'arbre d'avant (pas de GamepadSupport, de Popups ni de Gamepad.Clickable).
# L-974 : vrais StarterPackOfferController et PollController (B ferme l'offre et le sondage) ; banc d'avant : tests.luau.avant-l974.
# Usage : bash run.sh <racine du dépôt>
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
OUT="$(mktemp -d)/manette1812.luau"
FILES="shared/Config/Tutorial.luau shared/Config/DeepFreeze.luau shared/Config/Gamepad.luau shared/Config/Features.luau shared/Config/Lockpick.luau shared/Gamepad.luau shared/Contract/Find.luau client/Controllers/GamepadController.luau client/Controllers/UI/LockpickSkin.luau client/Controllers/UI/Motion.luau client/Controllers/RewardsController.luau client/Controllers/LockpickController.luau client/Controllers/StarterPackOfferController.luau client/Controllers/PollController.luau shared/Config/Monetization.luau shared/Config/Boosts.luau"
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
echo "$line"
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
exit $((f > 0))

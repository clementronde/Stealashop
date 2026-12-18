#!/usr/bin/env bash
# Mutants du banc caisseraccords (copie temporaire de src, jamais le dépôt) : chacun doit faire rougir la passe indiquée.
#   bash mutants.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
CTRL="client/Controllers/ExclusiveShowcaseController.luau"
T=$'\t'
names=("plusieurs-ouverts" "leave-ne-ferme-pas" "leave-au-doigt" "pas-de-fermeture-ailleurs" "interrupteur-ignore" "survol-sans-controle")
passes=(on on on on off on)
froms=(
	"	if open ~= nil then
		open.Visible = false
	end
	if tip ~= nil then"
	"if showcase.tip == bubble and not touching() then"
	"if showcase.tip == bubble and not touching() then"
	"					closeAllTips()"
	"return Features.ShowcaseTooltip == true or (Features.ShowcaseTooltipDev == true and ProductIds.IsDev == true)"
	"			if tooltipOn() and not touching() then
				setTip(showcase, bubble)"
)
tos=(
	"	if tip ~= nil then"
	"if false then"
	"if showcase.tip == bubble then"
	"					-- mutant"
	"return true"
	"			if tooltipOn() and not touching() then
				setTip(showcase, bubble)
				setTip(showcase, nil)"
)
bad=0
for i in "${!names[@]}"; do
	TMP="$(mktemp -d)"
	cp -r "$ROOT/src" "$TMP/src"
	F="$TMP/src/$CTRL" FROM="${froms[$i]}" TO="${tos[$i]}" perl -0pi -e 'BEGIN { $f = $ENV{FROM}; $t = $ENV{TO}; $f =~ s/\n/\r\n/g; $t =~ s/\n/\r\n/g } $n = s/\Q$f\E/$t/; die "introuvable\n" unless $n' "$TMP/src/$CTRL"
	if [ $? -ne 0 ]; then
		echo "  mutant ${names[$i]} : remplacement introuvable"
		bad=$((bad + 1))
	elif PASSES="${passes[$i]}" bash "$H/run.sh" "$TMP" >"$TMP/out.txt" 2>&1; then
		echo "  mutant ${names[$i]} : VERT (le banc ne le voit pas)"
		bad=$((bad + 1))
	else
		echo "  mutant ${names[$i]} : rouge ($(grep -c 'ÉCHEC' "$TMP/out.txt") ÉCHEC) : $(grep -m1 'ÉCHEC' "$TMP/out.txt" | sed 's/^ *//')"
	fi
	rm -rf "$TMP"
done
echo "mutants caisseraccords : ${#names[@]} mutant(s), $bad non vu(s)"
exit $((bad > 0))

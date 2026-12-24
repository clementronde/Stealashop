#!/usr/bin/env bash
# Mutants du banc oddsfix (copie temporaire de src, jamais le dépôt) : chaque mutant doit faire rougir la variante « on ».
#   bash mutants.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
VIEW="client/Controllers/RobuxShop/ChanceView.luau"
DETAILS="shared/ChanceDetails.luau"
names=(
	"items-toujours"
	"exemples-gardes"
	"objets-empiles"
	"chances-caisse"
	"teinte-absente"
	"teinte-fausse"
	"teinte-sans-interrupteur"
	"l970-onglets-dans-boxtabs"
	"l970-mutations-sous-raretes"
	"l970-onglets-empiles"
	"l970-exemples-gardes"
	"l970-rangee-sans-competence"
	"l970-section-sur-caisse"
	"l970-ligne-sans-chance"
	"l970-chance-changee"
	"l970-repli-perdu"
	"titres-jamais-ecrits"
	"titres-pas-rendus"
	"titres-troisieme-colonne"
	"titres-malgre-heading"
	"active-trop-long"
	"note-trois-lignes"
	"note-sans-crochetage"
)
files=("$VIEW" "$VIEW" "$VIEW" "$DETAILS" "$VIEW" "$VIEW" "$VIEW" "$VIEW" "$VIEW" "$VIEW" "$VIEW" "$VIEW" "$VIEW" "$VIEW" "$VIEW" "$VIEW" "$VIEW" "$VIEW" "$VIEW" "$VIEW" "$VIEW" "$VIEW" "$VIEW")
variantes=(on on on on on on notint l970 l970 l970 l970 l970 l970 l970 l970 on on on on on on on on)
froms=(
	'not fix or not crate, not fix or crate'
	'			tidySection(section)'
	'					placeRows(current.items, itemRows)'
	'local percent = 100 * weights[index] / total'
	'			tintPill(frame, rarityOf(line))'
	'local color: Color3 = info.Color'
	'LiveFeatures.On("OddsRarityTint")'
	'if current.pickTabs.template then current.pickTabs else current.tabs'
	'if current.mutations.template then current.mutations else current.rarities'
	'if name == "PickTabs" then "X" else "Y"'
	'{ current.tabs, current.pickTabs, current.shelf, current.rarities, current.mutations, current.items }'
	'pickSection == current.pickTabs and not crate and offer.PickSteps ~= nil'
	'mutationSection == current.mutations and showRarities and #extraLines(offer) > 0'
	'		mutations.template = nil'
	'writeRow(frame, "RarityName", label, line, offer, mutationTexts)'
	'if current.pickTabs.template then current.pickTabs else current.tabs'
	'local rewrite = offer.WithoutWith == true or column == "Active"'
	'		setText(label, posed)'
	'local rewrite = offer.WithoutWith == true or column == "Active"'
	'headingTitles and not onHeading and rewrite'
	'Active = "WHEN ACTIVE"'
	'RoundedEnd = "%s · rounded'
	'second = string.format(TEXT.PickNote, offer.Picks or 0, offer.PickSteps)'
)
tos=(
	'not fix or not crate, true'
	'			-- mutant'
	'					-- mutant'
	'local percent = 100 * weights[index] / total * (if index == 1 then 1.1 else 1)'
	'			-- mutant'
	'local color: Color3 = Color3.new(1, 0, 1)'
	'true'
	'current.tabs'
	'current.rarities'
	'"Y"'
	'{ current.tabs, current.shelf, current.rarities, current.items }'
	'pickSection == current.pickTabs'
	'mutationSection == current.mutations'
	'		-- mutant'
	'writeRow(frame, "RarityName", label, line, offer, if mutationSection == current.mutations then nil else mutationTexts)'
	'current.pickTabs'
	'local rewrite = false'
	'		-- mutant'
	'local rewrite = offer.WithoutWith == true'
	'headingTitles and rewrite'
	'Active = "When your boost is active"'
	'RoundedEnd = "%s\nRounded'
	'second = nil'
)
bad=0
for i in "${!names[@]}"; do
	TMP="$(mktemp -d)"
	cp -r "$ROOT/src" "$TMP/src"
	F="$TMP/src/${files[$i]}" FROM="${froms[$i]}" TO="${tos[$i]}" perl -0pi -e 'BEGIN { $f = $ENV{FROM}; $t = $ENV{TO} } $n = s/\Q$f\E/$t/; die "introuvable\n" unless $n' "$TMP/src/${files[$i]}"
	if [ $? -ne 0 ]; then
		echo "  mutant ${names[$i]} : remplacement introuvable"
		bad=$((bad + 1))
	elif VARIANTES="${variantes[$i]}" bash "$H/run.sh" "$TMP" >"$TMP/out.txt" 2>&1; then
		echo "  mutant ${names[$i]} : VERT (le banc ne le voit pas)"
		bad=$((bad + 1))
	elif ! grep -q 'ÉCHEC' "$TMP/out.txt"; then
		echo "  mutant ${names[$i]} : banc arrêté sans vérification ratée (ne prouve rien)"
		bad=$((bad + 1))
	else
		echo "  mutant ${names[$i]} : rouge ($(grep -c 'ÉCHEC' "$TMP/out.txt") ÉCHEC) : $(grep -m1 'ÉCHEC' "$TMP/out.txt" | sed 's/^ *//')"
	fi
	rm -rf "$TMP"
done
echo "mutants oddsfix : ${#names[@]} mutant(s), $bad non vu(s)"
exit $((bad > 0))

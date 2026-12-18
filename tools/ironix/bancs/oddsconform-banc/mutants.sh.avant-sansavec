#!/usr/bin/env bash
# Mutants du banc oddsconform (copie temporaire de src, jamais le dépôt) : chaque mutant doit faire rougir la variante « on ».
#   bash mutants.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
D="shared/ChanceDetails.luau"
names=("vue-sans-crochetage" "sans-recalage" "double-luck-sans-gamepass" "defaut-4-sur-4" "competence-ignoree" "pas-de-vue-double-luck" "mutations-sans-server-luck" "mutations-sans-plafond")
files=("$D" "$D" "$D" "$D" "$D" "$D" "$D" "$D")
froms=(
	'luck = ChanceDetails.PickDrawLuck(luck, parts.Picks)'
	'local okDraw, drawn = pcall(recal.DrawLuck, base, luck)'
	'after.Personal = personal / passNow * math.max(passNow, passBuy)'
	'then math.floor(picks) else 0'
	'if type(level) ~= "number" or level ~= level then
			return false'
	'if key == "Luck3" or (key == "DoubleLuck" and ChanceDetails.ConformOn()) then'
	'local value = OpenLuck.Bought({ Server = p.Server })'
	'local total = math.max(boosted, 100)'
)
tos=(
	'luck = luck'
	'local okDraw, drawn = true, luck'
	'after.Personal = personal'
	'then math.floor(picks) else 4'
	'if type(level) ~= "number" or level ~= level then
			return true'
	'if key == "Luck3" then'
	'local value = 1'
	'local total = 100'
)
bad=0
for i in "${!names[@]}"; do
	TMP="$(mktemp -d)"
	cp -r "$ROOT/src" "$TMP/src"
	FROM="${froms[$i]}" TO="${tos[$i]}" perl -0pi -e 'BEGIN { $f = $ENV{FROM}; $t = $ENV{TO} } s/\r\n/\n/g; $n = s/\Q$f\E/$t/; die "introuvable\n" unless $n' "$TMP/src/${files[$i]}"
	if [ $? -ne 0 ]; then
		echo "  mutant ${names[$i]} : remplacement introuvable"
		bad=$((bad + 1))
	elif VARIANTES="on" bash "$H/run.sh" "$TMP" >"$TMP/out.txt" 2>&1; then
		echo "  mutant ${names[$i]} : VERT (le banc ne le voit pas)"
		bad=$((bad + 1))
	else
		echo "  mutant ${names[$i]} : rouge ($(grep -c 'ÉCHEC' "$TMP/out.txt") ÉCHEC) : $(grep -m1 'ÉCHEC\|arrêté' "$TMP/out.txt" | sed 's/^ *//' | cut -c1-170)"
	fi
	rm -rf "$TMP"
done
echo "mutants oddsconform (chaque mutant doit rougir) : ${#names[@]} vérification(s), $bad échec(s)"
exit $((bad > 0))

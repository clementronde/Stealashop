#!/usr/bin/env bash
# Mutants du banc dixminutes : chacun casse un correctif sur une copie ; le banc doit devenir rouge.
#   bash mutants.sh <racine> [noms…]          tous, ou ceux nommés
#   bash mutants.sh poser <nom> <src>         (run.sh)
H="$(cd "$(dirname "$0")" && pwd)"
S=server/Services/TutorialService.luau
E=server/Services/TutorialTelemetry.luau
C=client/Controllers/TutorialV4Controller.luau
G=client/Controllers/TreadmillGoalController.luau
K=shared/Config/Tutorial.luau
M=server/Services/MonetizationService.luau
# nom|passe|fichier|perl
LISTE="
guide-jamais|on|$S|s/marks\.AfterGuide = true/marks.AfterGuide = nil/
hoverboard-oublie|on|$S|s/key, target = Late\.giftGuide\(player, data\)/key, target = nil, nil/
tapis-oublie|on|$S|s/\"NightTrain\" else \"Train\", treadmill/\"NightTrain\" else nil, nil/
arche-oubliee|on|$S|s/\"GoZoneJump\" else \"GoZone\"/\"GoZoneJump\" else nil/
sans-abandon|on|$K|s/GiveUp = 600/GiveUp = 6000/
messages-tout-de-suite|on|$S|s/if settled and guide\.tellAt == nil/if guide.tellAt == nil/
pris-pas-mesure|on|$S|s/tAction\(player, \"GiftTaken\"\)/local _ = 0/
expose-pas-mesure|on|$S|s/Late\.giftFunnel\(player, \"Displayed\"\)/local _ = 0/
mesure-perdue-au-retour|on|$S|s/Late\.watched\[player\] = if gifted\(data, \"GiftWatch\"\) then true else nil/Late.watched[player] = nil/
alerte-trop-tot|on|$K|s/NightSoon = 8/NightSoon = 30/
magasin-vide-vise|on|$S|s/function Late\.stocked\(([^\n]*)\n/function Late.stocked(\$1\n\tif true then return true end\n/
second-vol-sans-fin|on|$K|s/SecondSteal = 120/SecondSteal = 300/
antivol-pas-dit|on|$C|s/string\.gsub\(shownSub :: string, \"\\\\n\", \" · \"\)/string.match(shownSub :: string, \"^[^\\\\n]+\")/
hud-cache|on|$C|s/wanted \.\.= \"\+hud\"/wanted ..= \"\"/
deux-consignes|on|$G|s/guide == \"Shown\"/false/; s/busy = busy or \(guide ~= nil and opened == nil\)//
par-dessus-tout|on|$C|s/if V7S\.Blocked or covered\(\) then/if covered() then/
clignote|on|$K|s/Settle = 0\.5/Settle = 0/
message-interminable|on|$K|s/TellTime = 5/TellTime = 12/
second-vol-lache|on|$S|s/busyWithGift or street or/busyWithGift or/
starter-sans-attente|starter|$M|s/< at or waits then/< at then/
starter-pas-acquis|starter|$M|s/gifts\.EndGiftShown = true/local _ = 0/
starter-bloque|starter|$M|s/(\t\t\treturn true\r?\n\t\tend\r?\n\tend\r?\n\treturn )false(\r?\nend\r?\n\r?\nfunction MonetizationService\.StarterAuto\.tick)/\${1}true\$2/
starter-toujours|starteroff|$M|s/MonetizationService\.Audit\.on\(\"StarterPackAfterGift\"\) and //
toujours-allume|off|$C|s/TutorialV4\.On\(Features, isDev, \"TutoAfterGuide\"\)/true/
toujours-corrige|off|$C|s/TutorialV4\.On\(Features, isDev, \"TutoFixes2212\"\)/true/g
"
if [ "${1:-}" = poser ]; then
	ligne=$(printf '%s' "$LISTE" | grep "^$2|") || exit 1
	fichier=$(printf '%s' "$ligne" | cut -d'|' -f3); regle=$(printf '%s' "$ligne" | cut -d'|' -f4-)
	avant=$(md5sum < "$3/$fichier"); perl -0777 -pi -e "$regle" "$3/$fichier"
	[ "$avant" != "$(md5sum < "$3/$fichier")" ]; exit $?
fi
ROOT="${1:-/c/StealAShop}"; shift || true
NOMS="${*:-$(printf '%s' "$LISTE" | cut -d'|' -f1)}"
n=0; f=0
for nom in $NOMS; do
	passe=$(printf '%s' "$LISTE" | grep "^$nom|" | cut -d'|' -f2)
	out=$(MUTATION=$nom bash "$H/run.sh" "$ROOT" "$passe" 2>&1); n=$((n + 1))
	if printf '%s' "$out" | grep -q "non appliquée\|introuvable\|arrêté avant"; then echo "ÉCHEC mutant $nom : $(printf '%s' "$out" | tail -2 | cut -c1-200)"; f=$((f + 1))
	elif printf '%s' "$out" | grep -q "ÉCHEC"; then echo "rouge : $nom ($(printf '%s' "$out" | grep -c ÉCHEC)) $(printf '%s' "$out" | grep ÉCHEC | head -1 | cut -c1-150)"
	else echo "ÉCHEC mutant $nom : reste vert"; f=$((f + 1)); fi
done
echo "mutants dixminutes : $n vérification(s), $f échec(s)"
exit $((f > 0))

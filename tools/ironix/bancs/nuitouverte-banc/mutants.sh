#!/usr/bin/env bash
# Mutants du banc nuitouverte : chacun casse une règle sur une copie ; la passe nommée doit devenir rouge.
#   bash mutants.sh <racine> [noms…]          tous, ou ceux nommés
#   bash mutants.sh poser <nom> <src>         (run.sh)
H="$(cd "$(dirname "$0")" && pwd)"
D=server/Services
N=$D/NightCycleService.luau
S=$D/StoreHeistService.luau
R=$D/Heist/NightReset.luau
# nom|passe|fichier|perl
LISTE="
duree-de-nuit|on|$N|s/if streetOpen then Night\.OpenNightDuration else/if false then 0 else/
aube-sans-remise|on|$N|s/openPassage\(MESSAGES\.DawnOpen\)/local _ = 0/
nuit-sans-remise|on|$N|s/openPassage\(MESSAGES\.NightfallOpen\)/local _ = 0/
mur-et-renvoi|on|$N|s/(local function nightfall\(\)\r?\n\t)if streetOpen then/\${1}if false then/
renvoi-dans-la-rue|on|$N|s/if phase == \"Night\" and not streetOpen then(\r?\n\t\tguardCorridor)/if phase == \"Night\" then\$1/
alerte-au-tuto|on|$N|s/if not \(streetOpen and inTutorial\(player\)\) then/if true then/
sous-les-pieds|on|$S|s/(_ResetBusy = function\(store: Store\): boolean\r?\n)/\$1\tif true then return false end\n/
casse-oubliee|on|$S|s/ or WindowService\.IsUnderAttack\(store\.Model\)//
porteur-oublie|on|$S|s/if out ~= nil and out\.Slot\.Store == store then/if false then/
vitrine-oubliee|vitrine|$S|s/WindowService\.IsBroken\(windowId\) and WindowService\.Rebuild\(windowId\)\r?\n\tlog/false\n\tlog/
deux-fois|on|$R|s/if #list == 0 then/for _, s in stores do if busy(s) then s.ResetPending = 2 end end\n\tif #list == 0 then/; s/store\.ResetPending = nil(\r?\n\t\t\t\treset\(store, false\))/store.ResetPending = if store.ResetPending == 2 then true else nil\$1/
tous-d-un-coup|on|$R|s/(reset\(store, true\)\r?\n\t\t\t)break/\$1/
annonce-avant|on|$S|s/ and not \(StoreHeistService\.NightReset and StoreHeistService\.NightReset\.Active\(\)\) then/ then/
vedette-effacee|on|$D/FeaturedStoreService.luau|s/if reset and reset\.Active\(\) then/if false then/
camion-chasse|services|$D/TruckEventService.luau|s/if Workspace:GetAttribute\(\"NightStreetOpen\"\) == true then\r?\n\t\treturn/if false then\n\t\treturn/
fourgon-attend|services|$D/ArmoredVanService.luau|s/if streetOpen\(\) then\r?\n\t\treturn true/if false then\n\t\treturn true/
temoins-partis|services|$D/WitnessService.luau|s/ and Workspace:GetAttribute\(\"NightStreetOpen\"\) ~= true//
pluie-arretee|services|$D/ItemRainService.luau|s/ and Workspace:GetAttribute\(\"NightStreetOpen\"\) ~= true//
tuto-rentre|tuto-on|$D/TutorialService.luau|s/return if Workspace:GetAttribute\(\"NightStreetOpen\"\) == true then \"Day\" else NightCycleService/return NightCycleService/
coupe-mais-ouvert|off|$N|s/streetOpen = okLive and .*/streetOpen = true/
"
if [ "${1:-}" = poser ]; then
	ligne=$(printf '%s' "$LISTE" | grep "^$2|") || exit 1
	fichier=$(printf '%s' "$ligne" | cut -d'|' -f3); regle=$(printf '%s' "$ligne" | cut -d'|' -f4-)
	avant=$(md5sum < "$3/$fichier"); perl -0777 -pi -e "$regle" "$3/$fichier"
	[ "$avant" != "$(md5sum < "$3/$fichier")" ]; exit $?
fi
ROOT="${1:-$(cd "$H/../../../.." && pwd)}"; shift || true
NOMS="${*:-$(printf '%s' "$LISTE" | cut -d'|' -f1)}"
n=0; f=0
for nom in $NOMS; do
	passe=$(printf '%s' "$LISTE" | grep "^$nom|" | cut -d'|' -f2)
	out=$(MUTATION=$nom bash "$H/run.sh" "$ROOT" "$passe" 2>&1); n=$((n + 1))
	if printf '%s' "$out" | grep -q "non appliquée\|introuvable\|arrêté avant"; then echo "ÉCHEC mutant $nom : $(printf '%s' "$out" | tail -3 | cut -c1-300)"; f=$((f + 1))
	elif printf '%s' "$out" | grep -q "ÉCHEC"; then echo "rouge : $nom ($(printf '%s' "$out" | grep -c ÉCHEC)) $(printf '%s' "$out" | grep ÉCHEC | head -1 | cut -c1-150)"
	else echo "ÉCHEC mutant $nom : reste vert"; f=$((f + 1)); fi
done
echo "mutants nuitouverte : $n vérification(s), $f échec(s)"
exit $((f > 0))

#!/usr/bin/env bash
# Banc petitsmonde (Cantin 22/12, lot petits-monde) : vrais modules sur un faux Roblox (fake.luau, ext.luau).
#   pluie     L-186 ItemRainGround : la pluie d'objets tombe au sol des 6 zones, ou se refuse avec sa raison
#   contours  L-443 OutlineOwnShopOff : dans sa boutique, plus de contour sur les portes ni sur le hub
#   contrat   L-785, L-483, L-519, L-796, L-1017 : zones préparées comptées à part, Template imbriqué, nom répété sous
#             un enfant direct (UI_EventTop), animation Alert des vigiles, coffre qui casse
#   vent      L-322 WindSway : déco du hub, nombre de pièces relevé dans la place, plafonds, coupures, coût
# Passes : on ; off (interrupteurs à false dans une copie : comme avant) ; vent en « prod » (coupé) ; un mutant par
# correctif (sur une copie), qui doit rougir.
#   bash run.sh [racine du dépôt]   PASSES="on off prod mutants" ; VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc petitsmonde"
TMP="$(mktemp -d)"; trap 'rm -rf "${TMP:?}"' EXIT
total=0; failed=0; LAST=0
copy() { rm -rf "${TMP:?}/src"; cp -r "$ROOT/src" "$TMP/src"; }
run() { # run <test> <ON> <MODE> <silencieux>
	local out line c f
	{
		printf -- '--!nocheck\nVERBOSE = %s\nON = %s\nMODE = "%s"\nSOURCES = {}\n' "$([ "${VERBOSE:-}" = 1 ] && echo true || echo false)" "$2" "$3"
		(cd "$TMP/src" && { find shared -name '*.luau'; for f in server/Services/{ItemRainService,EventService,ContractChecker}.luau client/Controllers/{OutlineController,WindSwayController}.luau; do [ -f "$f" ] && echo "$f"; done; } | sort) |
			awk -v root="$TMP/src" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		tr -d '\r' < "$H/fake.luau"; tr -d '\r' < "$H/ext.luau"; tr -d '\r' < "$H/decor.luau"; tr -d '\r' < "$H/tests.$1.luau"
	} > "$TMP/$1.luau"
	out=$("$LUAU" "$(cygpath -w "$TMP/$1.luau")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		LAST=-1; printf '%s\n' "$out" | tail -8 | sed "s/^/    /"; echo "  $1 $3 : arrêté avant la fin"
		return
	fi
	c=${line%% *}; f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/'); LAST=$f
	if [ -n "${4:-}" ]; then printf '%s\n' "$out" | grep "ÉCHEC" | head -2 | sed "s/ÉCHEC/règle vue :/"; return; fi
	if [ "${VERBOSE:-}" = 1 ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|mesure" | head -40; fi
	echo "  $1 $3 : $c vérification(s), $f échec(s)"
	total=$((total + c)); failed=$((failed + f))
}
pass() { run "$@"; [ "$LAST" = -1 ] && failed=$((failed + 1)); }
mutant() { # mutant <nom> <test> <fichier> <avant> <après>
	copy; total=$((total + 1))
	A="$4" R="$5" perl -0pi -e 's/\r//g; my $n = () = /\Q$ENV{A}\E/g; die "motif trouvé $n fois\n" unless $n == 1; s/\Q$ENV{A}\E/$ENV{R}/' "$TMP/src/$3" ||
		{ echo "  ÉCHEC mutant $1 non appliqué"; failed=$((failed + 1)); return; }
	run "$2" true mutant silencieux
	if [ "$LAST" -gt 0 ]; then echo "  mutant $1 : attrapé ($LAST échec(s))"; else echo "  ÉCHEC mutant $1 : pas attrapé ($LAST)"; failed=$((failed + 1)); fi
}
for P in ${PASSES:-on off prod mutants}; do
	copy
	case "$P" in
		on) for t in pluie contours contrat vent; do pass "$t" true on; done ;;
		off)
			sed -E -i 's/^(\s*(ItemRainGround|OutlineOwnShopOff|WindSway)(Dev)? = )true,/\1false,/' "$TMP/src/shared/Config/Features.luau"
			for t in pluie contours vent; do pass "$t" false off; done ;;
		prod) pass vent false prod ;;
		mutants)
			RAIN=server/Services/ItemRainService.luau; CC=server/Services/ContractChecker.luau; OUT=client/Controllers/OutlineController.luau; WIND=client/Controllers/WindSwayController.luau
			mutant zones pluie $RAIN 'local area = if hasStreet[zone] then nil else streetBetweenStores(zone)' 'local area: Area? = nil'
			mutant portee pluie $RAIN 'EventReach.Keep(ItemRain.Zones)' 'ItemRain.Zones'
			mutant toit pluie $RAIN ' or (highest :: number) - y > ItemRain.DecorHeight' ''
			mutant mur pluie $RAIN 'clear = noWallAround(ground, offsets, bodies)' 'clear = true'
			mutant refus pluie $RAIN 'if not ok then
					return false, why' 'if false then
					return false, why'
			mutant chezsoi contours $OUT 'and not (atHome and HIDDEN_IN_OWN_SHOP[candidate.Kind])' ''
			mutant porte contours $OUT '{ PlotDoor = true, Stall' '{ Stall'
			mutant zoneprete contrat $CC 'if zone == nil or zone <= ZONE_COUNT or' 'if true or zone == nil or zone <= ZONE_COUNT or'
			mutant faute contrat $CC 'return nil -- la liste de cette zone' 'return zone -- la liste de cette zone'
			mutant template contrat $CC 'if segment ~= TEMPLATE_NAME or #matches < 2 then' 'if true then'
			mutant jumeaux contrat $CC 'if parent == nil or parent == root then
			table.insert(kept, match)' 'if #kept == 0 then
			table.insert(kept, match)'
			mutant enfantdirect contrat $CC 'if #matches > 1 and direct == nil and' 'if #matches > 1 and'
			mutant suitdirect contrat $CC 'current = direct or matches[1]' 'current = matches[1]'
			mutant deuxdirects contrat $CC 'if direct ~= nil then
				return nil
			end' ''
			mutant profond contrat $CC 'if match.Parent == root then
			if direct' 'if true then
			if direct'
			mutant alert contrat shared/Contract/Animations.luau 'table.insert(Animations.Guard, { Name = "Alert"' 'table.insert({} :: { Anim }, { Name = "Alert"'
			mutant coffre contrat shared/Contract/Models.luau 'Name = "BreaksAway",' 'Name = "BreaksAwayX",'
			mutant plafond vent $WIND 'if total + record.PartCount > MAX_PARTS then' 'if false then'
			mutant repos vent $WIND 'if #leaving > 0 then' 'if false then'
			mutant tactile vent $WIND 'now < lowUntil or smallDevice()' 'now < lowUntil' ;;
	esac
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

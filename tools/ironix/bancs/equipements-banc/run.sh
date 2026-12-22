#!/usr/bin/env bash
# Banc equipements (Cantin 21/12, Features.Gear / GearDev, Config/Gear) : vrais GearService, BatService, InvisibleService,
# Guard/ChaseLaw et shared/ ; faux Roblox et faux services voisins du banc tutodefend (stubs.luau, début de ses tests).
#   off      les interrupteurs du fichier (coupés, jeu DEV) : aucun écouteur, aucun outil, aucun attribut, invisibilité refusée
#   repos    idem : un joueur retenu ou au sol frappe et ramasse comme avant (BatService)
#   on       GearDev allumé : achats, refus communs, les huit équipements, écart au vigile de jour avec la vitesse × 1,5
#   defauts  GearDev allumé (22/12) : les 25 paires d'immobilisations, joueur retenu, Id inconnus, télémétrie, mort, départ, recharges
#   achat    GearDev allumé, vrai DataService : la cape à 50 Qa, profil avec des Id inconnus, session fermée puis rouverte
#   soda     mesure : fuite entière jusqu'à la zone safe, zones 3 à 6, avec et sans soda (décision de Cantin)
#   mutants  une règle cassée à la fois dans une copie du code : la passe nommée (« on » par défaut) doit rougir
#   bash run.sh [racine du dépôt] [passes…]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
B="$H/../tutodefend-banc"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; shift || true
SRC="$ROOT/src"
PASSES="${*:-off repos on defauts achat soda mutants}"
if [ ! -f "$SRC/server/Services/GearService.luau" ]; then echo "banc equipements SAUTÉ : pas de GearService"; echo "0 vérification(s), 0 échec(s)"; exit 0; fi
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
checks=0; fails=0
joue() { # joue <passe> <src> : sortie de luau
	local tests="tests.luau" data=""
	case "$1" in
		repos) tests="tests.defauts.luau" ;;
		defauts|soda) tests="tests.$1.luau" ;;
		achat) tests="tests.achat.luau"; data="server/Services/DataService.luau" ;;
	esac
	{
		sed -E 's/PlatformStand = false \}/PlatformStand = false, JumpHeight = 7.2, JumpPower = 50 }/; s/^(\tTool = \{ "BackpackItem" \},)/\1\n\tBackpack = {},/' "$B/stubs.luau" | tr -d '\r'
		echo "SCENARIO = \"on\"; GEAR_PASS = \"$1\""
		(cd "$2" && { find shared -name '*.luau'; printf '%s\n' server/Services/{Bat,Gear,Invisible}Service.luau server/Services/Guard/Chase{Law,Ramp}.luau $data; } | sort) | awk -v root="$2" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		tr -d '\r' < "$H/pre.luau"
		# Faux StatsService du banc tutodefend, avec la vraie SetJumpFactor (ressorts, Cantin 22/12) ; GrabDropped piloté (GRAB).
		tr -d '\r' < "$2/server/Services/StatsService.luau" | sed -n '/^function StatsService.SetJumpFactor/,/^end/p' > "$TMP/saut.luau"
		tr -d '\r' < "$B/tests.tutodefend.luau" | awk -v saut="$TMP/saut.luau" '/^local ON = SCENARIO/ { exit }
			/^return \{ SetSpeedModifier = / { sub(/^return /, "local StatsService: any = "); print
				print "local jumpStates: any, tracked: any = {}, setmetatable({}, { __index = function() return true end })"
				while ((getline ligne < saut) > 0) print ligne
				print "return StatsService"; next }
			/^function CarryService.OnDropExpired/ { print; print "function CarryService.OnCarryStarted(fn) table.insert(CARRY_STARTED, fn); return function() end end"; next }
			/^\tSwingBat = / { print "\tGrabDropped = { Connect = function(_, fn) GRAB = fn end }," }
			{ print }'
		tr -d '\r' < "$H/$tests"
	} > "$TMP/run.luau"
	timeout 300 "$HOME/.rokit/bin/luau.exe" "$(cygpath -w "$TMP/run.luau")" 2>&1
}
bilan() { printf '%s\n' "$1" | grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1; }
mutant() { # mutant <nom> <fichier sous src> <expression perl> [passe]
	rm -rf "$TMP/mut"; cp -r "$SRC" "$TMP/mut"
	perl -0pi -e "$3" "$TMP/mut/$2"
	checks=$((checks + 1))
	if cmp -s "$SRC/$2" "$TMP/mut/$2"; then echo "  ÉCHEC mutant $1 : rien n'a changé dans $2"; fails=$((fails + 1)); return; fi
	local out line
	out="$(joue "${4:-on}" "$TMP/mut")"; line="$(bilan "$out")"
	if [ -n "$line" ] && ! printf '%s' "$line" | grep -q ", 0 échec"; then
		echo "  mutant $1 : rouge, règle vue par $(printf '%s\n' "$out" | grep -m1 'ÉCHEC' | sed 's/^ *ÉCHEC //')"
	else
		echo "  ÉCHEC mutant $1 : pas vu (${line:-arrêté avant la fin})"; fails=$((fails + 1))
	fi
}
for pass in $PASSES; do
	if [ "$pass" = mutants ]; then
		G=server/Services/GearService.luau
		mutant "débutant protégé oublié" $G 's/ or shielded\(other\)//'
		mutant "tuto de la cible oublié" $G 's/ or TutorialService\.IsActive\(other\)//'
		mutant "recharge oubliée" $G 's/if now < \(ready\[id\] or -math\.huge\) then/if false then/'
		mutant "possession oubliée" $G 's/ or not GearService\.Owns\(player, id\)//'
		mutant "outil pas en main accepté" $G 's/not holds\(player\.Character, id\) then/false then/'
		mutant "achat gratuit" $G 's/if not DataService\.SpendCash\(player, gear\.Price\) then/if false then/'
		mutant "mur traversé" $G 's/distance > 1e-3 and not CatchReach\.CanTouch/false and not CatchReach.CanTouch/'
		mutant "prises en chaîne" $G 's/\t\tand notImmune\(target\)\r?\n//'
		mutant "zone safe : cible oubliée" $G 's/if userSafe or BatService\._Gear\.InSafeZone\(root\.Position\) then/if userSafe then/'
		mutant "zone safe : frappeur oublié" $G 's/if userSafe or BatService\._Gear/if BatService._Gear/'
		mutant "soda avec un objet de magasin" $G 's/if payload ~= nil then -- Cantin/if payload ~= nil and payload.Kind == "PlayerItem" then -- Cantin/'
		mutant "soda bu juste avant de prendre" $G 's/(function\(player: Player\)\r?\n\t\tif speedTokens\[player\]) ~= nil then/$1 == false then/'
		mutant "vitesse jamais rendue" $G 's/if speedTokens\[player\] == token then/if false then/'
		mutant "saut jamais rendu" $G 's/if jumps\[player\] == jump then/if false then/'
		mutant "immunité à 0" shared/Config/Gear.luau 's/HoldImmunity = 8/HoldImmunity = 0/'
		# 22/12 : un mutant par défaut corrigé.
		BATTE=server/Services/BatService.luau
		mutant "gifle : immunité pas lue" $G 's/(function HANDLERS\.Slap.*?pickTarget\(player, root, gear), notImmune/$1/s' defauts
		mutant "taser : immunité pas lue" $G 's/(function HANDLERS\.Taser.*?pickTarget\(player, root, gear), notImmune/$1/s' defauts
		mutant "gifle et taser : immunité pas posée" $G 's/(local function batHit[^\n]*\n)\tholdImmuneUntil[^\n]*\n/$1/' defauts
		mutant "retenu, il frappe" $BATTE 's/if BatService\.IsHeld\(player\) then(\r?\n\t\trefuse)/if false then$1/' defauts
		mutant "retenu, il ramasse" $BATTE 's/if BatService\.IsHeld\(player\) then(\r?\n\t\treturn "retenu)/if false then$1/' defauts
		mutant "lasso oublié (retenu)" $G 's/(GetAttribute\(Gear\.EffectAttribute\) ~= nil) or BatService\.IsRagdolled\(player\)/$1/' defauts
		mutant "coupé : retenu quand même" $BATTE 's/(function BatService\.IsHeld\()_player(: Player\): boolean\r?\n\treturn )false/$1player$2player:GetAttribute("GearEffect") ~= nil or fallen[player] ~= nil/' repos
		mutant "Id inconnus effacés à l'achat" $G 's/table\.insert\(data\.Gear, id\)/table.insert(owned, id); data.Gear = owned/' achat
		mutant "invisible après la mort" $G 's/\tclearInvisible\(player\)\r?\n//' defauts
		mutant "boost Robux pas rendu" $G 's/if before ~= nil and before > Workspace:GetServerTimeNow\(\) then before else nil/nil/' defauts
		mutant "boost Robux effacé à la mort" $G 's/ and endsAt == cloak\.EndsAt then/ then/' defauts
		mutant "invisible, objet en main" $G 's/ or player:GetAttribute\(HeldItem\.PlayerAttribute\) ~= nil then/ then/' defauts
		mutant "recharges effacées au départ" $G 's/forgetReady\(player\.UserId\)/readyAt[player.UserId] = nil/' defauts
		mutant "recharges plus affichées au retour" $G 's/if ready ~= nil then -- revenu/if false then -- revenu/' defauts
		mutant "achat hors télémétrie" $G 's/\tpcall\(TelemetryService\.LogEconomy[^\n]*\n//' defauts
		mutant "télémétrie en panne bloque l'achat" $G 's/pcall\(TelemetryService\.LogEconomy, /TelemetryService.LogEconomy(/' defauts
		continue
	fi
	out="$(joue "$pass" "$SRC")"
	[ -n "${VERBOSE:-}" ] && printf '%s\n' "$out"
	printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to|^  mesure" | head -80
	line="$(bilan "$out")"
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -20; echo "passe $pass : arrêtée avant la fin"; fails=$((fails + 1)); continue; fi
	echo "passe $pass : $line"
	checks=$((checks + $(echo "$line" | sed -E 's/^([0-9]+) .*/\1/')))
	fails=$((fails + $(echo "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')))
done
echo "$checks vérification(s), $fails échec(s)"
[ "$fails" -eq 0 ]

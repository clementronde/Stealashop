#!/usr/bin/env bash
# Banc ailesnuit (L-1043, palier 2 des quêtes de nuit, 26/12 ; Features.NightWings, avec NightQuests) : VRAIS NightWingsController, Config/NightQuests,
# Features, Settings et Disguise sur le monde à CFrame complètes de ../convoite-banc/feu.luau (pris jusqu'à ses scénarios).
#   pose    modèle dans la place : qui les porte, place, taille, mouvement, loin et hors de l'écran, réglages, accessoires de dos,
#           réapparition, buste changé, déguisement, départ ;      absent  modèle pas dans la place ;
#   coupe   NightWingsDev = false ;      prod  valeurs du dépôt en PROD.      Puis un mutant par règle, chacun doit rougir.
# Ne démontre pas : le rendu, l'ordre animations puis PreSimulation, le comportement réel d'Archivable et de la soudure (Roblox).
#   bash run.sh [racine du dépôt]   VERBOSE=1 : lignes ok   MUTANTS=0 : sans les mutants
set -u
H="$(cd "$(dirname "$0")" && pwd)"; ROOT="${1:-$(git -C "$H" rev-parse --show-toplevel)}"; ROOT="${ROOT%/src}"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"; T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
C=client/Controllers/NightWingsController.luau; K=shared/Config/NightQuests.luau
if [ ! -f "$ROOT/src/$C" ]; then echo "banc ailesnuit : SAUTÉ (arbre d'avant les ailes), 0 vérification(s), 0 échec(s)"; exit 0; fi
tr -d '\r' < "$H/../convoite-banc/feu.luau" | sed '/^-- Scénarios/,$d' | sed 's/Enum = setmetatable({}, { __index = function() return {} end })/Enum = ENUM, Instance = { new = function(c) return cree(c, c) end }, os = { clock = function() return horloge end }/; s/^local V, C = {}, {}/ENUM = setmetatable({ AccessoryType = { Back = "Back", Hat = "Hat" } }, { __index = function() return {} end })\n&/' > "$T/monde.luau"
mkdir "$T/src"; for f in $C $K shared/Config/{Features,Settings,Music,Disguise,DeepFreeze}.luau; do
	g="$T/src/${f##*/}"; { printf 'SOURCES.actuel["%s"] = [==========[\n' "$f"; tr -d '\r' < "$ROOT/src/$f"; printf '\n]==========]\n'; } > "$g"
done
tr -d '\r' < "$H/tests.luau" > "$T/tests.luau"
jouer() { # <nom> <scénario> [source remplacée, après les autres]
	{
		echo "VERBOSE = $([ "${VERBOSE:-}" = 1 ] && echo true || echo false); SCENARIO = \"$2\"; SOURCES = { actuel = {} }"
		cat "$T"/src/*.luau; if [ "$2" = coupe ]; then sed 's/^\tNightWingsDev = true,/\tNightWingsDev = false,/' "$T/src/Features.luau"; fi
		cat ${3:+"$3"} "$T/monde.luau" "$T/tests.luau"
	} > "$T/$1.luau"
	timeout 60 "$LUAU" "$(cygpath -w "$T/$1.luau")" > "$T/$1.out" 2>&1
}
n=0; e=0
for s in pose absent coupe prod; do
	jouer "$s" "$s"; if [ "${VERBOSE:-}" = 1 ]; then cat "$T/$s.out"; else grep ÉCHEC "$T/$s.out"; fi
	ligne=$(grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" "$T/$s.out" | tail -1)
	if [ -z "$ligne" ]; then tail -8 "$T/$s.out"; echo "  $s : arrêté avant la fin"; e=$((e + 1)); continue; fi
	echo "  $s : $ligne"; n=$((n + ${ligne%% *})); e=$((e + $(echo "$ligne" | sed -E 's/.*, ([0-9]+) .*/\1/')))
done
mutant() { # <nom> <scénario> <fichier> <perl> <vérification qui doit rougir>
	(
		perl -0pe "$4" "$T/src/${3##*/}" > "$T/$1.src"
		if cmp -s "$T/src/${3##*/}" "$T/$1.src"; then echo "  ÉCHEC mutant $1 : pas posé"; exit; fi
		jouer "$1" "$2" "$T/$1.src"
		if grep "^ÉCHEC" "$T/$1.out" | grep -qF -- "$5"; then echo "  mutant $1 : rouge ($5)"; else echo "  ÉCHEC mutant $1 : pas vu ($(grep -m1 ÉCHEC "$T/$1.out" || tail -1 "$T/$1.out"))"; fi
	) > "$T/$1.verdict" &
	while [ "$(jobs -rp | wc -l)" -ge 4 ]; do wait -n; done
}
if [ "${MUTANTS:-1}" != 0 ]; then
	mutant unenuit pose $K 's/NightQuests\.Count\(value\) >= index/NightQuests.Count(value) >= index - 1/' "1 nuit : pas d'ailes"
	mutant promis absent $K 's/Live = wingsPlaced/Live = true/' "modèle absent : 2e nuit pas promise"
	mutant clientseul pose $K 's/if isServer then nil else script:GetAttribute\(WINGS_ATTRIBUTE\)/nil/' "le client suit le serveur"
	mutant interrupteur coupe $K 's/if not \(on\("NightWings"\) and on\("NightQuests"\)\) then/if false then/' "2e nuit pas promise"
	mutant enprod prod $K 's/\(dev and features/(features/' "2e nuit pas promise"
	mutant taille pose $C 's/copy:ScaleTo\([^\n]*\n/\n/' "petit buste : ailes à 0,75"
	mutant place pose $C 's/torso\.Size\.Z \/ 2 \+ WINGS\.Gap/torso.Size.Z \/ 2/' "derrière le dos"
	mutant collision pose $C 's/inst\.CanQuery = false/inst.CanQuery = true/' "ni collision, ni masse"
	mutant copiable pose $C 's/copy\.Archivable = false/copy.Archivable = true/' "une copie du personnage"
	mutant dos pose $C 's/ and child\.AccessoryType == Enum\.AccessoryType\.Back//' "le chapeau reste"
	mutant rendu pose $C 's/if \(inst :: any\)\.Transparency == 1 then/if false then/' "accessoires rendus"
	mutant tardif pose $C 's/if wings then\n\t\t\thideBack/if wings and next(wings.hidden) == nil then\n\t\t\thideBack/' "arrivé après les ailes"
	mutant reapparition pose $C 's/wings\.character ~= character or wings\.torso ~= torso or/false or/; s/ or wings\.copy\.Parent ~= character\)/)/; s/if wings\.torso\.Parent ~= wings\.character then/if false then/' "réapparu : des ailes"
	mutant buste pose $C 's/wings\.size ~= wings\.torso\.Size or //' "buste agrandi"
	mutant chute pose $C 's/if wings\.torso\.Parent ~= wings\.character then/if false then/' "buste remplacé : retirées à l'image même"
	mutant loin pose $C 's/if \(position - camera\.CFrame\.Position\)\.Magnitude > WINGS\.Far then/if false then/' "loin : figées"
	mutant ecran pose $C 's/return at\.X > -margin[^\n]*/return true/' "hors de l'écran : figées"
	mutant glisse pose $C 's/dt \/ WINGS\.GlideTime/1/' "jamais d'un coup"
	mutant tapis pose $C 's/if player:GetAttribute\(TRAINING_ATTRIBUTE\) ~= nil then/if false then/' "tapis : elles battent"
	mutant reglage pose $C 's/elseif reduced then/elseif false then/' "VISUAL EFFECTS sur OFF : immobiles"
	mutant deguise pose $C 's/\t\tor player:GetAttribute\(Disguise\.Attributes\.Zone\) ~= nil\n//' "déguisé : pas d'ailes"
	mutant depart pose $C 's/if player\.Parent ~= Players then/if false then/' "parti : oublié"
	wait; cat "$T"/*.verdict; n=$((n + $(ls "$T"/*.verdict | wc -l))); e=$((e + $(cat "$T"/*.verdict | grep -c "^  ÉCHEC")))
fi
echo "banc ailesnuit (ailes de la 2e nuit) : $n vérification(s), $e échec(s)"; exit $((e > 0))

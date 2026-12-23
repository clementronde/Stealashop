#!/usr/bin/env bash
# Banc vigilesmagasin (23/12, L-1017) : chaque magasin PNJ peut avoir son vigile (attribut GuardModel).
#   propre     vrai GuardService, deux magasins d'une même zone, deux modèles : ronde, vol, capture, retour, remplaçant, nuit ;
#              puis sans ronde de jour (vol, intrus) ; choix du modèle cas par cas
#   sans       aucun attribut : même empreinte (modèles, places, vitesses, cibles à chaque image) que le code d'avant
#              (les appels remis à findTemplate(zone)), avec et sans ronde
#   faux       nom inconnu, modèle sans Humanoid : même empreinte que le code d'avant
#   contrat    vrai ContractChecker : une seule ligne orange pour les noms faux
#   mutants    5 copies cassées, chacune doit rougir
#   bash run.sh [racine du dépôt] [passes…]      VERBOSE=1 : sortie complète
# Faux Roblox : le rendu (tenue, animations, échelle réelle) n'est pas prouvé ici.
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
shift || true
NAME="banc vigilesmagasin (un vigile par magasin, L-1017)"
SRC="$ROOT/src"
if ! grep -q "_StoreTemplate = " "$SRC/server/Services/GuardService.luau" 2>/dev/null; then
	echo "$NAME : SAUTÉ, pas de GuardService._StoreTemplate : 0 vérification(s), 0 échec(s)"
	exit 0
fi
N="${NOTES_BANCS:-}"
if [ -z "$N" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && N="$d"; done
fi
LUAU="$HOME/.rokit/bin/luau.exe"
A22="$N/a169-banc/autres-bancs/a22-core"
PASSES="${*:-propre sans faux contrat mutants}"
TMP="$(mktemp -d)"
trap 'rm -rf "${TMP:?}"' EXIT
checks=0
fails=0
LAST=""
garde() { # garde <src> <cas> <ronde true|false> : interrupteurs d'avant la sortie (comme vigiles2212), ronde et vigile unique
	local copy="$TMP/src-garde"
	rm -rf "$copy" "$TMP/avant"
	mkdir -p "$TMP/avant/tools/ironix"
	cp -r "$1" "$TMP/avant/src"
	cp "$ROOT"/tools/ironix/sortie-v1-candidate.changements.tsv "$TMP/avant/tools/ironix/" 2>/dev/null
	echo 'cp -r "$1/src" "$2"' > "$TMP/copie.sh"
	bash "$N/sortie-lot1-banc/coupe.sh" "$TMP/copie.sh" "$TMP/avant" "$copy"
	perl -pi -e "s/^(\\t(?:GuardDayPatrol|SingleChaser)) = \\w+,/\$1 = $3,/" "$copy/shared/Config/Features.luau"
	{ echo "CAS, RONDE = \"$2\", $3"; tr -d '\r' < "$H/avant.garde.luau"; } > "$TMP/pre.luau"
	VIE=on bash "$H/../vigiles2212-banc/assemble.sh" "$N" "$copy" "$H/tests.garde.luau" garderonde |
		awk -v pre="$TMP/pre.luau" '/^-- Banc vigiles2212 : Guard\/Life au même endroit/ { while ((getline l < pre) > 0) print l } { print }' > "$TMP/g.luau"
}
contrat() { # contrat <src> : arbre d'a436
	local files="shared server/Services/DataService.luau server/Services/ContractChecker.luau client/Controllers/ItemIdleController.luau"
	{
		cat "$A22/stubs.luau" "$A22/ext.luau" "$A22/json.luau"
		printf 'JSON_TEXT = [==========[\n'
		tr -d '\r' < "$ROOT/docs/claude/notes/objets-catalogue-v2.json"
		printf '\n]==========]\n'
		(cd "$1" && find $files -name '*.luau' | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		tr -d '\r' < "$A22/tests.luau" | awk '/^-+ A\. catalogue/ { exit } { print }' | sed 's/"ShelfBoxes", "Tools",/"ShelfBoxes", "SkillTree", "Tools",/; s/^local TypesF = folder(Shared, "Types")/moduleScript(Shared, "BoxModel", "shared\/BoxModel.luau")\nlocal TypesF = folder(Shared, "Types")/'
		tr -d '\r' < "$H/tests.contrat.luau"
	} > "$TMP/c.luau"
}
lire() { # lire <étiquette> <fichier> [muet] : 0 vert, 1 rouge, 2 arrêté ; LAST = sortie
	local line c f
	case "$2" in
	*/g.luau) LAST=$(timeout 400 bash "$N/a172-banc/corrige.sh" a168 bash -c '"$HOME/.rokit/bin/luau.exe" "$1"' _ "$(cygpath -w "$2")" 2>&1) ;;
	*) LAST=$(timeout 400 "$LUAU" "$(cygpath -w "$2")" 2>&1) ;;
	esac
	line=$(printf '%s\n' "$LAST" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		[ "${3:-}" = "muet" ] && return 2
		printf '%s\n' "$LAST" | tail -20
		echo "  $1 : arrêté avant la fin (erreur ci-dessus)"
		fails=$((fails + 1))
		return 2
	fi
	c=${line%% *}
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	if [ "${3:-}" = "muet" ]; then [ "$f" -eq 0 ]; return; fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$LAST"; else printf '%s\n' "$LAST" | grep -E "ÉCHEC|ERREUR|^  mesure" | head -30; fi
	echo "  $1 : $c contrôles, $f raté(s)"
	checks=$((checks + c))
	fails=$((fails + f))
	[ "$f" -eq 0 ]
}
dit() { # dit <0|1> <texte>
	checks=$((checks + 1))
	if [ "$1" -eq 0 ]; then [ "${VERBOSE:-}" = "1" ] && echo "  ok   $2"; else echo "ÉCHEC $2"; fails=$((fails + 1)); fi
}
empreinte() { printf '%s\n' "$LAST" | grep EMPREINTE; }
# Le code d'avant : les trois appels remis à findTemplate(zone).
ANCIEN="$TMP/ancien"
cp -r "$SRC" "$ANCIEN"
perl -pi -e 's/GuardService\._StoreTemplate\(store, zone\)/findTemplate(zone)/' "$ANCIEN/server/Services/GuardService.luau"
pareil() { # pareil <cas> <ronde>
	local avant
	garde "$ANCIEN" "$1" "$2"
	lire "$1 ronde=$2 (code d'avant)" "$TMP/g.luau"
	avant=$(empreinte)
	garde "$SRC" "$1" "$2"
	lire "$1 ronde=$2" "$TMP/g.luau"
	[ -n "$avant" ] && [ "$(empreinte)" = "$avant" ]
	dit $? "$1 ronde=$2 : même déroulé que le code d'avant ($avant)"
}
mutant() { # mutant <nom> <fichier sous src> <perl> <true|false|contrat>
	local dir="$TMP/mutant" code
	rm -rf "$dir"
	cp -r "$SRC" "$dir"
	perl -0pi -e "$3" "$dir/$2"
	if cmp -s "$SRC/$2" "$dir/$2"; then dit 1 "mutant $1 : pas posé"; return; fi
	if [ "$4" = "contrat" ]; then
		contrat "$dir"
		lire m "$TMP/c.luau" muet
	else
		garde "$dir" propre "$4"
		lire m "$TMP/g.luau" muet
	fi
	code=$?
	[ $code -eq 1 ]
	dit $? "mutant $1 : rouge (code $code)"
	echo "  mutant $1 : $([ $code -eq 1 ] && echo rouge || echo "PAS rouge ($code)") $(printf '%s\n' "$LAST" | grep -m1 ÉCHEC)"
}
G=server/Services/GuardService.luau
for pass in $PASSES; do
	case "$pass" in
	propre)
		for ronde in true false; do
			garde "$SRC" propre $ronde
			lire "propre ronde=$ronde" "$TMP/g.luau"
		done
		;;
	sans)
		pareil sans true
		pareil sans false
		;;
	faux) pareil faux true ;;
	contrat)
		contrat "$SRC"
		lire contrat "$TMP/c.luau"
		;;
	mutants)
		mutant "ronde au modèle de la zone" $G 's/(\t{4}local template = )GuardService\._StoreTemplate\(store, zone\)/$1findTemplate(zone)/' true
		mutant "vol au modèle de la zone" $G 's/\n\tlocal template = GuardService\._StoreTemplate\(store, zone\)/\n\tlocal template = findTemplate(zone)/' false
		mutant "intrus au modèle de la zone" $G 's/(function GuardService\.ChaseIntruder.*?\n\tlocal template = )GuardService\._StoreTemplate\(store, zone\)/$1findTemplate(zone)/s' false
		mutant "modèle sans HumanoidRootPart accepté" $G 's/if own and isUsable\(own\) then own/if own then own/' true
		mutant "une ligne orange par magasin" server/Services/ContractChecker.luau 's/table\.insert\(wrong, (`[^`]*`)\)/warning("Magasins PNJ", "GuardModel " .. $1)/' contrat
		;;
	*)
		echo "passe inconnue : $pass"
		fails=$((fails + 1))
		;;
	esac
done
# L-1019 (23/12) : zone neuve sans vigile livré : celui de la zone d'avant, jamais le personnage nu.
{
	echo 'local LIVRES = {}; local GUARD_ZONE_NAME, GUARD_COMMON_NAME = "Guard_Z%d", "Guard"'
	echo 'local function findGuardModel(name: string): any return LIVRES[name] end; type Model = any'
	tr -d '\r' < "$SRC/$G" | sed -n '/^local function findTemplate(/,/^end/p'
	cat "$H/tests.repli.luau"
} > "$TMP/repli.luau"
repli="$("${LUAU:-luau}" "$TMP/repli.luau" 2>&1)"
printf '%s\n' "$repli" | grep ÉCHEC
if [[ "$repli" =~ ([0-9]+)\ vérification\(s\),\ ([0-9]+)\ échec ]]; then
	checks=$((checks + BASH_REMATCH[1])); fails=$((fails + BASH_REMATCH[2]))
else
	echo "ÉCHEC repli : arrêté avant la fin : $repli"; fails=$((fails + 1))
fi
echo "$NAME : $checks vérification(s), $fails échec(s)"
exit $((fails > 0))

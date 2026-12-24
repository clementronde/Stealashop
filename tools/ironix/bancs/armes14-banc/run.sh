#!/usr/bin/env bash
# Banc armes14 (L-1034, dernier message de Clément du 24/12) : les 14 armes des zones 7 à 12 sous ses noms.
#   noms       vrais Config, contrat, sons, ProfileStore, DataService, ToolService et ShopService (faux Roblox d'ancienprofil), comparés à la
#              note de Clément lue telle quelle et à la révision d'avant (9d712363) : modèles, coups, attentes, vente selon ce qui est posé,
#              arme achetée sous l'ancien Id, armes d'avant ; et le code publié en PROD (47120c77)
#   main       vrais AnimationController, HitController… et le VRAI script Animate de Roblox (lu dans l'installation de Studio) : image par
#              image, une animation de l'arme tient ses pièces, en courant, au coup, en portant, d'une arme à l'autre, à la réapparition ;
#              coups des baguettes dans l'ordre
#   sanssocle  la même chose sans l'attente tenue : le défaut, montré
#   duree      coups de 0,8 s au lieu de 0,6 : même cadence, coup et son à l'Impact, coup suivant ; Impact trop tardif mesuré
#   coupes     WeaponOwnAnims et ToolIdleOwnPoses coupés : les quatre armes gardent leur attente
#   vieilles   le même joueur avec les 25 armes d'avant, code d'avant puis d'aujourd'hui : journaux comparés ligne à ligne
#   <scénario>:<mutant>   une règle du vrai code cassée : au moins un écart attendu
#   bash run.sh [racine du dépôt] [scénarios…]   VERBOSE=1 : sortie complète      GARDE_T=<dossier> : garde les sorties
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$H/../../../..}"; ROOT="${ROOT%/src}"; shift || true
if command -v cygpath >/dev/null 2>&1; then ROOT="$(cygpath -u "$ROOT")"; fi
ROOT="$(cd "$ROOT" && pwd)" || exit 1
LUAU="$HOME/.rokit/bin/luau.exe"; LABEL="banc armes14"; BASE=9d712363; PROD=47120c77
SCENARIOS="${*:-noms noms:modele noms:coup noms:repli noms:avant noms:contrat noms:son noms:arret noms:copie noms:id noms:prix noms:vente main sanssocle coupes duree main:fondu main:alademande main:reprise main:priorite main:partie main:ordre coupes:sienne vieilles vieilles:toutes}"
T="${GARDE_T:-$(mktemp -d)}"; mkdir -p "$T"; [ -n "${GARDE_T:-}" ] || trap 'rm -rf "${T:?}"' EXIT
total=0; fails=0
rate() { echo "  ÉCHEC $1"; total=$((total + 1)); fails=$((fails + 1)); }
fin() { echo "$LABEL : $total vérification(s), $fails échec(s)"; [ "$fails" -eq 0 ]; exit $?; }
mkdir -p "$T/base" "$T/prod"
for v in base:$BASE prod:$PROD; do
	if ! git -C "$ROOT" archive "${v#*:}" src 2>/dev/null | tar -x -C "$T/${v%%:*}"; then rate "révision ${v#*:} absente de ce dépôt, banc INCOMPLET"; fin; fi
done
NOTE="$T/note.md"
git -C "$ROOT" show "$BASE:docs/claude/notes/2026-12-24_animations_14_armes.md" | tr -d '\r' > "$NOTE"
ANIMATE="$(ls -t "$(cygpath -u "${LOCALAPPDATA:-$HOME/AppData/Local}")"/Roblox/Versions/*/content/avatar/scripts/humanoidAnimateR15.lua 2>/dev/null | head -1)"
if [ -z "$ANIMATE" ]; then rate "script Animate de Roblox introuvable (installation de Studio), banc INCOMPLET"; fin; fi

# noms -----------------------------------------------------------------------------------------------------------------------------
LUS="Packages/|Services/(DataService|ToolService|ShopService)[.]luau$" # les autres services sont posés vides (muets dans monde.luau)
sources() { # $1 = dossier src, $2 = version
	( cd "$1" && find shared server -name '*.luau' | grep -v legacy | sort ) | awk -v root="$1" -v v="$2" -v lus="$LUS" 'BEGIN { printf "SOURCES[\"%s\"] = {}\n", v } { f = $0; k = f; sub(/^server\//, "", k); p = root "/" f; rs = RS; RS = "^$"; c = ""; if (f ~ /^shared\// || k ~ lus) { getline c < p; close(p) } RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"][\"%s\"] = [==========[\n%s\n]==========]\n", v, k, c }'
}
noms() { # $1 = mutant ou rien
	if [ ! -s "$T/noms.luau" ]; then
		local ids n coups ailleurs
		ids=$(grep -oE '^\| `[A-Za-z]+` \| `TOOL_' "$NOTE" | grep -oE '[A-Z][A-Za-z]+' | grep -v TOOL | paste -sd'|')
		n=$(grep -rE "$ids" "$T/prod/src" | wc -l)
		coups=$(tr -d '\r' < "$ROOT/src/shared/Config/Tools.luau" | grep 'NeedsModel = true }\|NeedsModel = true,' | sed 's/.*HitAnimations = { \([^}]*\) }.*/\1/' | grep -oE 'Hit_[A-Za-z]+_[A-Za-z]+' | paste -sd'|')
		ailleurs=$(grep -rE "$coups" "$ROOT/src" | grep -v 'src/shared/Config/Tools.luau:' | wc -l)
		{
			echo "BAVARD = false; SOURCES = {}; VUS_EN_PROD = $n; AILLEURS = $ailleurs; IDS = \"$ids\""
			printf 'NOTE = [==========[\n'; cat "$NOTE"; printf '\n]==========]\n'
			sources "$ROOT/src" actuel; sources "$T/base/src" base; sources "$T/prod/src" prod
			tr -d '\r' < "$H/../ancienprofil-banc/monde.luau"
			tr -d '\r' < "$H/noms.luau"
		} > "$T/noms.luau"
	fi
	{ echo "MUTANT = \"$1\"; VERBOSE = $([ "${VERBOSE:-}" = 1 ] && echo true || echo false)"; cat "$T/noms.luau"; } > "$T/run.luau"
}
# main, vieilles --------------------------------------------------------------------------------------------------------------------
A16="$H/../notes/a44-banc/autres-bancs/a16-banc"
FILES="shared server/Services/WindowService.luau server/Services/Heist client/Controllers/WindowController.luau client/Controllers/ShatterController.luau client/Controllers/HitController.luau"
corps() { # $1 = dossier src
	cat "$A16/stubs.luau" "$A16/../../ext-carve.luau" | tr -d '\r'
	(cd "$1" && find $FILES -name '*.luau' 2>/dev/null | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
	printf 'REAL_ANIMATION_CONTROLLER = [==========[\n'; tr -d '\r' < "$1/client/Controllers/AnimationController.luau"; printf '\n]==========]\n'
	printf 'ANIMATE = [==========[\n'; tr -d '\r' < "$ANIMATE"; printf '\n]==========]\n'
	tr -d '\r' < "$H/pre.luau"
	tr -d '\r' < "$H/../coups2212-banc/pre.luau"
	tr -d '\r' < "$A16/tests.luau" | awk '/^-+ démarrage$/ { exit } { print }'
	tr -d '\r' < "$H/main.luau"
}
jouer() { # $1 = scénario, $2 = « actuel » ou « base », $3 = fichier de sortie
	if [ "${1%%:*}" = noms ]; then
		local m=""; [ "$1" != noms ] && m="${1#*:}"; noms "$m"
	else
		if [ ! -s "$T/corps-$2.luau" ]; then corps "$([ "$2" = base ] && echo "$T/base/src" || echo "$ROOT/src")" > "$T/corps-$2.luau"; fi
		{ echo "SCENARIO = \"$1\"; VERSION = \"$2\""; cat "$T/corps-$2.luau"; } > "$T/run.luau"
	fi
	timeout 500 "$LUAU" "$(cygpath -w "$T/run.luau")" 2>&1 | tr -d '\r' > "$3"
}
for name in $SCENARIOS; do
	f="$T/$(printf '%s' "$name" | tr ':' '-').txt"; ecarts=0
	jouer "$name" actuel "$f"
	if [ "${VERBOSE:-}" = 1 ]; then grep -v '^JOURNAL ' "$f"; fi
	line=$(grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" "$f" | tail -1)
	if [ -z "$line" ]; then tail -15 "$f" | cut -c1-300; rate "scénario $name : arrêté avant la fin (erreur ci-dessus)"; continue; fi
	c=${line%% *}; r=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) .*/\1/')
	if [ "${name%%:*}" = vieilles ]; then
		if [ ! -s "$T/base.txt" ]; then jouer vieilles base "$T/base.txt"; grep '^JOURNAL ' "$T/base.txt" | LC_ALL=C sort -s -k2,2n -k3 > "$T/base.journal"; fi
		grep '^JOURNAL ' "$f" | LC_ALL=C sort -s -k2,2n -k3 > "$f.journal"
		n=$(wc -l < "$f.journal"); ecarts=$(diff "$T/base.journal" "$f.journal" | grep -c '^[<>]')
	fi
	if [ "$name" != "${name#*:}" ]; then
		total=$((total + 1))
		if grep -q "ÉCHEC erreur" "$f" || { [ "$r" = 0 ] && [ "$ecarts" = 0 ]; }; then rate "mutant $name : resté vert ou en erreur"; total=$((total - 1))
		else echo "  mutant $name : rouge comme attendu : $(grep -m1 ÉCHEC "$f" | sed 's/.*ÉCHEC //' | cut -c1-150)$([ "$ecarts" != 0 ] && echo " ($ecarts lignes de journal différentes)")"; fi
		continue
	fi
	grep -E "ÉCHEC|ERREUR|^  mesure" "$f" | cut -c1-300
	echo "  $name : $c contrôles, $r raté(s)"; total=$((total + c)); fails=$((fails + r))
	if [ "$name" = vieilles ]; then
		total=$((total + n))
		if [ "$ecarts" != 0 ] || [ "$n" -lt 1900 ]; then rate "armes d'avant : $ecarts lignes différentes sur $n"; diff "$T/base.journal" "$f.journal" | head -12
		else echo "  armes d'avant, code d'avant / d'aujourd'hui : $n événements, chacun dans la même image"; fi
	fi
done
fin

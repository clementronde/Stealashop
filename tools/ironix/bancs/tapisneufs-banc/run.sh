#!/usr/bin/env bash
# Banc tapisneufs (L-1016, Clément 23/12 ; Features.TreadmillNewModels / …Dev) : ses dix tapis en jeu.
#   niveaux  vrais Config/Upgrades (toute la Config), MachineVariantService : modèle de chaque niveau affiché 1 à 31, modèle
#            absent, tapis vraiment remplacé dans la parcelle d'un joueur existant, prix et gains inchangés ;
#   course   vrai TreadmillFxController sur les dix modèles (attributs relevés dans la place DEV ouverte dans Studio, par MCP, le 23/12) :
#            chaque pièce à plusieurs instants contre la fonction motion de la NOTE de Clément (pas celle du jeu) et contre
#            des angles écrits à la main ; coups, arrêt, VISUAL EFFECTS OFF, distance, hors champ, autre joueur.
#   tri      Sorting (24/12) : ses colis suivent la ligne Path01 à Path37 et reviennent en boucle ; places écrites à la main.
#   ordre    L-1050 point 17 (Clément 25/12, Features.TreadmillNewLast) : les nouveaux après Casino, le dernier de la PROD (passe last).
# Passes on (zones 7 à 12 ouvertes), today (zones du dépôt), off (interrupteur coupé) ; puis des mutants sur une copie.
# Faux Roblox : fidelitemonde-banc/monde.luau.   bash run.sh [racine du dépôt]     VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
NAME="banc tapisneufs"
NOTE="$ROOT/docs/claude/notes/2026-12-23_valide_matin/effets_tapis.md"
FEATURES="shared/Config/Features.luau"
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
for f in "$H/../fidelitemonde-banc/monde.luau" "$H/tests.luau" "$NOTE"; do
	[ -f "$f" ] || { echo "$NAME : fichier absent $f : 0 vérification(s), 1 échec(s)"; exit 1; }
done
if ! grep -q "TreadmillNewModels" "$SRC/$FEATURES"; then
	echo "$NAME : Features sans TreadmillNewModels : 0 vérification(s), 1 échec(s)"; exit 1
fi
bloc() { printf 'SOURCES["%s"] = [==========[\n' "$1"; cat; printf '\n]==========]\n'; }
(cd "$SRC" && ls shared/Config/*.luau shared/PerfLite.luau shared/TreadmillRhythm.luau server/Services/MachineVariantService.luau client/Controllers/TreadmillFxController.luau) > "$T/liste"
# Sources préparées une fois (une centaine de fichiers) ; le fichier muté et Features passent après, à la place des premiers.
while read -r f; do tr -d '\r' < "$SRC/$f" | bloc "$f"; done < "$T/liste" > "$T/sources"
# run_pass <passe> [fichier muté] [expression sed -E]
run_pass() {
	local mode="$1" out="$T/pass.luau"
	{
		printf -- '--!nocheck\nMODE = "%s"\nVERBOSE = %s\nSOURCES = {}\n' "$mode" "$([ "${VERBOSE:-}" = 1 ] && echo true || echo false)"
		cat "$T/sources"
		[ -n "${2:-}" ] && tr -d '\r' < "$SRC/$2" | sed -E "$3" | bloc "$2"
		tr -d '\r' < "$SRC/$FEATURES" | sed -E "s/^(	TreadmillNewLast(Dev)?) = (true|false),/\\1 = $([ "$mode" = last ] && echo true || echo false),/" | case "$mode" in
			on | last) sed -E 's/^(	Zone(7|8|9|10|11|12)) = false,/\1 = true,/' ;;
			off) sed -E 's/^(	TreadmillNewModels(Dev)?) = true,/\1 = false,/; s/^(	Zone(7|8|9|10|11|12)) = false,/\1 = true,/' ;;
			*) cat ;;
		esac | bloc "$FEATURES"
		tr -d '\r' < "$NOTE" | sed -n '/^local function motion/,/^end$/p' | bloc note
		tr -d '\r' < "$H/../fidelitemonde-banc/monde.luau"
		tr -d '\r' < "$H/tests.luau"
	} > "$out"
	command -v cygpath >/dev/null 2>&1 && out="$(cygpath -w "$out")"
	"$LUAU" "$out" 2>&1
}
total=0; failed=0
for MODE in on today off last; do
	out="$(run_pass "$MODE")"
	line=$(printf '%s\n' "$out" | grep -E "^$NAME $MODE : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "$NAME : passe $MODE arrêtée avant la fin (erreur ci-dessus) : 0 vérification(s), 1 échec(s)"; exit 1
	fi
	if [ "${VERBOSE:-}" = 1 ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" | head -30 || true; echo "  $line"; fi
	total=$((total + $(printf '%s' "$line" | sed -E 's/^.* : ([0-9]+) vérif.*/\1/')))
	failed=$((failed + $(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')))
done
# mutant <règle> <fichier> <expression> : doit changer la copie et faire échouer la passe on.
mutant() {
	total=$((total + 1))
	if tr -d '\r' < "$SRC/$2" | sed -E "$3" | cmp -s - <(tr -d '\r' < "$SRC/$2"); then echo "ÉCHEC mutant sans effet : $1"; failed=$((failed + 1)); return; fi
	local passe="${4:-on}" out; out="$(run_pass "$passe" "$2" "$3")"
	if printf '%s\n' "$out" | grep -qE "^$NAME $passe : [0-9]+ vérification\(s\), [1-9][0-9]* échec"; then
		echo "  mutant vu : $1"
	else
		echo "ÉCHEC mutant non vu : $1 : $(printf '%s\n' "$out" | tail -2)"; failed=$((failed + 1))
	fi
}
U=shared/Config/Upgrades.luau; F=client/Controllers/TreadmillFxController.luau; M=server/Services/MachineVariantService.luau
mutant "un tapis au mauvais niveau" $U 's/^	\[5\] = "Ring"/	[6] = "Ring"/'
mutant "les nouveaux restés entre les anciens" $U 's/for level = 1, lastOld do/for level = 1, 0 do/' last
mutant "Casino remplacé aussi" $U 's/local lastOld = \(#TreadmillVariants - 1\) \* TreadmillTierEvery/local lastOld = 40/' last
mutant "tapis de zone d'avant (Knights)" $U 's/"Castle", "Turtle"/"Knights", "Turtle"/'
mutant "modèle absent posé quand même" $U 's/own ~= nil and delivered\(own\)/own ~= nil/'
mutant "règle lue sur le niveau enregistré" $M 's/Formulas\.TreadmillShownLevel\(level\), newModels/level, newModels/'
mutant "va-et-vient d'un seul côté oublié" $F 's/if a\.RunOneWay then/if false then/'
mutant "amorti du coup oublié" $F 's/g = math\.exp\(-a\.RunDecay \* u\)/g = 1/'
mutant "marteau : coup au départ" $F 's/period, last = a\.RunPeriod, 0/period = a.RunPeriod/'
mutant "place des pièces pas rendue" $F 's/^				save\(anim, part, "CFrame"\)/				local _ = nil/'
mutant "écrit hors du champ" $F 's/anim\.center ~= nil and PerfLite/false and PerfLite/'
mutant "colis du tri : la ligne ignorée" $F 's/if a\.RunPath and follow/if false and follow/'
mutant "colis du tri : pas de boucle" $F 's/local v = \(phase \+ speed \* t\) % 1/local v = math.min(phase + speed * t, 1)/'
mutant "colis du tri : taille pas rendue" $F 's/^		save\(anim, entry\.part, "Size"\)/		local _ = nil/'
mutant "réglage VISUAL EFFECTS ignoré" $F 's/^	if not Settings\.VfxReduced\(localPlayer\) then/	if true then/'
echo "$NAME : $total vérification(s), $failed échec(s)"
[ "$failed" -eq 0 ]

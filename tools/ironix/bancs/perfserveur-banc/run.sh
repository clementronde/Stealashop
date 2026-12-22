#!/usr/bin/env bash
# perfserveur (22/12, lot perf-serveur ; Features.GuardRayThrift, GuardFarSweep, GuardGaitThrift ; Guard/Nav, GuardService) : les
# vigiles prennent exactement les mêmes décisions, avec moins de requêtes au moteur. Vrai GuardService, scénarios des bancs
# du vigile (nav, vigile0812, captureretard : la poursuite d'aujourd'hui) et la ronde dans la Supérette du banc.
#   Chaque scénario joue allumé, coupé, et sur la base (fa2a3c9f, avant ce lot) : même EMPREINTE exigée (chaque MoveTo, chemin,
#   saut, animation ; place, direction, vitesse et attributs de chaque vigile à chaque image ; captures).
#   unites    Nav.OutlineDone, KeepFilter, PatrolClear, mémoire de Clear
#   mutants   copies cassées, chacune doit changer l'empreinte ou rougir
#   bash run.sh [racine du dépôt] [scénarios… | tout]     VERBOSE=1 : sorties entières ; TRACE=<dossier> : décisions écrites
# Faux Roblox : prouve les décisions et le nombre de requêtes, ni les ms du vrai serveur ni le ressenti du réseau.
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(cd "$H/../../../.." && pwd)}"; ROOT="${ROOT%/src}"; shift || true
BASE_REV="${BASE_REV:-fa2a3c9f}"
N="${NOTES_BANCS:-}"
if [ -z "$N" ]; then for d in "$(cygpath -u "$LOCALAPPDATA")"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d/nav-banc" ] && N="$d"; done; fi
[ -d "$N/nav-banc" ] || { echo "banc perfserveur : INCOMPLET, notes des bancs introuvables (0 vérification(s), 1 échec(s))"; exit 1; }
TOUS="ronde nav:parcours nav:etagere nav:rideau v12:course v12:recherche v12:retour v12:etagere v12:sortie close:retard_2_0_3 unites mutants"
SCENARIOS="${*:-ronde nav:parcours v12:course unites mutants}" # une dizaine de minutes ; « tout » : les 12
[ "$SCENARIOS" = tout ] && SCENARIOS="$TOUS"
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
checks=0; fails=0
dit() { checks=$((checks + 1)); if [ "$1" -eq 0 ]; then [ "${VERBOSE:-}" = 1 ] && echo "  ok   $2"; else echo "ÉCHEC $2"; fails=$((fails + 1)); fi; return 0; }
SWITCHES="GuardRayThrift|GuardFarSweep|GuardGaitThrift"
# Arbre des bancs du vigile : interrupteurs d'avant la sortie (coupe.sh), puis ceux du vigile de ronde d'aujourd'hui.
echo 'cp -r "$1/src" "$2"' > "$T/copie.sh"
arbre() { # arbre <src> <dossier>
	mkdir -p "$T/avant/tools/ironix"; rm -rf "$T/avant/src"; cp -r "$1" "$T/avant/src"
	cp "$ROOT/tools/ironix/sortie-v1-candidate.changements.tsv" "$T/avant/tools/ironix/" 2>/dev/null
	bash "$N/sortie-lot1-banc/coupe.sh" "$T/copie.sh" "$T/avant" "$2/v" >/dev/null
	# Lampe allumée partout : le magasin du harnais est en zone 1, sans lampe depuis L-941 ; ici on veut le repérage.
	perl -pi -e 's/^(\tGuardZoneLight(?:Dev)?) = \w+,/$1 = false,/; s/^(\tGuardGaitThrottle) = \w+,/$1 = true,/' "$2/v/shared/Config/Features.luau"
	cp -r "$1" "$2/c"
	perl -pi -e 's/^(\s*)BaseSeconds = 0\.34,/${1}BaseSeconds = 0.25,/' "$2/c/shared/Config/Chase.luau" # comme captureretard
}
mkdir -p "$T/on" "$T/off" "$T/base" "$T/n"
arbre "$ROOT/src" "$T/on"
cp -r "$T/on/v" "$T/off/v"; cp -r "$T/on/c" "$T/off/c"
perl -pi -e "s/^(\\t(?:$SWITCHES)(?:Dev)?) = \\w+,/\$1 = false,/" "$T/off/v/shared/Config/Features.luau" "$T/off/c/shared/Config/Features.luau"
mkdir -p "$T/g"
if git -C "$ROOT" archive "$BASE_REV" src 2>/dev/null | tar -x -C "$T/g" && [ -d "$T/g/src" ]; then arbre "$T/g/src" "$T/base"; else dit 1 "arbre de base $BASE_REV introuvable (INCOMPLET)"; fi
C="$ROOT/tools/ironix/bancs/captureretard-banc"
sed -e "s#^ME=.*#ME=\"$N/close-banc\"#" -e "s#\"\$ME/preclose.luau\"#\"$C/pre.luau\"#" -e 's# "$A443/pre443.luau"##' "$N/close-banc/assemble.sh" > "$T/n/close.sh"
{
	cat "$N/a443-banc/tests.tete.luau"
	awk '/^\tif S == "loi" then$/ { exit } /check\(V3.HoldDistance == 24/ { skip = 2 } skip > 0 { skip--; next } { print }' "$N/a443-banc/tests.scenarios.luau"
	cat "$N/intercept-banc/tests.intercept.luau"
	sed 's/>= (PING\[P\] or 0) - 1e-9/>= (PING[P] or 0) \/ 2 - 1e-9/' "$N/close-banc/tests.close.luau"
	cat "$C/tests.retard.luau" "$N/intercept-banc/tests.fin.luau"
} > "$T/n/tests.close.luau"
{ awk '/^if BASE == "parcours" or BASE == "rapide" then$/ { exit } { print }' "$N/nav-banc/tests.nav.luau"; cat "$H/tests.ronde.luau"; } > "$T/n/tests.ronde.luau"
{ awk '/^if BASE == "parcours" or BASE == "rapide" then$/ { exit } { print }' "$N/nav-banc/tests.nav.luau"; cat "$H/tests.unites.luau"; } > "$T/n/tests.unites.luau"
RONDE="ChaseV3 GuardScale GuardDayPatrol GuardPatrolSmooth GuardAlert StoreStealth GuardInspect GuardNavV2 GuardConeMatch GuardNoticeTrot GuardNoticeTrot2x GuardStateReadable GuardReturnSmooth ChaseOnTake"
joue() { # joue <on|off|base|dossier> <scénario> : sortie dans $T/sortie
	local dir="$T/$1" out="$T/run.luau" nom="${2#*:}" extra=""
	case "$2" in
	close:*) bash "$T/n/close.sh" "$dir/c" "$T/n/tests.close.luau" "$nom" > "$out" ;;
	v12:*) bash "$N/vigile0812-banc/assemble.sh" "$dir/v" "$N/vigile0812-banc/tests.0812.luau" "$nom" > "$out" ;;
	nav:*) bash "$N/nav-banc/assemble.sh" "$dir/v" "$N/nav-banc/tests.nav.luau" "$nom" > "$out" ;;
	unites) bash "$N/nav-banc/assemble.sh" "$dir/v" "$T/n/tests.unites.luau" unites > "$out" ;;
	ronde)
		rm -rf "$T/r"; cp -r "$dir/v" "$T/r"
		for x in $RONDE; do perl -pi -e "s/^(\\t$x) = \\w+,/\$1 = true,/" "$T/r/shared/Config/Features.luau"; done
		bash "$N/nav-banc/assemble.sh" "$T/r" "$T/n/tests.ronde.luau" ronde > "$out"
		extra="$H/points.luau" ;;
	esac
	tr -d '\r' < "$out" | perl -e 'my ($a, $b, $c, $e, $t) = @ARGV; sub lire { my $f = shift; return "" if $f eq ""; open(my $h, "<:raw", $f) or die $f; local $/; my $s = <$h>; $s =~ s/\r//g; $s }
		my $s = do { local $/; <STDIN> }; my ($x, $y, $z) = (lire($a), lire($b), lire($c));
		$s =~ s/^startBanc\(\)$/PS_TRACE = $t\n$x\nstartBanc()\n$y\n$z/m or die "startBanc introuvable\n"; print $s, "\n", lire($e)' \
		"$H/crochet.luau" "$H/apres.luau" "$extra" "$H/fin.luau" "$([ -n "${TRACE:-}" ] && echo true || echo false)" > "$out.2"
	timeout 550 bash "$N/a172-banc/corrige.sh" a168 bash -c '"$HOME/.rokit/bin/luau.exe" "$1"' _ "$(cygpath -w "$out.2")" > "$T/sortie" 2>&1
	if [ -n "${TRACE:-}" ]; then mkdir -p "$TRACE"; cp "$T/sortie" "$TRACE/${2//:/_}.$1.txt"; fi
	[ "${VERBOSE:-}" = 1 ] && grep -v '^TRACE' "$T/sortie"
	return 0
}
empreinte() { grep -a '^EMPREINTE' "$T/sortie" | tail -1; }
rates() { grep -aE "ÉCHEC" "$T/sortie" | grep -vE "échec\(s\)" | sort; }
mutant() { # mutant <nom> <scénario> <fichier> <perl>
	rm -rf "$T/m"; cp -r "$T/on" "$T/m"
	perl -0pi -e 's/\r\n/\n/g; '"$4" "$T/m/v/$3" "$T/m/c/$3"
	if perl -0pe 's/\r\n/\n/g' "$T/on/v/$3" | cmp -s - "$T/m/v/$3"; then dit 1 "mutant $1 : pas posé"; return; fi
	local cle="$T/vrai.${2//:/_}" vrai
	if [ ! -f "$cle" ]; then joue on "$2"; echo "$(empreinte) $(rates)" > "$cle"; fi
	vrai="$(cat "$cle")"
	joue m "$2"; local faux; faux="$(empreinte) $(rates)"
	[ "$vrai" != " " ] && [ "$faux" != " " ] && [ "$faux" != "$vrai" ]; local code=$?
	dit $code "mutant $1 : attrapé"
	echo "  mutant $1 ($2) : $([ $code -eq 0 ] && echo rouge || echo "PAS rouge")"
}
for s in $SCENARIOS; do
	if [ "$s" = mutants ]; then
		V=server/Services/Guard/Nav.luau
		mutant "boîte du corps oubliée quand les rayons sont faits" unites $V 's/if type\(boxTop\) ~= "number"/if inner or type(boxTop) ~= "number"/'
		mutant "rayons sautés au lieu de vérifiés (Clear)" unites $V 's/local clear = bodyClear\(guard, goal, shrink\)\n/local clear = bodyClear(guard, goal, shrink, true)\n/'
		mutant "mémoire de Clear gardée d'un pas à l'autre" nav:parcours $V 's/st\.memoStep == step and st\.memoFrom == from and st\.memoGoal == goal/st.memoGoal ~= nil/'
		mutant "passage libre cru sans limite de temps ni de but" unites $V 's/st\.farGoal == goal and now - at < FAR_RECHECK and //'
		mutant "liste d'exclusions jamais refaite" unites $V 's/if before\[i\] ~= inst then/if false then/; s/#before == #list and //'
		mutant "vitesse d'animation différente jamais renvoyée" nav:parcours server/Services/GuardService.luau 's/math\.abs\(track\.Speed - speed\) <= 1e-3/math.abs(track.Speed - speed) <= 9/'
		continue
	fi
	if [ "$s" = unites ]; then
		joue on unites
		n="$(grep -aoE '^[0-9]+ vérification\(s\), [0-9]+ échec' "$T/sortie" | tail -1)"
		[ -n "$n" ] && [ "${n##*, }" = "0 échec" ]; dit $? "unites : ${n:-arrêté avant la fin}"
		rates | head -20; echo "  unites : ${n:-INCOMPLET}(s)"
		continue
	fi
	joue base "$s"; ref="$(empreinte)"; refrates="$(rates)"; cb="$(grep -a '^COMPTES' "$T/sortie")"
	if [ -z "$ref" ]; then tail -15 "$T/sortie"; dit 1 "$s : base arrêtée avant la fin"; continue; fi
	joue off "$s"; off="$(empreinte)"; or="$(rates)"
	[ "$off" = "$ref" ] && [ "$or" = "$refrates" ]; dit $? "$s : coupé = base ($off / $ref)"
	joue on "$s"; on="$(empreinte)"; nr="$(rates)"; co="$(grep -a '^COMPTES' "$T/sortie")"
	[ "$on" = "$ref" ] && [ "$nr" = "$refrates" ]; dit $? "$s : allumé = base, décision par décision ($on / $ref)"
	echo "  $s : $ref$([ -n "$refrates" ] && echo " ; $(printf '%s\n' "$refrates" | wc -l) échec(s) du banc d'origine, les mêmes sur la base")"
	printf '%s\n' "$cb" | sed 's/^COMPTES/    avant/'; printf '%s\n' "$co" | sed 's/^COMPTES/    après/'
	grep -a '^FILTRE' "$T/sortie" | sed 's/^/    après : /'
done
echo "banc perfserveur (mêmes décisions des vigiles, moins de requêtes) : $checks vérification(s), $fails échec(s)"
[ "$fails" -eq 0 ]

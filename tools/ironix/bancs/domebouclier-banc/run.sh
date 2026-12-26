#!/usr/bin/env bash
# Banc domebouclier (L-981, 26/12 ; Features.BaseShieldDome) : le dôme de Clément autour d'une boutique sous bouclier (tests.luau), puis un
# mutant par règle, chacun doit rougir. Monde de ../convoite-banc/feu.luau (faux Roblox à CFrame complètes), pris jusqu'à ses modèles.
#   bash run.sh [racine du dépôt]   VERBOSE=1 : lignes ok   MUTANTS=0 : sans les mutants
set -u
H="$(cd "$(dirname "$0")" && pwd)"; ROOT="${1:-$(git -C "$H" rev-parse --show-toplevel)}"; ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"; T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
C=client/Controllers/BaseShieldDomeController.luau
if [ ! -f "$ROOT/src/$C" ]; then echo "banc domebouclier : SAUTÉ (arbre d'avant le dôme), 0 vérification(s), 0 échec(s)"; exit 0; fi
{
	echo "VERBOSE = $([ "${VERBOSE:-}" = 1 ] && echo true || echo false); SOURCES = { actuel = {} }"
	(cd "$ROOT/src" && ls "$C" shared/ShopFloor.luau shared/ShopInside.luau shared/Config/*.luau) | awk -v root="$ROOT/src" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES.actuel[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
} > "$T/sources.luau"
{ tr -d '\r' < "$H/../convoite-banc/feu.luau" | sed '/^-- Ce que Clément pose/,$d'; tr -d '\r' < "$H/tests.luau"; } > "$T/suite.luau"
tr -d '\r' < "$ROOT/src/$C" > "$T/avant"
jouer() { # <nom> [source mutée]
	{
		cat "$T/sources.luau"
		if [ -n "${2:-}" ]; then printf 'SOURCES.actuel["%s"] = [==========[\n' "$C"; cat "$2"; printf '\n]==========]\n'; fi
		cat "$T/suite.luau"
	} > "$T/$1.luau"
	timeout 120 "$LUAU" "$(cygpath -w "$T/$1.luau")" > "$T/$1.out" 2>&1
}
jouer base; [ "${VERBOSE:-}" = 1 ] && cat "$T/base.out" || grep ÉCHEC "$T/base.out"
ligne=$(grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" "$T/base.out" | tail -1)
if [ -z "$ligne" ]; then tail -12 "$T/base.out" | cut -c1-400; echo "banc domebouclier : arrêté avant la fin, 0 vérification(s), 1 échec(s)"; exit 1; fi
n=${ligne%% *}; e=$(echo "$ligne" | sed -E 's/.*, ([0-9]+) .*/\1/')
mutant() { # <nom> <perl> ; rouge : au moins une attente ratée (le reste peut s'arrêter, le dôme attendu n'étant plus là)
	(
		perl -0pe "$2" "$T/avant" > "$T/$1.src"
		if cmp -s "$T/avant" "$T/$1.src"; then echo "  ÉCHEC mutant $1 : pas posé"; exit; fi
		jouer "$1" "$T/$1.src"
		vu=$(grep "^ÉCHEC" "$T/$1.out" | grep -v "erreur de script" | head -1 | cut -c1-120)
		if [ -n "$vu" ]; then echo "  mutant $1 : rouge, $vu"; else echo "  ÉCHEC mutant $1 : pas vu ($(tail -1 "$T/$1.out" | cut -c1-150))"; fi
	) > "$T/$1.verdict" &
	while [ "$(jobs -rp | wc -l)" -ge 3 ]; do wait -n; done
}
if [ "${MUTANTS:-1}" != 0 ]; then
	mutant fin 's/ or BaseShield\.Left\(plot, now\) <= 0 then/ then/'
	mutant palier 's/if dome and dome\.key ~= key then/if false then/'
	mutant taille 's/return if back == nil or back > .*\n/return DOME.Base\n/'
	mutant dedans 's/< dome\.radius\n/< 48.2\n/'
	mutant gabarit 's/ or not plot:IsDescendantOf\(Workspace\)//'
	mutant arrivee 's/ and bare\[plot\] == owner//'
	mutant rayon 's/\t\t\tinst\.CanQuery = false\n//'
	mutant reglage 's/local animated = not calm and/local animated =/'
	mutant interrupteur 's/if LiveFeatures\.On\("BaseShieldDome"\) then/if true then/'
	mutant telephone 's/DOME\.TilesTouch else/DOME.Tiles else/'
	mutant image 's/\tcurrent\.link:Disconnect\(\)\n//'
	mutant rendu 's/dome\.rest\[name\] or 1\)/1)/'
	wait; cat "$T"/*.verdict; n=$((n + $(ls "$T"/*.verdict | wc -l))); e=$((e + $(cat "$T"/*.verdict | grep -c "^  ÉCHEC")))
fi
echo "banc domebouclier (dôme du bouclier de base) : $n vérification(s), $e échec(s)"; exit $((e > 0))

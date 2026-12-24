#!/usr/bin/env bash
# Banc pistesarmes (L-1034, 24/12 ; Features.WeaponAnimsOnDemand, Shared/Anim/WeaponAnims) : les animations d'arme se chargent à
# l'équipement ; un Animator n'accepte que 256 pistes, le contrat du joueur en compte 343, 350 avec L-982. Vrais AnimationController,
# AnimPlayer, HitController, WindowController, ShatterController et WindowService, sur le faux Roblox et les pistes simulées du banc
# coups2212 ; tout le contrat posé, les 39 armes en vente.
#   compte     un joueur apparaît, change d'arme dix fois, puis passe par les 39, puis réapparaît : jamais plus de 200 pistes
#   sanslefix  interrupteur coupé : tout le contrat chargé à l'apparition, comme avant (le défaut, montré)
#   avant, apres   le même joueur, geste pour geste, interrupteur coupé puis allumé : chaque animation, coup envoyé, son d'impact,
#              arrêt sur image et fondu dans la même image (journaux comparés ligne à ligne) ; premier coup de chaque arme compris
#   <scénario>:<mutant>   une ligne du vrai code cassée : au moins un écart attendu
#   bash run.sh [racine du dépôt] [scénarios…]   VERBOSE=1 : sortie complète      GARDER=<dossier> : y copie les journaux
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$H/../../../..}"; ROOT="${ROOT%/src}"; shift || true
if command -v cygpath >/dev/null 2>&1; then ROOT="$(cygpath -u "$ROOT")"; fi
SRC="$(cd "$ROOT" && pwd)/src" || exit 1
LUAU="$HOME/.rokit/bin/luau.exe"; LABEL="banc pistesarmes"
SCENARIOS="${*:-compte sanslefix avant apres compte:toutrecharge compte:marqueurs compte:jamaislibere compte:encours apres:premiercoup apres:sansattribut apres:sansson apres:corps}"
A16="$H/../notes/a44-banc/autres-bancs/a16-banc"
FILES="shared server/Services/WindowService.luau server/Services/Heist client/Controllers/WindowController.luau client/Controllers/ShatterController.luau client/Controllers/HitController.luau"
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
{
	cat "$A16/stubs.luau" "$A16/../../ext-carve.luau" | tr -d '\r'
	(cd "$SRC" && find $FILES -name '*.luau' 2>/dev/null | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
	printf 'REAL_ANIMATION_CONTROLLER = [==========[\n'; tr -d '\r' < "$SRC/client/Controllers/AnimationController.luau"; printf '\n]==========]\n'
	tr -d '\r' < "$H/pre.luau"
	tr -d '\r' < "$H/../coups2212-banc/pre.luau"
	tr -d '\r' < "$A16/tests.luau" | awk '/^-+ démarrage$/ { exit } { print }'
	tr -d '\r' < "$H/tests.luau"
} > "$T/corps.luau"
total=0; fails=0
for name in $SCENARIOS; do
	{ echo "SCENARIO = \"$name\""; cat "$T/corps.luau"; } > "$T/run.luau"
	f="$T/$(printf '%s' "$name" | tr ':' '-').txt"
	"$LUAU" "$(cygpath -w "$T/run.luau")" 2>&1 | tr -d '\r' > "$f"
	if [ "${VERBOSE:-}" = 1 ]; then grep -v '^JOURNAL ' "$f"; fi
	line=$(grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" "$f" | tail -1)
	if [ -z "$line" ]; then tail -15 "$f" | cut -c1-300; echo "scénario $name : arrêté avant la fin (erreur ci-dessus)"; total=$((total + 1)); fails=$((fails + 1)); continue; fi
	c=${line%% *}; r=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) .*/\1/')
	grep '^JOURNAL ' "$f" | LC_ALL=C sort -s -k2,2n -k3 > "$f.journal" # deux pistes dans la même image : Roblox ne fixe pas leur ordre
	if [ -n "${GARDER:-}" ]; then cp "$f.journal" "$GARDER/"; fi
	ecarts=0
	if [ "${name%%:*}" = apres ] && [ -s "$T/avant.txt.journal" ]; then ecarts=$(diff "$T/avant.txt.journal" "$f.journal" | grep -c '^[<>]'); fi
	if [ "$name" != "${name#*:}" ]; then
		total=$((total + 1))
		if grep -q "ÉCHEC erreur" "$f" || { [ "$r" = 0 ] && [ "$ecarts" = 0 ]; }; then echo "  ÉCHEC mutant $name : resté vert ou en erreur"; fails=$((fails + 1))
		else echo "  mutant $name : rouge comme attendu : $(grep -m1 ÉCHEC "$f" | sed 's/.*ÉCHEC //' | cut -c1-150) ($ecarts lignes de journal différentes)"; fi
		continue
	fi
	grep -E "ÉCHEC|ERREUR" "$f" | cut -c1-300
	echo "  $name : $c contrôles, $r raté(s)"; total=$((total + c)); fails=$((fails + r))
	if [ "$name" = apres ]; then
		n=$(wc -l < "$f.journal"); total=$((total + n))
		if [ "$ecarts" != 0 ] || [ "$n" -lt 1500 ]; then
			echo "ÉCHEC avant / après : $ecarts lignes différentes sur $n"; diff "$T/avant.txt.journal" "$f.journal" | head -12; fails=$((fails + 1))
		else echo "  avant / après : $n événements, chacun dans la même image"; fi
	fi
done
echo "$LABEL : $total vérification(s), $fails échec(s)"
exit $((fails > 0))

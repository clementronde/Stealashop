#!/usr/bin/env bash
# Banc quetesnuit (L-1043, L-1024 point 1 ; Features.NightQuests / …Dev) : l'alarme en panne et les quêtes de nuit. Vrais
# NightQuestService, NightCycleService, SkillTreeService (verrou), PvPService, BaseShieldService, PlayerTitleService, PlotService,
# WindowService, DisplayService, CarryService, BatService, Config et Net, sur le faux Roblox d'a32 (monde.luau : bouchons).
#   nuits      nuits entières au rythme du vrai cycle (8 min de jour, 4 min de nuit) : tenue, deux nuits de suite, sauvegarde,
#              reconnexion, perdue, reprise ; verdict à l'aube ;
#   choix      chaque règle de choix, une par une ;      verrou   verrou gratuit coupé, verrou payé et bouclier gardés ;
#   vols       chaque sorte de vol, repris ou racheté (vrai RevengeService) avant l'aube ;                     depart   propriétaire parti, trop peu de joueurs à l'aube ;
#   renaissance  repris au voleur puis donné à la vraie renaissance ; range  objets rangés par le propriétaire ; erreur  à l'aube ;
#   prive      serveur privé payant ;                    fermee   rue fermée la nuit ;
#   forcee     nuit lancée ou écourtée sur la PROD ;     livre    récompense livrée après coup ;
#   essai, essaiprod  NightQuestService.Test, au DEV et place PROD ouverte dans Studio ; prod  valeurs du dépôt en PROD ;
#   off      coupé au DEV ;
#   client, autres, panneau   les écrans de Clément (faux, à ses noms) chez le propriétaire et chez les autres, gyrophares et ouvriers ;
#              OutOfOrder sur le verrou ; d'abord sans eux ;
#   profil     vrai DataService et vrai ProfileStore (profil.luau, monde du banc ancienprofil) : serveur planté, départ, retour, coupé puis rallumé.
#   mut-<nom>  une règle du vrai code cassée : au moins un échec attendu (mutants.sh les lance tous).
# Ne démontre pas : le rendu, le ressenti d'une nuit à plusieurs.
#   bash run.sh [racine du dépôt] [scénarios…]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(cd "$H/../../../.." && pwd)}"; ROOT="${ROOT%/src}"; shift || true
SRC="$ROOT/src"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
SCENARIOS="${*:-nuits choix verrou vols renaissance range erreur depart prive fermee forcee livre essai essaiprod off prod client autres panneau profil}"
LABEL="banc quetesnuit (alarme en panne, quêtes de nuit)"
N="${NOTES_BANCS:-}"
if [ -z "$N" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"; command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && N="$d"; done
fi
O="$N/a37-banc/autres-bancs/a32-banc"
[ -f "$O/setup.luau" ] || { echo "$LABEL : mise en place d'a32 introuvable ($O) : 0 vérification(s), 1 échec(s)"; exit 1; }
if ! grep -q "	NightQuests = " "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, pas de Features.NightQuests : 0 vérification(s), 0 échec(s)"; exit 0
fi
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
w() { if command -v cygpath >/dev/null 2>&1; then cygpath -w "$1"; else echo "$1"; fi; }
FILES="shared client/Controllers/UI client/Controllers/NightQuest"
for s in TheftAlertService PvPService BaseShieldService SkillTreeService BatService StatsService DisplayService PlotService WindowService CarryService NightCycleService NightQuestService PlayerTitleService RevengeService RebirthService PvP/ShopAttack PvP/RobRules; do FILES="$FILES server/Services/$s.luau"; done
for c in NightQuestController ShopLockController TheftAlertController BatController ShelfBoxController; do FILES="$FILES client/Controllers/$c.luau"; done
(cd "$SRC" && find $FILES -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }' > "$T/sources.luau"

total=0; fails=0
for name in $SCENARIOS; do
	if [ "$name" = profil ] || [ "${name#mut-profil}" != "$name" ]; then
		out=$(bash "$H/profil.sh" "$ROOT" "$name" 2>&1)
	else
		{
			if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
			echo "SCENARIO = \"$name\""
			cat "$O/stubs.luau" "$O/ext29.luau" "$O/ext32.luau" "$O/../stub-anticheat.luau" "$T/sources.luau" "$O/setup.luau"
			cat "$H/monde.luau" "$H/tests.luau" | tr -d '\r'
		} > "$T/run.$name.luau"
		out=$("$LUAU" "$(w "$T/run.$name.luau")" 2>&1)
	fi
	line=$(printf '%s\n' "$out" | grep -E "^scénario .* : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | grep -vE "PRINT|WARN" | tail -25
		echo "scénario $name : arrêté avant la fin (erreur ci-dessus)"; fails=$((fails + 1)); continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; fi
	if [ "${name#mut-}" != "$name" ]; then
		total=$((total + 1))
		if printf '%s' "$line" | grep -q ", 0 échec(s)$"; then echo "  ÉCHEC mutant $name : resté vert"; fails=$((fails + 1))
		else echo "  mutant $name : rouge comme attendu ($(printf '%s\n' "$out" | grep "ÉCHEC" | head -1 | sed -E 's/.*ÉCHEC[ :]*/casse vue : /' | cut -c1-150))"; fi
		continue
	fi
	printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true
	c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/'); f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $name : $c contrôles, $f raté(s)"
	total=$((total + c)); fails=$((fails + f))
done
echo "$LABEL : $total vérification(s), $fails échec(s)"
exit $((fails > 0))

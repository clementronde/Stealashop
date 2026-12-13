#!/usr/bin/env bash
# Banc tutonight (Cantin 14/12, « tu fais tout ce qu'il a dit » : retour de l'autre IA sur le tuto, section 11 « 1 · Nuit » ;
# Features.TutorialNightRescue / TutorialNightRescueDev) : un joueur en tuto que la nuit rattrape avec son premier objet est
# rapatrié chez lui avec cet objet, rangé par la transaction normale, une seule fois.
# Harnais du banc nuitmaison (a426-banc/autres-bancs/a36z : vrais NightCycleService, CarryService, PlotService,
# StoreHeistService, AntiCheatService strict, DisplayService…), plus le vrai UnboxService (rangement).
# Passes : on (TutorialNightRescue = true ; marque et ouverture simulées), real (allumé, vrai chemin sans espion : accroche
# du tuto, vitrine cassée, OpenShelfBox, cinématique, RevealDone, puis la nuit ; tests.real.luau) et off
# (TutorialNightRescue et …Dev = false : comme avant). Dans toutes,
# NightTeleportHome = true (fichier) et CarryNeverLost = false (la place garantie du rapatriement se voit seule).
# Interrupteurs posés par le banc dans les sources lues (pre.<passe>.luau) : pas d'enveloppe coupe.sh.
# Arbre sans Features.TutorialNightRescue : « on » rougit (défaut reproduit), « off » passe (comme avant).
# Entrée du lanceur :  "tutonight:$REPO/tools/ironix/bancs/tutonight-banc/run.sh:$REPO"
#   bash run.sh [racine du dépôt]   TN_PASSES="on real off" ; VERBOSE=1 : sortie complète ; NOTES_BANCS=<notes des bancs>
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
if [ -z "${NOTES_BANCS:-}" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && NOTES_BANCS="$d"
	done
fi
B="$NOTES_BANCS"
Z="$B/a426-banc/autres-bancs/a36z"
FILES="shared server/Services/AntiCheatService.luau server/Services/CarryService.luau server/Services/StatsService.luau server/Services/StoreHeistService.luau server/Services/WindowService.luau server/Services/ToolService.luau server/Services/BatService.luau server/Services/GuardService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/PvPService.luau server/Services/DisplayService.luau server/Services/NightCycleService.luau server/Services/UnboxService.luau server/Services/Prize"
sources() {
	(cd "$SRC" && find $FILES -name '*.luau' 2>/dev/null | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
total_checks=0
total_fails=0
for name in ${TN_PASSES:-on real off}; do
	pre="$name"; tests="tests.luau"
	if [ "$name" = "real" ]; then pre="on"; tests="tests.real.luau"; fi
	OUT="$TMP/run.$name.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$Z/stubs.luau" "$Z/ext29.luau" "$Z/ext36.luau"
		sources
		if [ -f "$B/a147-banc/retour-base-actif.luau" ]; then cat "$B/a147-banc/retour-base-actif.luau"; fi
		cat "$B/a134-banc/levier-force.luau"
		cat "$B/a134-banc/coups-en-rafale.luau"
		cat "$B/a103-banc/ancien-deroule.luau"
		tr -d '\r' < "$H/pre.$pre.luau"
		cat "$Z/setup.luau"
		tr -d '\r' < "$H/$tests"
	} > "$OUT"
	out=$(timeout 300 "$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^scénario .* : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "passe $name : arrêtée avant la fin (erreur ci-dessus)"
		total_fails=$((total_fails + 1))
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then
		printf '%s\n' "$out"
	else
		printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true
	fi
	c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $name : $c contrôles, $f raté(s)"
	total_checks=$((total_checks + c))
	total_fails=$((total_fails + f))
done
echo "banc tutonight : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))

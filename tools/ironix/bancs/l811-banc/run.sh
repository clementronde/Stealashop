#!/usr/bin/env bash
# Banc l811 (12/12, L-811 de Clément, fiche docs/claude/taches/ANA-001.md ; Features.QuitAnalytics / QuitAnalyticsDev) :
# quand et pourquoi le joueur quitte. Vrais TelemetryService, Telemetry/Quit, Config/Telemetry, Config/Features et
# Config/DeepFreeze sur le faux Roblox minimal du banc firstheist (tests.luau) :
#   on      jeu DEV, allumé : SessionEnd (durée, LastAction, Phase, Cohort), QuitAfter (moment fort de moins de 300 s),
#           TutorialStepTime (Done, Skipped, Left ; retour en arrière sans double), FirstUnbox ($/s, une fois par profil),
#           ReturnVisit (heures, Gap, PrevPhase), battement SessionPulse toutes les 30 s (10 en 5 min), BindToClose
#           (Shutdown), un seul départ par session, actions et moments en listes fermées, champs du profil écrits au départ,
#           ancien profil sans les champs chargé sans erreur (FirstUnboxAt = -1, ni FirstUnbox ni ReturnVisit) ;
#   off     coupé : aucun des 6 événements, rien d'écrit dans les profils, l'accroche d'avant du tuto toujours appelée ;
#   static  TutorialService appelle OnStepChanged (Start, changement d'étape, fin par le jeu, fin) et pose le drapeau de
#           Passer ; DataService ne met aucun des 4 champs dans son gabarit ; Types/Profile les déclare facultatifs.
# Entrée du lanceur à ajouter par le chef :  "l811:$H/l811-banc/run.sh:$REPO"  (ou $REPO/tools/ironix/bancs/l811-banc)
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc l811 (départ du joueur : SessionEnd, QuitAfter, TutorialStepTime, FirstUnbox, ReturnVisit, battement)"
if ! grep -q "QuitAnalytics" "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, Features.QuitAnalytics pas encore fusionné : 0 vérification(s), 0 échec(s)"
	exit 0
fi
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
FILES="shared/Config/DeepFreeze.luau shared/Config/Features.luau shared/Config/Telemetry.luau server/Services/TelemetryService.luau server/Services/Telemetry/Quit.luau"
total=0
failed=0
for PASS in on off; do
	OUT="$TMP/run.$PASS.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		echo "PASS = \"$PASS\""
		echo "SOURCES = {}"
		(cd "$SRC" && ls $FILES) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
		cat "$ME/tests.luau"
	} > "$OUT"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|error|hors liste" | head -30; fi
	line=$(printf '%s\n' "$out" | grep -E "^scénario l811-$PASS : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -20
		echo "  $PASS : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1))
		continue
	fi
	c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/'); f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $PASS : $c vérification(s), $f échec(s)"
	total=$((total + c)); failed=$((failed + f))
done
# Statique
st_c=0; st_f=0
stat() { # stat <condition 0/1> <libellé>
	st_c=$((st_c + 1))
	if [ "$1" != "0" ]; then st_f=$((st_f + 1)); echo "ÉCHEC static : $2"; elif [ "${VERBOSE:-}" = "1" ]; then echo "ok static : $2"; fi
}
T="$SRC/server/Services/TutorialService.luau"
n=$(grep -c "pcall(TutorialService.OnStepChanged" "$T"); [ "$n" -ge 4 ]; stat $? "TutorialService appelle OnStepChanged aux 4 endroits ($n)"
grep -q '"Start")' "$T"; stat $? "TutorialService : outcome Start au début du tuto"
n=$(grep -c "TutorialService._Skipping = true" "$T"); [ "$n" -ge 2 ]; stat $? "TutorialService : drapeau de Passer posé ($n)"
n=$(grep -c "TutorialService._Skipping = false" "$T"); [ "$n" -ge 4 ]; stat $? "TutorialService : drapeau de Passer toujours retiré ($n)"
! grep -qE "LastLeaveAt|LastMoment|LastPhase|FirstUnboxAt" "$SRC/server/Services/DataService.luau"; stat $? "DataService : aucun des 4 champs dans le gabarit"
for fld in LastLeaveAt LastMoment LastPhase FirstUnboxAt; do
	grep -qE "^\s+$fld: [a-z]+\?," "$SRC/shared/Types/Profile.luau"; stat $? "Types/Profile : $fld facultatif"
done
echo "  static : $st_c vérification(s), $st_f échec(s)"
total=$((total + st_c)); failed=$((failed + st_f))
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

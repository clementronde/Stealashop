#!/usr/bin/env bash
# Comme les bancs voisins (DEV = PROD, 11/12) : le faux Roblox d'a32 suppose les interrupteurs de main d'avant l'alignement ; le
# banc tourne sur une copie de src où le relevé tools/ironix/sortie-v1-candidate.changements.tsv est remis à main
# (sortie-lot1-banc/coupe.sh) ; chaque scénario pose ensuite lui-même les interrupteurs qu'il teste (tests.luau).
# Banc duel2412 (24/12, L-1036 : écran de duel au début du piège du verrou, Features.LockDuelIntro / LockDuelIntroDev) : vrais
# LockTrapService, PvPService, BatService, SkillTreeService, WindowService, LockTrapController, LockDuelController, HudMask,
# TheftAlertController et le module de Clément (UI/DuelBandes), sur le faux Roblox d'a32. Un seul client par scénario.
#   voleur    vu par l'enfermée : un voleur qui porte l'objet du propriétaire (coup « Defend »), chrono complet, second duel ;
#   avant     un coup donné entre le verrou et l'ouverture de l'écran compte encore ;
#   trois     vu par le propriétaire : trois voleurs, un quatrième qui entre, coups de et sur ceux de dehors, mort de l'un ;
#   renfort   vu par le nouveau : enfermé alors que le décompte d'une autre court déjà ;
#   arrets    mort, sortie, verrou retiré, écran absent, effets réduits, tremblement, préparation lente ou en erreur, retard, doublon ;
#   off       interrupteur coupé : le piège d'avant ;
#   mut-<nom> une règle cassée dans le vrai code : au moins un échec attendu (mutants.sh les joue tous).
#   bash run.sh [racine du dépôt] [scénarios…]      VERBOSE=1 : sortie complète
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
set -u
H="$(cd "$(dirname "$0")" && pwd)"
NOTES="${NOTES_BANCS:-}"
if [ -z "$NOTES" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"; command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && NOTES="$d"; done
fi
O="$NOTES/a37-banc/autres-bancs/a32-banc"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
shift || true
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
if [ "${MUTANTS:-}" = "1" ]; then
	DEFAUT="$(tr -d '\r' < "$H/tests.luau" | sed -nE 's/^[[:space:]]*\["(mut-[a-z0-9-]+)"\] = .*/\1/p' | tr '\n' ' ')"
	LABEL="banc duel2412, mutants (écran de duel du verrou, LockDuelIntro)"
else
	DEFAUT="voleur avant trois renfort arrets off"
	LABEL="banc duel2412 (écran de duel du verrou, LockDuelIntro)"
fi
SCENARIOS="${*:-$DEFAUT}"
[ -f "$O/setup.luau" ] || { echo "$LABEL : mise en place d'a32 introuvable ($O) : 0 vérification(s), 1 échec(s)"; exit 1; }
if ! grep -q "LockDuelIntro = " "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, pas de Features.LockDuelIntro : 0 vérification(s), 0 échec(s)"
	exit 0
fi
FILES="shared client/Controllers/UI server/Services/TheftAlertService.luau server/Services/PvPService.luau server/Services/BatService.luau server/Services/StatsService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/WindowService.luau server/Services/CarryService.luau server/Services/SkillTreeService.luau server/Services/GlassThrowService.luau server/Services/LockTrapService.luau server/Services/PvP/BatRewind.luau client/Controllers/LockTrapController.luau client/Controllers/LockDuelController.luau client/Controllers/TheftAlertController.luau client/Controllers/BatController.luau client/Controllers/ShelfBoxController.luau"

sources() {
	(cd "$SRC" && find $FILES -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
sha() { tr -d '\r' < "$1" | sha256sum | cut -d' ' -f1; }

OUTDIR="$(mktemp -d)"
trap 'rm -rf "$OUTDIR"' EXIT
total_checks=0
total_fails=0
# Le module de Clément, copié tel quel (fins de ligne à part) : celui du jeu, et l'empreinte de sa remise du 24/12.
if [ "${MUTANTS:-}" != "1" ]; then
	JEU="$SRC/client/Controllers/UI/DuelBandes.luau"
	CLEMENT="$H/../../../clement/duel-v1/DuelBandes.luau"
	EMPREINTE="946cc5769b4b620cb7310a4e043c1c5abf8e7a82bab46be3d5eb5c6f5494c3cb"
	total_checks=$((total_checks + 2))
	if [ "$(sha "$JEU")" != "$(sha "$CLEMENT")" ]; then echo "  ÉCHEC UI/DuelBandes.luau différent de tools/clement/duel-v1/DuelBandes.luau"; total_fails=$((total_fails + 1)); fi
	if [ "$(sha "$JEU")" != "$EMPREINTE" ]; then echo "  ÉCHEC UI/DuelBandes.luau : empreinte différente de la remise du 24/12"; total_fails=$((total_fails + 1)); fi
fi
for name in $SCENARIOS; do
	OUT="$OUTDIR/run.$name.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		echo "SCENARIO = \"$name\""
		cat "$O/stubs.luau" "$O/ext29.luau" "$O/ext32.luau"
		cat "$O/../stub-anticheat.luau"
		sources
		cat "$O/setup.luau"
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^scénario .* : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ] && [ "${name#mut-}" != "$name" ] && printf '%s\n' "$out" | grep -q "ÉCHEC"; then
		line=", 1 échec(s)" # mutant déjà rouge, puis arrêté par ce qu'il casse
	fi
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | grep -vE "PRINT|WARN" | tail -25
		echo "scénario $name : arrêté avant la fin (erreur ci-dessus)"
		total_fails=$((total_fails + 1))
		continue
	fi
	if [ "${name#mut-}" != "$name" ]; then
		total_checks=$((total_checks + 1))
		if printf '%s' "$line" | grep -q ", 0 échec(s)$"; then
			echo "  ÉCHEC mutant $name : resté vert"
			total_fails=$((total_fails + 1))
		else
			echo "  mutant $name : rouge comme attendu ($(printf '%s\n' "$out" | grep "ÉCHEC" | head -1 | sed 's/.*ÉCHEC */casse vue : /'))"
		fi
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
echo "$LABEL : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))

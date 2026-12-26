#!/usr/bin/env bash
# Comme les bancs voisins (DEV = PROD, 11/12) : le faux Roblox d'a32 suppose les interrupteurs de main d'avant l'alignement ; le
# banc tourne sur une copie de src où le relevé tools/ironix/sortie-v1-candidate.changements.tsv est remis à main
# (sortie-lot1-banc/coupe.sh) ; chaque scénario pose ensuite lui-même les interrupteurs qu'il teste (tests.luau).
# Banc volverrou2512 (L-1051, Clément 25/12, Features.StealFirstCome) : verrou posé pendant une prise, plusieurs voleurs sur le même
# objet. Vrais PvPService, SkillTreeService, LockTrapService, GlassThrowService, BaseShieldService, WindowService, DisplayService,
# PlotService, CarryService, BatService et PvPController sur le faux Roblox d'a32. Bouchons : temps de jeu, tuto, bot, objets au sol,
# compteur de prises Quick Grab (le vrai est dans offresuncoup).
#   on           allumé, sans le mini-jeu du verrou (le cas le plus dur : le serveur sort les intrus au verrou) ;
#   piege        allumé, avec le mini-jeu du verrou (réglage du jeu) ;
#   off          coupé, sans mini-jeu ; offpiege : coupé, avec : la règle d'avant ;
#   mut-<nom>    un des passages ci-dessus avec une ligne du vrai code cassée : au moins un échec attendu.
#   bash run.sh [racine du dépôt] [scénarios…]      VERBOSE=1 : sortie complète
#   PVP_AVANT=<PvPService.luau d'avant> bash run.sh <racine> off offpiege : les mêmes attentes sur l'ancien code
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
SCENARIOS="${*:-on piege off offpiege mut-sorti mut-enferme mut-ordre mut-attente mut-perdu mut-quick mut-depense mut-perime mut-bouclier mut-mot mut-boucle mut-expire mut-delai mut-rappui mut-lache mut-boutonlache mut-redemande mut-coupe}"
LABEL="banc volverrou2512 (vol pendant un verrou, premier commencé premier servi)"
[ -f "$O/setup.luau" ] || { echo "$LABEL : mise en place d'a32 introuvable ($O) : 0 vérification(s), 1 échec(s)"; exit 1; }
if ! grep -q "StealFirstCome = " "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, pas de Features.StealFirstCome : 0 vérification(s), 0 échec(s)"
	exit 0
fi
FILES="shared $(if [ -d "$SRC/client/Controllers/UI" ]; then echo client/Controllers/UI; fi) server/Services/TheftAlertService.luau server/Services/PvPService.luau server/Services/PvP/ShopAttack.luau server/Services/PvP/RobRules.luau server/Services/SkillTreeService.luau server/Services/GlassThrowService.luau server/Services/LockTrapService.luau server/Services/BaseShieldService.luau server/Services/BatService.luau server/Services/StatsService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/WindowService.luau server/Services/CarryService.luau client/Controllers/PvPController.luau client/Controllers/TheftAlertController.luau client/Controllers/BatController.luau client/Controllers/ShelfBoxController.luau"

sources() {
	(cd "$SRC" && find $FILES -name '*.luau' | sort) | awk -v root="$SRC" -v avant="${PVP_AVANT:-}" '{ f = $0; p = root "/" f; if (avant != "" && f == "server/Services/PvPService.luau") p = avant; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}

OUTDIR="$(mktemp -d)"
trap 'rm -rf "$OUTDIR"' EXIT
total_checks=0
total_fails=0
for name in $SCENARIOS; do
	OUT="$OUTDIR/run.$name.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		echo "SCENARIO = \"$name\""
		cat "$O/stubs.luau" "$O/ext29.luau" "$O/ext32.luau" | sed 's/WalkSpeed = 16 }/WalkSpeed = 16, JumpHeight = 7.2, JumpPower = 50 }/' # personnage complet : CarryWeightPhysics les lit
		cat "$O/../stub-anticheat.luau"
		sources
		cat "$O/setup.luau"
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^scénario .* : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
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
			echo "  mutant $name : rouge comme attendu ($(printf '%s\n' "$out" | grep -E "ÉCHEC" | head -1 | sed -E 's/.*ÉCHEC[^A-Za-z0-9«]*/casse vue : /'))"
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

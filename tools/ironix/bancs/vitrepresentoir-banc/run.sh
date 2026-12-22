#!/usr/bin/env bash
# Comme les bancs voisins (DEV = PROD, 11/12) : le faux Roblox d'a32 suppose les interrupteurs de main d'avant l'alignement ; le
# banc tourne sur une copie de src où le relevé tools/ironix/sortie-v1-candidate.changements.tsv est remis à main
# (sortie-lot1-banc/coupe.sh) ; chaque scénario pose ensuite lui-même l'interrupteur qu'il teste (tests.luau).
# Banc vitrepresentoir (Cantin 21/12, réserve, lot vitre-presentoir) : vitre à casser avant de voler un objet exposé. Vrais
# DisplayGlassService, PvPService, WindowService, DisplayService, SkillTreeService, CarryService, PvPController et
# DisplayGlassController sur le faux Roblox d'a32.
# Les lignes des fichiers d'autres lots sont dans pose.patch : appliquées ici à une copie de src si l'arbre testé ne les a pas
# encore ; sur l'arbre posé, rien n'est appliqué.
#   on           le vol entier, vitre comprise (bulle du code) ;
#   modele       le modèle de Clément, étiré à l'objet, fissures, socle ;
#   off          interrupteur coupé, lignes posées : aucun effet ;
#   sanslignes   interrupteur allumé, lignes de pose.patch absentes : service inerte ;
#   mut-<nom>    « on » avec une ligne du vrai code cassée : au moins un échec attendu.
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
SCENARIOS="${*:-on modele off sanslignes mut-coup mut-prise mut-droit mut-echange mut-fermeture mut-tri mut-profil}"
LABEL="banc vitrepresentoir (vitre à casser sur un objet exposé)"
[ -f "$O/setup.luau" ] || { echo "$LABEL : mise en place d'a32 introuvable ($O) : 0 vérification(s), 1 échec(s)"; exit 1; }
if ! grep -q "DisplayGlass = " "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, pas de Features.DisplayGlass : 0 vérification(s), 0 échec(s)"
	exit 0
fi
FILES="shared $(if [ -d "$SRC/client/Controllers/UI" ]; then echo client/Controllers/UI; fi) server/Services/DisplayGlassService.luau client/Controllers/DisplayGlassController.luau server/Services/TheftAlertService.luau server/Services/PvPService.luau server/Services/PvP/ShopAttack.luau server/Services/PvP/RobRules.luau server/Services/SkillTreeService.luau server/Services/BatService.luau server/Services/StatsService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/WindowService.luau server/Services/CarryService.luau server/Services/ToolService.luau client/Controllers/PvPController.luau client/Controllers/ShopLockGateController.luau client/Controllers/TheftAlertController.luau client/Controllers/BatController.luau client/Controllers/ShelfBoxController.luau"

OUTDIR="$(mktemp -d)"
trap 'rm -rf "${OUTDIR:?}"' EXIT
# Copie de src en LF, avec les lignes de pose.patch (sauf si l'arbre les a déjà).
mkdir -p "$OUTDIR/pose"
cp -r "$SRC" "$OUTDIR/pose/src"
if ! grep -q "function PvPService.StealBlocked" "$SRC/server/Services/PvPService.luau"; then
	(cd "$OUTDIR/pose" && tr -d '\r' < "$H/pose.patch" > pose.diff && grep '^+++ b/' pose.diff | sed 's#^+++ b/##' | xargs sed -i 's/\r$//' && patch -s -p1 < pose.diff) \
		|| { echo "$LABEL : INCOMPLET, pose.patch ne s'applique plus : 0 vérification(s), 1 échec(s)"; exit 1; }
fi

sources() {
	(cd "$FROM" && find $FILES -name '*.luau' | sort) | awk -v root="$FROM" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}

total_checks=0
total_fails=0
for name in $SCENARIOS; do
	OUT="$OUTDIR/run.$name.luau"
	FROM="$OUTDIR/pose/src"
	if [ "$name" = "sanslignes" ]; then
		FROM="$SRC"
		if grep -q "function PvPService.StealBlocked" "$SRC/server/Services/PvPService.luau"; then echo "  sanslignes : lignes posées dans cet arbre, passe sans objet"; continue; fi
	fi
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
	# Un mutant peut couper court au scénario : déjà rouge sur un contrôle, il est attrapé.
	if [ -z "$line" ] && [ "${name#mut-}" != "$name" ] && printf '%s\n' "$out" | grep -q "^  ÉCHEC "; then line="scénario $name : 1 vérification(s), 1 échec(s)"; fi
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

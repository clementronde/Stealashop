#!/usr/bin/env bash
# Banc colline (Cantin 21/12, « Roi de la colline ») : Features.HillEvent. Vrais HillService, EventService, BatService, CarryService,
# DisplayService, UnboxService, Prize/Grant et HillController sur le faux Roblox d'a32 ; bouchons : nuit, tuto, vigiles, boutique
# Robux, potions, tapis, télémétrie. Tant que le format n'est pas dans Config/LiveEvents, le banc y pose format.luau et
# pastille.luau (les lignes exactes proposées au chef code).
#   on           interrupteur allumé : 1, 2 et 6 joueurs ;
#   off          Features du fichier : ni format, ni service ;
#   mut-<nom>    « on » avec une ligne du vrai code cassée : au moins un échec attendu.
#   bash run.sh [racine du dépôt] [scénarios…]      VERBOSE=1 : sortie complète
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
SCENARIOS="${*:-on off mut-du mut-manche mut-arret mut-conteste mut-egalite mut-seul mut-bouclier mut-plein mut-reste mut-double mut-hub}"
LABEL="banc colline (Roi de la colline)"
[ -f "$O/setup.luau" ] || { echo "$LABEL : mise en place d'a32 introuvable ($O) : 0 vérification(s), 1 échec(s)"; exit 1; }
if ! grep -q "HillEvent = " "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, pas de Features.HillEvent : 0 vérification(s), 0 échec(s)"
	exit 0
fi
FILES="shared client/Controllers/UI server/Services/Prize server/Services/PvP server/Services/HillService.luau server/Services/EventService.luau server/Services/UnboxService.luau server/Services/TheftAlertService.luau server/Services/PvPService.luau server/Services/BatService.luau server/Services/StatsService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/WindowService.luau server/Services/CarryService.luau client/Controllers/HillController.luau client/Controllers/TheftAlertController.luau client/Controllers/BatController.luau client/Controllers/ShelfBoxController.luau"

sources() {
	(cd "$SRC" && find $FILES -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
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
		# os.date (journal d'EventService) manque au faux os d'a32.
		sed 's/^\t\tos = {\r\{0,1\}$/\t\tos = { date = os.date,/' "$O/stubs.luau"
		cat "$O/ext29.luau" "$O/ext32.luau"
		cat "$O/../stub-anticheat.luau"
		sources
		for f in format pastille; do printf 'POSE_%s = [==========[\n' "$f"; tr -d '\r' < "$H/$f.luau"; printf ']==========]\n'; done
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
		printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|MESURE" || true
	fi
	c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $name : $c contrôles, $f raté(s)"
	total_checks=$((total_checks + c))
	total_fails=$((total_fails + f))
done
echo "$LABEL : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))

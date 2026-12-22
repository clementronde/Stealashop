#!/usr/bin/env bash
# Comme les bancs voisins (DEV = PROD, 11/12) : le faux Roblox d'a32 suppose les interrupteurs de main d'avant l'alignement ; le
# banc tourne sur une copie de src où le relevé tools/ironix/sortie-v1-candidate.changements.tsv est remis à main
# (sortie-lot1-banc/coupe.sh) ; chaque scénario pose ensuite lui-même les interrupteurs qu'il teste (tests.luau).
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc longlock (14/12, L-901 : Long Lock ×2 sur le verrou, Features.LongLockFactor ; plus de trou, Features.LockNoGap) :
# vrais SkillTreeService, PvPService, WindowService, PlotService… sur le faux Roblox d'a32 (a37-banc/autres-bancs/a32-banc),
# TelemetryService en bouchon.
#   on          allumés (LockPlusFive coupé) : durée × 2 avec le gamepass FastOpen (30 → 60, 45 → 90, 60 → 120 s, VIP
#               30 + 10 → 80 s), 30 s sans ; verrou relançable dès sa fin, à la main seulement (invite, ou bouton au sol
#               par un personnage qui bouge ; immobile sur le bouton : rien) ; texte de l invite « Lock (60s) » ;
#   plus5       allumés avec LockPlusFive : 35 → 70, 40 → 80 s avec le gamepass, 35 s sans ;
#   off         coupés : gamepass sans effet sur le verrou (30, 45 s), trou de 30 s après la fin, bouton au sol comme avant ;
#   verrouoff   allumés, Features.ShopLock = false : LockShop ignoré, gamepass ou non.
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
SCENARIOS="${*:-on plus5 off verrouoff}"
LABEL="banc longlock (Long Lock ×2, verrou sans trou)"
[ -f "$O/setup.luau" ] || { echo "$LABEL : mise en place d'a32 introuvable ($O) : 0 vérification(s), 1 échec(s)"; exit 1; }
if ! grep -q "LongLockFactor = " "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, pas de Features.LongLockFactor : 0 vérification(s), 0 échec(s)"
	exit 0
fi
FILES="shared $(if [ -d "$SRC/client/Controllers/UI" ]; then echo client/Controllers/UI; fi) server/Services/TheftAlertService.luau server/Services/PvPService.luau server/Services/BatService.luau server/Services/StatsService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/WindowService.luau server/Services/CarryService.luau server/Services/SkillTreeService.luau client/Controllers/TheftAlertController.luau client/Controllers/BatController.luau client/Controllers/ShelfBoxController.luau client/Controllers/ShopLockController.luau"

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
		cat "$O/stubs.luau" "$O/ext29.luau" "$O/ext32.luau"
		cat "$O/../stub-anticheat.luau"
		sources
		cat "$O/setup.luau"
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	# 22/12 : LockShopServerRange coupé (audit 15/12, 9e752d85 : verrou seulement près de sa porte ; ici, personne n'a de corps devant
	# la boutique). Allumé : lockshoprange-banc.
	perl -0pi -e 's/^(\tLockShopServerRange(?:Dev)?) = true,/$1 = false,/mg' "$OUT"
	[ "$(grep -cE "^	LockShopServerRange(Dev)? = false," "$OUT")" = 2 ] || { echo "$LABEL : LockShopServerRange pas coupé : 0 vérification(s), 1 échec(s)"; exit 1; }
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^scénario .* : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "scénario $name : arrêté avant la fin (erreur ci-dessus)"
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
echo "$LABEL : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))

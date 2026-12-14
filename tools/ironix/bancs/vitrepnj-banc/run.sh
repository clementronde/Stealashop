#!/usr/bin/env bash
# Comme les bancs voisins (DEV = PROD, 11/12) : le harnais d'a599 suppose les interrupteurs de main d'avant l'alignement ; le
# banc tourne sur une copie de src où le relevé de sortie est remis à main (sortie-lot1-banc/coupe.sh) ; chaque scénario pose
# ensuite lui-même les interrupteurs qu'il teste (pre.luau).
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc vitrepnj (Cantin et Clément, 14/12 : « on va faire le même système que dans les magasins PVP ») : la vitrine d'un
# magasin PNJ se refait seule 10 s après la casse, sans rideau (Features.NpcWindowRegen, Shared/NpcWindowRegen,
# StoreHeistService.Regen, Guard/ShutterPass). Vrais StoreHeistService, WindowService, GuardService et Guard/ShutterPass sur
# le harnais d'a599 (assemble.sh). Scénarios : voir tests.luau (allume, coince, pur ; coupe = la règle d'avant).
# « SAUTÉ » sans Shared/NpcWindowRegen (arbre d'avant).
#   bash run.sh [racine du dépôt] [scénarios…]   VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
NOTES="${NOTES_BANCS:-}"
if [ -z "$NOTES" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"; command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && NOTES="$d"; done
fi
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
shift || true
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
SCENARIOS="${*:-pur allume coince coupe}"
if ! [ -f "$SRC/shared/NpcWindowRegen.luau" ] 2>/dev/null; then
	echo "banc vitrepnj : SAUTÉ, arbre d avant NpcWindowRegen (0 vérification(s), 0 échec(s))"
	exit 0
fi
[ -f "$NOTES/a599-banc/range599.luau" ] || { echo "banc vitrepnj : harnais d'a599 introuvable ($NOTES) : 0 vérification(s), 1 échec(s)"; exit 1; }
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
total_checks=0
total_fails=0
for name in $SCENARIOS; do
	OUT="$TMP/run.$name.luau"
	bash "$H/assemble.sh" "$SRC" "$H/tests.luau" "$name" "$NOTES" > "$OUT"
	pattern="^(scénario .* : )?[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$"
	if grep -q "ShelfOpen = true" "$SRC/shared/Config/Features.luau" 2>/dev/null; then
		out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	else
		out=$(bash "$NOTES/a172-banc/corrige.sh" a168 bash -c '"$HOME/.rokit/bin/luau.exe" "$1"' _ "$(cygpath -w "$OUT")" 2>&1)
	fi
	line=$(printf '%s\n' "$out" | grep -E "$pattern" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "scénario $name : arrêté avant la fin (erreur ci-dessus)"
		total_fails=$((total_fails + 1))
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then
		printf '%s\n' "$out"
	else
		printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|échoue|ÉCHOUÉ|^  mesure" || true
	fi
	c=$(printf '%s' "$line" | grep -oE "[0-9]+ vérification" | grep -oE "[0-9]+")
	f=$(printf '%s' "$line" | grep -oE "[0-9]+ échec" | grep -oE "[0-9]+")
	echo "  $name : $c contrôles, $f raté(s)"
	total_checks=$((total_checks + c))
	total_fails=$((total_fails + f))
done
echo "banc vitrepnj (vitrine PNJ refaite en 10 s, sans rideau) : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))

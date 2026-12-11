#!/usr/bin/env bash
# devprod (11/12, DEV = PROD, Cantin) : ce banc suppose les interrupteurs de main d'avant l'alignement ; il tourne sur une copie de src où le relevé tools/ironix/sortie-v1-candidate.changements.tsv est remis à main (sortie-lot1-banc/coupe.sh) ; arbre sans relevé : tel quel.
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
# Banc hors Studio de L-723 / T-680 (10/12) : lampe à thème du vigile (Guard/Flashlight), sur le harnais d l616 (scénario « lampe »
# pour les interrupteurs ; le scénario de ce banc est posé dans SCN_THEME).
#   bash run.sh [racine du dépôt] [scénarios…]   scénarios : gardee sanshp sanslampe
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; shift || true
SRC="$ROOT/src"
L616="${L616_BANC:-C:/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3/l616-banc}"
LUAU="$HOME/.rokit/bin/luau.exe"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
T=0; F=0
for name in ${*:-gardee sanshp sanslampe}; do
	bash "$L616/assemble.sh" "$SRC" "$H/tests.lampe-theme.luau" lampe > "$TMP/a.luau"
	{ echo "SCN_THEME = \"$name\""; cat "$TMP/a.luau"; } > "$TMP/run.$name.luau"
	out=$("$LUAU" "$(cygpath -w "$TMP/run.$name.luau")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -20; echo "scénario $name : arrêté avant la fin"; F=$((F+1)); continue; fi
	printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|^  mesure" || true
	c=$(printf '%s' "$line" | grep -oE "^[0-9]+"); f=$(printf '%s' "$line" | grep -oE "[0-9]+ échec" | grep -oE "[0-9]+")
	echo "  $name : $c contrôles, $f raté(s)"; T=$((T+c)); F=$((F+f))
done
echo "banc lampe à thème (L-723) : $T vérification(s), $F échec(s)"
exit $((F > 0))

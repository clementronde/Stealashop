#!/usr/bin/env bash
# Banc cachettejour (23/12) : se cacher du vigile de jour avec TOUS les interrupteurs d'aujourd'hui. Le banc l616 joue ces règles
# (L-616) avec les anciennes portées et l'ancienne fermeture ; ici, lampe de la zone 3 (13,33 studs, L-941, Cantin 16/12), vitrine
# refaite en 10 s sans rideau (NpcWindowRegen, 14/12), course et recherche du vigile (Cantin 08/12). Harnais du banc zonelight, sans
# sortie-lot1-banc/coupe.sh : les interrupteurs du fichier (seul le répit d'après film est coupé par prezone.luau).
#   mur         corps entier caché : pas vu ; à découvert : « ! » ; comptoir bas (torse visible) : vu
#   ouvrir      colis ouvert sous sa lampe : refusé avec le message
#   ouvrirloin  même vigile, tourné vers lui à 17 studs (portée 13,33) : ouverture permise
#   cachette    caché derrière lui 40 s, chrono fini et vitrine refaite : ni poursuivi, ni sorti de force ; il sort libre
#   recherche   vu puis caché : il vient chercher, ne le trouve pas, reprend sa ronde sans l'attraper
# Attentes en littéraux.   bash run.sh [racine du dépôt] [scénarios…]   VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"
shift || true
SRC="$ROOT/src"
NOTES="${NOTES_BANCS:-}"
if [ -z "$NOTES" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"; command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && NOTES="$d"; done
fi
export NOTES
LABEL="banc cachettejour (se cacher du vigile, règles d'aujourd'hui)"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
total=0; failed=0
for name in ${*:-mur ouvrir ouvrirloin cachette recherche}; do
	bash "$H/../zonelight-banc/assemble.sh" "$SRC" "$H/tests.luau" "$name" > "$TMP/$name.luau"
	# Contrôle d'en-tête du harnais : valeur de l'économie d'avant (10) ; table 2 d'aujourd'hui, 60 (Config/Economy).
	sed -i 's|Zone1SpeedRequired == 10, "0 Config/Chase : Zone1SpeedRequired 10"|Zone1SpeedRequired == 60, "0 Config/Chase : Zone1SpeedRequired 60"|' "$TMP/$name.luau"
	out=$("$HOME/.rokit/bin/luau.exe" "$(cygpath -w "$TMP/$name.luau")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -25; echo "scénario $name : arrêté avant la fin (erreur ci-dessus)"; failed=$((failed + 1)); continue; fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|^  mesure" || true; fi
	c="${line%% *}"; f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $name : $c contrôles, $f raté(s)"
	total=$((total + c)); failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

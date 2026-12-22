#!/usr/bin/env bash
# Banc vitres889 (13/12, lot VITRES : L-889 et L-869 de Clément).
#   barre   (L-889, Features.WindowHPOnGlass) : une seule barre de PV de vitre, posée sur la vitre au point visé puis au
#           point d'impact, taille en pixels et opacité selon la distance (8 / 14 / 20 studs), cachée au-delà avec un fondu,
#           première vitre du tuto jusqu'à 26 studs, attribut AimLiftPx du billboard, écart d'impact sous 12 px ignoré,
#           fissures Cracks_* aux seuils ; tout rendu au modèle quand elle n'est plus suivie. Vrais WindowController et
#           shared/ sur le faux Roblox du banc a300 (lu en place dans les notes des bancs).
#   reflets (L-869, Features.WindowGlintsHide) : Decal FX_WindowGlints caché avec la vitre creusée (ShatterController) et
#           à la casse (WindowService), valeur d'avant rendue. Vrais WindowService, WindowController, ShatterController
#           sur le faux Roblox et le monde du banc a16 (copie a44, dans le dépôt), comme le banc refusedhit.
# Chaque partie : passe allumée (on : fichiers tels quels, hors DEV ; allumé partout le 17/12, f0cd3ef2) et passe coupée (off : X
# et XDev à false, comme avant).
# Attentes en littéraux (ligne de liaison L-889 / UI-022 v4). Arbre d'avant L-889 : rouge (interrupteurs absents).
#   bash run.sh [racine du dépôt]     VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NOTES="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"
STUBS300="$NOTES/a300-banc/stubs.luau"
A16="$H/../notes/a44-banc/autres-bancs/a16-banc"
LABEL="banc vitres889 (barre de PV sur la vitre L-889, reflets L-869)"
for f in "$STUBS300" "$A16/stubs.luau" "$A16/tests.luau" "$A16/../../ext-carve.luau"; do
	[ -f "$f" ] || { echo "$LABEL : fichier absent $f : 0 vérification(s), 1 échec(s)"; exit 1; }
done
sources() {
	(cd "$SRC" && find $1 -name '*.luau' 2>/dev/null | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
total_checks=0
total_fails=0
run_one() { # nom, fichier
	local name="$1" OUT="$2" out line c f
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "([0-9]+) vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "  $name : arrêté avant la fin (erreur ci-dessus)"
		total_fails=$((total_fails + 1))
		return
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; fi
	c=$(printf '%s' "$line" | grep -oE '[0-9]+ vérification' | grep -oE '[0-9]+')
	f=$(printf '%s' "$line" | grep -oE '[0-9]+ échec' | grep -oE '[0-9]+')
	echo "  $name : $c contrôles, $f raté(s)"
	total_checks=$((total_checks + c))
	total_fails=$((total_fails + f))
}
for MODE in on off; do
	OUT="$TMP/barre-$MODE.luau"
	{
		echo "BARRE_MODE = \"$MODE\""
		cat "$STUBS300"
		sources "shared client/Controllers/WindowController.luau"
		tr -d '\r' < "$H/barre.luau"
	} > "$OUT"
	run_one "barre $MODE" "$OUT"
done
for MODE in on off; do
	OUT="$TMP/reflets-$MODE.luau"
	{
		echo "REFLETS_MODE = \"$MODE\""
		cat "$A16/stubs.luau"
		cat "$A16/../../ext-carve.luau"
		sources "shared server/Services/WindowService.luau client/Controllers/WindowController.luau client/Controllers/ShatterController.luau"
		cat <<'EOF'
do
	local src = SOURCES["shared/Config/Features.luau"]
	assert(src and string.find(src, "\tWindowGlintsHide = true,\n", 1, true), "Features : WindowGlintsHide pas allumé en PROD")
	if REFLETS_MODE ~= "on" then
		local out, count = string.gsub(src, "\tWindowGlintsHide(D?e?v?) = true,\n", "\tWindowGlintsHide%1 = false,\n")
		assert(count == 2, "WindowGlintsHide et WindowGlintsHideDev à couper")
		SOURCES["shared/Config/Features.luau"] = out
	end
end
EOF
		tr -d '\r' < "$A16/tests.luau" | awk '/^-+ démarrage$/ { exit } { print }'
		tr -d '\r' < "$H/reflets.luau"
	} > "$OUT"
	run_one "reflets $MODE" "$OUT"
done
echo "$LABEL : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))

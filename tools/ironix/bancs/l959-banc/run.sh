#!/usr/bin/env bash
# Banc l959 (18/12, liaison L-959, Clément : chevrons du retour vers SA boutique après un vol identifié ;
# Features.StealReturnChevrons / …Dev). Faux Roblox du banc a465 (fake.luau des notes de bancs, lu sur place), vrais
# Config/*, Shared/*, TensionController, Tension/Path, Tension/Trip, UI/HudMask ; SafeZone, StoreZone et ShopInside
# remplacés par des volumes simples écrits dans le banc (attendus en littéraux).
#   trip   Controllers/Tension/Trip seul : classement, fin du portage, prolongement, cible
#   on     interrupteur allumé, tuto fini : ramassage hors vol (rien), vol PNJ (porte, prolongé jusqu'au seuil, durée,
#          sortie de la zone safe, capture, mort), vol PvP (porte puis DepositZone, arrêt au dépôt), pendant le tuto (rien)
#   off    passe coupée (StealReturnChevrons et …Dev à false) : vol PNJ hors tuto, aucun chevron (comme avant)
#   bash run.sh [racine du dépôt] [scénarios…]   VERBOSE=1 : lignes ok ; L959_SRC=<dossier src> : autre arbre (mutant)
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
shift || true
SRC="${L959_SRC:-$ROOT/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc l959 (chevrons du retour, L-959)"
NOTES="${NOTES_BANCS:-}"
if [ -z "$NOTES" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && NOTES="$d"; done
fi
FAKE="$NOTES/a465-banc/fake.luau"
if [ ! -f "$FAKE" ]; then echo "$LABEL : faux Roblox d'a465 introuvable ($FAKE) : 0 vérification(s), 1 échec(s)"; exit 1; fi
for f in client/Controllers/TensionController.luau client/Controllers/Tension/Trip.luau; do
	if [ ! -f "$SRC/$f" ]; then echo "$LABEL : $f absent : 0 vérification(s), 1 échec(s)"; exit 1; fi
done
SCENARIOS="${*:-trip on off}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
(cd "$SRC" && find shared -name '*.luau' | sort; ls client/Controllers/TensionController.luau client/Controllers/Tension/Path.luau client/Controllers/Tension/Trip.luau client/Controllers/UI/HudMask.luau) |
	awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }' > "$TMP/sources"
run() {
	local W="$1"
	if command -v cygpath >/dev/null 2>&1; then W="$(cygpath -w "$1")"; fi
	"$LUAU" "$W" 2>&1
}
total=0
failed=0
for name in $SCENARIOS; do
	OUT="$TMP/run.$name.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		echo "MODE = \"$name\""
		echo "STUDIO = true"
		echo "SOURCES = {}"
		cat "$TMP/sources"
		tr -d '\r' < "$FAKE"
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	out="$(run "$OUT")"
	line="$(printf '%s\n' "$out" | grep -E 'vérification\(s\), [0-9]+ échec' | tail -1)"
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -20
		echo "  $name : arrêté avant la fin"
		failed=$((failed + 1))
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E 'ÉCHEC|ERREUR' || true; fi
	c=$(printf '%s' "$line" | sed -E 's/.* ([0-9]+) vérification.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $name : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
[ "$failed" -eq 0 ] && [ "$total" -gt 0 ]

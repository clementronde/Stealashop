#!/usr/bin/env bash
# Banc hors Studio « inventaire plein : pas d'ouverture » (audit 13/12 n° 10 ; Features.UnboxFullInventoryGuard /
# UnboxFullInventoryGuardDev ; StoreHeistService.FullGuard, onOpenShelfBox). Vrais WindowService, StoreHeistService et
# CarryService sur le faux Roblox du banc a202 (copie a30 d'a66, head d'a103 copie a114) ; faux DisplayService dont
# HasInventoryRoom est piloté par le banc (FULL_INVENTORY). Un rayon de magasin PNJ (cinématique) et un rayon d'événement
# (AddEventShelf, comme le camion, le fourgon et la Fortune Tower : ouverture d'avant).
#   on      UnboxFullInventoryGuard = true : inventaire plein, aucune ouverture ni cinématique, colis resté sur le rayon,
#           un seul message pour le début et la fin du maintien ; place faite : l'ouverture part
#   dev     fichier tel quel, jeu DEV simulé (ProductIds.IsDev vrai) : UnboxFullInventoryGuardDev allume la garde
#   coupe   fichier tel quel (PROD : UnboxFullInventoryGuard = false, hors DEV) : l'ouverture part comme avant, sans message
# Interrupteurs posés par le banc (pre.luau) : pas d'enveloppe sortie-lot1-banc/coupe.sh.
# Arbre sans UnboxFullInventoryGuard (base) : « on » et « dev » rougissent (défaut reproduit).
# Entrée du lanceur à ajouter par le chef :  "fullguard:$REPO/tools/ironix/bancs/fullguard-banc/run.sh:$REPO"
#   bash run.sh [racine du dépôt] [scénarios…]   VERBOSE=1 : sortie complète ; NOTES=<dossier> pour forcer les notes
set -u
H="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
N="$NOTES"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
shift || true
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc fullguard (inventaire plein, pas d'ouverture : UnboxFullInventoryGuard)"
SCENARIOS="${*:-on dev coupe}"
sources() {
	(cd "$SRC" && find $1 -name '*.luau' 2>/dev/null | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
total_checks=0
total_fails=0
A202="$N/a202-banc"
BASE202="$N/a66-banc/autres-bancs/a30-banc"
HEAD202="$N/a114-banc/autres-bancs/a103-banc/head.luau"
A134="$N/a134-banc"
SERVER_FILES="shared server/Services/BatService.luau server/Services/CarryService.luau server/Services/GuardService.luau server/Services/StoreHeistService.luau server/Services/WindowService.luau server/Services/ToolService.luau server/Services/StatsService.luau server/Services/TruckEventService.luau client/Controllers/BatController.luau client/Controllers/HitController.luau client/Controllers/TruckController.luau"
for name in $SCENARIOS; do
	OUT="$TMP/run.$name.luau"
	case "$name" in
	on | dev | coupe) ;;
	*)
		echo "scénario inconnu : $name"
		total_fails=$((total_fails + 1))
		continue
		;;
	esac
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		echo "FULL_MODE = \"$name\""
		cat "$BASE202/stubs.luau"
		cat "$BASE202/../stub-anticheat.luau"
		sources "$SERVER_FILES"
		cat "$A134/levier-force.luau"
		cat "$A134/coups-en-rafale.luau"
		cat "$A202/pre.luau"
		tr -d '\r' < "$H/pre.luau"
		cat "$BASE202/setup.luau"
		cat "$HEAD202"
		cat "$A202/head.luau"
		cat "$N/a453-banc/harnais/head453.luau" # OpenShelfBox avec étapes Begin / End (a265)
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	sed -E -i -f "$N/f56-banc/patches/a202.sed" "$OUT"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "([0-9]+) vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "scénario $name : arrêté avant la fin (erreur ci-dessus)"
		total_fails=$((total_fails + 1))
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|absent" || true; fi
	c=$(printf '%s' "$line" | grep -oE '[0-9]+ vérification' | grep -oE '[0-9]+')
	f=$(printf '%s' "$line" | grep -oE '[0-9]+ échec' | grep -oE '[0-9]+')
	echo "  $name : $c contrôles, $f raté(s)"
	total_checks=$((total_checks + c))
	total_fails=$((total_fails + f))
done
echo "$LABEL : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))

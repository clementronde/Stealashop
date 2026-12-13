#!/usr/bin/env bash
# Banc evdecisions (décisions de Cantin du 13/12 sur les événements, docs/claude/notes/2026-12-13_decisions-cantin.md) :
#   admin    n° 9 : Night et Day retirés de l'admin en ligne (Features.AdminEventCleanup / Dev ; Config/Admin.OnlineEvents) ;
#            vrais AdminService et Config/Admin sur le faux Roblox du banc a98 (notes/a98-banc/harness.luau, lu sur place).
#   luckrush n° 10 : l'événement LUCK ×3 retrouve son effet sur les colis des magasins PNJ (Features.LuckRushEffect / Dev ;
#            Config/ShelfOpen.Reveal.EventLuck) ; vrais EventService, Config/LiveEvents, Config/ShelfOpen, Shared/OpenLuck, et
#            les expressions de la part Event extraites du texte de StoreHeistService (startReveal, startOpening).
#   fourgon  n° 11 : texte du départ du fourgon blindé qui attend (Features.AdminEventCleanup / Dev ; Config/ArmoredVan,
#            ArmoredVanService.step) ; vrai ArmoredVanService sur le faux monde du banc fourgonannonce (copié dans fourgon.luau).
# Chaque partie joue une passe coupée (comme avant, le défaut) et une passe allumée ; attentes en littéraux.
#   bash run.sh [racine du dépôt] [parties…]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
shift || true
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc evdecisions"
PARTS="${*:-admin luckrush fourgon}"
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT

# Fichier de src en chaîne Luau SOURCES["<chemin>"] (sans \r).
sources() {
	printf '%s\n' "$@" | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}

build_admin() {
	local files="shared/ItemWeight.luau server/Services/AdminService.luau shared/AdminLists.luau shared/Format.luau shared/Types/Profile.luau shared/Net/Definitions.luau shared/Net/Validate.luau"
	for m in Admin Balance Cosmetics DeepFreeze Features Items LiveEvents Boosts Weight Tools Disguise Monetization Mutations Potions Rarities SkillTree Unbox Upgrades Zones; do
		files="$files shared/Config/$m.luau"
	done
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	sources $files
	tr -d '\r' < "$H/../notes/a98-banc/harness.luau"
	tr -d '\r' < "$H/admin.luau"
}

build_luckrush() {
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	sources server/Services/EventService.luau server/Services/StoreHeistService.luau shared/OpenLuck.luau \
		shared/Config/DeepFreeze.luau shared/Config/Features.luau shared/Config/LiveEvents.luau shared/Config/ShelfOpen.luau \
		shared/ChanceDetails.luau
	tr -d '\r' < "$H/luckrush.luau"
}

build_fourgon() {
	local pair
	for pair in AV_SOURCE:server/Services/ArmoredVanService.luau AVCFG_SOURCE:shared/Config/ArmoredVan.luau FREEZE_SOURCE:shared/Config/DeepFreeze.luau; do
		printf 'local %s = [==========[\n' "${pair%%:*}"
		tr -d '\r' < "$SRC/${pair#*:}"
		printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/fourgon.luau"
}

checks=0
fails=0
for part in $PARTS; do
	OUT="$T/$part.luau"
	"build_$part" > "$OUT"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^partie $part : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "partie $part : arrêtée avant la fin (erreur ci-dessus)"
		fails=$((fails + 1))
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; fi
	echo "$line"
	c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	checks=$((checks + c))
	fails=$((fails + f))
done
echo "$NAME : $checks vérification(s), $fails échec(s)"
[ "$fails" -eq 0 ]

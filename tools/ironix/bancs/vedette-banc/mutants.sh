#!/usr/bin/env bash
# Mutants du banc vedette : un défaut par règle, sur une copie de src ; chacun doit rendre le banc rouge. Deux à la fois.
#   bash mutants.sh [racine du dépôt] [n° du mutant…]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(cd "$H/../../../.." && pwd)}"
shift || true
ONLY=" $* "
F=server/Services/FeaturedStoreService.luau C=shared/Config/FeaturedStore.luau
# scénario ; nom ; fichier ; texte exact ; remplacement
MUTANTS=(
	"off;interrupteur ignoré;$F;or not LiveFeatures.On(\"FeaturedStore\") then;then"
	"on;serveur vide pas testé;$F;#players == 0 or ;"
	"on;zone du joueur le plus avancé;$F;local first, reach = 1, reaches[1];local first, reach = 1, reaches[#reaches]"
	"on;force du panneau ignorée;$F;damage ~= \"Green\" or speed ~= \"Green\";speed ~= \"Green\""
	"on;vitesse du panneau ignorée;$F;damage ~= \"Green\" or speed ~= \"Green\";damage ~= \"Green\""
	"on;deux fois le même magasin;$F;			and store.Id ~= lastStoreId;"
	"on;magasin ouvert choisi;$F;store.Open or ;"
	"on;rideau en attente choisi;$F;store.ShutterPending or ;"
	"on;remplissage reporté choisi;$F;store.RefillPending or ;"
	"on;ouverture en cours choisie;$F; or shelves.IsBusy(store);"
	"on;colis baissés;$F;current.Order < rarity.Order;current.Order ~= rarity.Order"
	"on;colis déjà bons refaits;$F;current.Order < rarity.Order;current.Order <= rarity.Order"
	"on;deux raretés au-dessus;$F;local above = list[index + 1];local above = list[index + 2] or list[index + 1]"
	"on;au-dessus de la plus basse;$F;if sum >= total / 2 then;if sum > 0 then"
	"on;trois colis;$C;Boxes = 2,;Boxes = 3,"
	"on;Luck du serveur changée;$F;	lastStoreId = store.Id;	workspace:SetAttribute(\"ServerLuck\", 2) lastStoreId = store.Id"
	"on;à chaque phase;$F;previous == \"Night\" and phase ~= \"Night\";phase ~= \"Night\""
	"on;nombre par zone ignoré;$F;Settings.BoxesByZone[zone] or Settings.Boxes;Settings.Boxes"
	"on;jamais la médiane;$F;	medianTurn = not medianTurn;	medianTurn = false"
	"on;toujours la médiane;$F;	medianTurn = not medianTurn;	medianTurn = true"
	"on;alternance sans grand écart;$C;MedianGap = 2,;MedianGap = 1,"
	"on;le plus avancé au lieu de la médiane;$F;reaches[#reaches // 2 + 1];reaches[#reaches]"
	"on;pas d'annonce;$F;	announce(store, rarity, count);"
)
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
one() {
	local n="$1" scenario name file from to
	IFS=';' read -r scenario name file from to <<<"${MUTANTS[$n]}"
	mkdir -p "$TMP/$n"
	cp -r "$ROOT/src" "$TMP/$n/src"
	FROM="$from" TO="$to" perl -0777 -i -pe 'BEGIN { $f = $ENV{FROM}; $t = $ENV{TO}; } $n = () = /\Q$f\E/g; s/\Q$f\E/$t/ if $n; END { exit($n ? 0 : 3) }' "$TMP/$n/src/$file" || { echo "INAPPLICABLE $n $name"; return; }
	if VEDETTE_SCENARIOS="$scenario" bash "$H/run.sh" "$TMP/$n" > "$TMP/$n.log" 2>&1; then echo "SURVIVANT $n $name"; else echo "rouge $n $name : $(grep -m1 -E 'ÉCHEC|ERREUR|rror' "$TMP/$n.log" | cut -c1-120)"; fi
	rm -rf "${TMP:?}/$n"
}
total=0
for n in "${!MUTANTS[@]}"; do
	[ "$ONLY" = "  " ] || case "$ONLY" in *" $n "*) ;; *) continue ;; esac
	one "$n" &
	total=$((total + 1))
	[ $((total % 2)) -eq 0 ] && wait
done | tee "$TMP/tout"
wait
echo "mutants vedette : $(grep -c '^rouge' "$TMP/tout") rouge(s), $(grep -cv '^rouge' "$TMP/tout") survivant(s) ou inapplicable(s)"
! grep -qv '^rouge' "$TMP/tout"

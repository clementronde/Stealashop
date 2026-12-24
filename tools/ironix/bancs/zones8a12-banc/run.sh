#!/usr/bin/env bash
# Banc zones8a12 (Cantin 22/12 ; notes 2026-12-21_plan_zones_7_a_12.md et 2026-12-22_calage_zones_7_a_12.md) : zones 8 à 12, éteintes
# puis allumées l'une après l'autre (Features.Zone7 à Zone12) : catalogue, revenus, chances (tirage contre cotes montrées), panneaux,
# tapis, trails, Index, colis de zone ; aucune table rangée par zone lue hors de ses bornes ; objet d'une zone refermée gardé.
# Vrais modules de src/shared, vrai MachineVariantService, fonctions extraites de DataService, CarryService, CarryController et Reveal/Unbox. Attendus en littéraux, d'après la note.
#   bash run.sh [racine du dépôt]   VERBOSE=1 ; MUTATION=<nom> (mutants.sh ; sur la copie assemblée, jamais dans le dépôt)
# base.sh [révision] : éteint, tout Config comparé à une révision d'avant (à la demande, pas dans la suite).
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc zones8a12"
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
cp -r "$ROOT/src" "$T/src"; SRC="$T/src"
FIN=""
if [ -n "${MUTATION:-}" ]; then
	C=shared/Config
	case "$MUTATION" in
		trou) f=$C/Rarities.luau; a='if ZONE_ODDS[zone - 1] == nil or not on then'; b='if not on then' ;;
		dev) f=$C/Rarities.luau; a='FEATURES[name .. "Dev"] == true and PRODUCT_IDS.IsDev == true'; b='FEATURES[name .. "Dev"] == true' ;;
		divin) f=$C/Rarities.luau; a='if zone == 12 then "Divine" else "Secret"'; b='"Secret"' ;;
		colis) f=shared/BoxModel.luau; a='	[10] = { "Epic", "Legendary", "Mythic", "Secret" },'; b='' ;;
		secret) f=shared/BoxModel.luau; a='	[11] = { "Epic", "Legendary", "Mythic", "Secret" },'; b='	[11] = { "Epic", "Legendary", "Mythic" },' ;;
		etiquette) f=server/Services/CarryService.luau; a='CollectionService:AddTag(gui, RAINBOW_TAG)'; b='CollectionService:AddTag(model, RAINBOW_TAG)' ;;
		scotch) f=client/Controllers/Reveal/Unbox.luau; a='	local color = colorOf(rarity)
	if not swapBox(state, rarity) then'; b='	local color = colorOf(rarity)
	if swapBox(state, rarity) then' ;;
		suivante) f=$C/Rewards.luau; a='Exclude = { "Secret", "Divine" }'; b='Exclude = { "Secret" }' ;;
		fourgon) f=$C/ArmoredVan.luau; a='Exclude = { "Secret", "Divine" }'; b='Exclude = { "Secret" }' ;;
		tapis) f=$C/Upgrades.luau; a='13_000_000_000_000_000, 2.5e18, 75e18'; b='13_000_000_000_000_000, 75e18, 2.5e18' ;;
		gain) f=$C/Formulas.luau; a='if own ~= nil and own[shown] ~= nil then'; b='if false then' ;;
		ordre) f=$C/NewZoneItems.luau; a='{ Id = "Z9_Hache", Name = "Bearded Axe", Rarity = "Legendary" }'; b='{ Id = "Z9_Hache", Name = "Bearded Axe", Rarity = "Epic" }' ;;
		tolere) f=$C/Items.luau; a='if Rarities.ZoneOdds[zone] == nil or MISSING[entry.Id] then'; b='if MISSING[entry.Id] then' ;;
		ouvert) f=$C/Items.luau; a='if category ~= nil and Rarities.ZoneOdds[zone] ~= nil then'; b='if category ~= nil and (zone == 8 or Rarities.ZoneOdds[zone] ~= nil) then' ;;
		absents) f=$C/Items.luau; a='if slot.Missing then'; b='if false then' ;;
		rangs) f=$C/Items.luau; a='ranks[slot.Rarity] = (ranks[slot.Rarity] or 0) + 1'; b='' ;;
		report) f=$C/Rarities.luau; a='carried += value'; b='carried += 0' ;;
		monte) f=$C/Rarities.luau; a='	odds[lowest] += carried'; b='' ;;
		ferme) f=$C/Features.luau; a='	Zone12Dev = true,'; b='	Zone12Dev = false,' ;;
		vide) f=$C/Rarities.luau; a='	if lowest == nil then
		return nil'; b='	if lowest == nil then
		return { Epic = 100 }' ;;
		enedit) f=$C/NewZoneItems.luau; a='if RunService:IsRunning() or not RunService:IsStudio() then'; b='if true then' ;;
		recompense) f=$C/Index.luau; a='150e18, 1.5e21'; b='15e18, 1.5e21' ;;
		prime) f=$C/Index.luau; a='30e9, 200e9, 1e12'; b='30e9, 1e12, 200e9' ;;
		echelle) f=$C/ShelfOpen.luau; a='			{ 1e18, 1e20 },
'; b='' ;;
		panneau) f=$C/Zones.luau; a='EcoSpeedRequired = 60e15,'; b='EcoSpeedRequired = 6e15,' ;;
		*) echo "$NAME : mutation inconnue $MUTATION : 0 vérification(s), 1 échec(s)"; exit 1 ;;
	esac
	A="$a" R="$b" perl -0pi -e 's/\r//g; my $n = () = /\Q$ENV{A}\E/g; die "motif trouvé $n fois\n" unless $n == 1; s/\Q$ENV{A}\E/$ENV{R}/' "$SRC/$f" \
		|| { echo "$NAME : mutation $MUTATION non appliquée : 0 vérification(s), 1 échec(s)"; exit 1; }
	FIN=" (mutation : $MUTATION)"
fi
{
	echo "--!nocheck"
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	(cd "$SRC" && { find shared -name '*.luau' | sort; echo server/Services/MachineVariantService.luau; echo server/Services/DataService.luau; echo server/Services/CarryService.luau; echo client/Controllers/CarryController.luau; echo client/Controllers/Reveal/Unbox.luau; }) | while read -r f; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$SRC/$f"; printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/tests.luau"
} > "$T/tout.luau"
out=$("$LUAU" "$(cygpath -w "$T/tout.luau")" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" | head -40 || true; fi
line=$(printf '%s\n' "$out" | grep -E "^banc zones8a12 : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -15; echo "$NAME : arrêté avant la fin : 0 vérification(s), 1 échec(s)$FIN"; exit 1; fi
echo "$line$FIN"
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
exit $((f > 0))

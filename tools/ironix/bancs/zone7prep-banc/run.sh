#!/usr/bin/env bash
# Banc zone7prep (Cantin 22/12 ; note 2026-12-22_calage_zones_7_a_12.md, « une seule fois, avant la zone 7 ») : Secret de zone,
# plus de bonus de Speed par zone braquée (Cantin, 22/12 au soir), tapis 26 et trail × 40, vitrine de zone 7 cassable seul, seuil des annonces. Vrais modules de
# src/shared, vrais TrainingService et MachineVariantService, vraies fonctions extraites de MonetizationService, HudMenuController et
# UpgradeController ; vrai IndexService (22/12, lot zone7-suite). Zone7 éteinte (le fichier) puis allumée. Attendus en littéraux, d'après la note.
#   bash run.sh [racine du dépôt]   VERBOSE=1 ; MUTATION=<nom> (mutants.sh ; sur la copie assemblée, jamais dans le dépôt)
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc zone7prep"
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
cp -r "$ROOT/src" "$T/src"; SRC="$T/src"
FIN=""
if [ -n "${MUTATION:-}" ]; then
	case "$MUTATION" in
		secret) f=shared/Config/Items.luau; a='if shared == nil or (own ~= nil and #own > 0) then'; b='if shared == nil then' ;;
		cotes) f=shared/ItemOdds.luau; a='return Items.PoolFor(zone, item.Rarity)'; b='return Items.AllZones[item.Rarity] or Items.PoolFor(zone, item.Rarity)' ;;
		bonus) f=server/Services/TrainingService.luau; a='GetGainMultiplier(_player: Player, _kind: MachineKind): number
	return 1'; b='GetGainMultiplier(_player: Player, _kind: MachineKind): number
	return 3' ;;
		index) f=shared/Config/Index.luau; a='if not isJackpot(item) then'; b='if true then' ;;
		equipe) f=shared/Config/Zones.luau; a='if index == TEAM_ZONE then'; b='if index >= TEAM_ZONE then' ;;
		annonce) f=shared/Config/Announce.luau; a='math.max(lastZone, #rarities.ZoneOdds)'; b='lastZone' ;;
		tapis) f=shared/Config/Upgrades.luau; a='if ECO ~= nil then
	for'; b='ZONE7 = false
if ECO ~= nil then
	for' ;;
		argent) f=shared/Config/Index.luau; a='{ Cash = 6e15 }'; b='{ Cash = 6e14 }' ;;
		deuxfois) f=server/Services/IndexService.luau; a='ensureBook(data, "IndexRewards")[key] = os.time()'; b='' ;;
		prime) f=shared/Config/Index.luau; a='6_000_000_000, 30e9, 200e9, 1e12, 6e12, 40e12, 200e12 }'; b='6_000_000_000 }' ;;
		vieux) f=shared/Config/Index.luau; a='(own == nil or #own == 0)'; b='true' ;;
		fermee) f=shared/Config/Index.luau; a='math.min(#FIND_SPEED, ZONE_COUNT)'; b='#FIND_SPEED' ;;
		arme) f=shared/Config/AuraMerge.luau; a='if zoneAura[index - 1] ~= aura then'; b='if true then' ;;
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
	(cd "$SRC" && { find shared -name '*.luau' | sort; for s in TrainingService MachineVariantService MonetizationService IndexService; do echo "server/Services/$s.luau"; done
		for c in HudMenuController UpgradeController; do echo "client/Controllers/$c.luau"; done; }) | while read -r f; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$SRC/$f"; printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/tests.luau"
} > "$T/tout.luau"
out=$("$LUAU" "$(cygpath -w "$T/tout.luau")" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" | head -40 || true; fi
line=$(printf '%s\n' "$out" | grep -E "^banc zone7prep : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -15; echo "$NAME : arrêté avant la fin : 0 vérification(s), 1 échec(s)$FIN"; exit 1; fi
echo "$line$FIN"
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
exit $((f > 0))

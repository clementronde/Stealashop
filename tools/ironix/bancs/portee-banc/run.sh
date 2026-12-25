#!/usr/bin/env bash
# Banc portee (Cantin 23/12, L-1028) : zones 7 à 11 ouvertes, un événement ne tire jamais sa place plus loin que la plus haute zone
# qu'un joueur présent peut braquer (Shared/EventReach), et le fourgon garde son trajet des zones 1 à 6. Zones neuves fermées
# (PROD) : même suite de tirages que le code d'avant (avant.luau, copie des fonctions de 55944b20), même générateur.
# Vrais Config, AdvicePanel, EventReach, VanRoute ; fonctions extraites d'EventActionsService, TruckEventService, AdminService,
# ItemRainService, ArmoredVanService. Monde : début du tests.luau de zones8a12. Attendus en littéraux (relevé de la place, 23/12).
#   bash run.sh [racine du dépôt]   VERBOSE=1 ; MUTATION=<nom> : un seul mutant, sans le reste
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(cd "$H/../../../.." && pwd)}"; ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"; NAME="banc portee"
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
assemble() { # dossier src, sortie
	{
		echo "--!nocheck"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		echo "SOURCES = {}"
		(cd "$1" && { find shared -name '*.luau' | sort; for s in EventActionsService TruckEventService AdminService ItemRainService ArmoredVanService; do echo "server/Services/$s.luau"; done; }) | while read -r f; do
			printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$1/$f"; printf '\n]==========]\n'
		done
		printf 'SOURCES["avant"] = [==========[\n'; tr -d '\r' < "$H/avant.luau"; printf '\n]==========]\n'
		tr -d '\r' < "$H/../zones8a12-banc/tests.luau" | sed '/^-- Attendus par zone/,$d'
		tr -d '\r' < "$H/tests.luau"
	} > "$2"
}
mutate() {
	local f a b
	case "$1" in
		limite) f=shared/EventReach.luau; a='if #Zones <= OLD_ZONES then'; b='if true then' ;;
		fermee) f=shared/EventReach.luau; a='if #Zones <= OLD_ZONES then'; b='if false then' ;;
		moyenne) f=shared/EventReach.luau; a='last = math.max(last, EventReach.Of(player))'; b='last = EventReach.Of(player)' ;;
		orange) f=shared/EventReach.luau; a='if damage ~= "Green" or speed ~= "Green" then'; b='if damage ~= "Green" then' ;;
		sac) f=server/Services/EventActionsService.luau; a='if current.Zones[index] > last then'; b='if false then' ;;
		disco) f=server/Services/EventActionsService.luau; a=$'\t\t\tfor zone = 1, last do'; b=$'\t\t\tfor zone = 1, #Zones do' ;; # pickPlace (L-1050 : drawStreet a la même boucle, un cran plus à gauche)
		camion) f=server/Services/TruckEventService.luau; a='EventReach.Keep(TruckEvent.SpawnZones)'; b='TruckEvent.SpawnZones' ;;
		arches) f=server/Services/ArmoredVanService.luau; a='and zone <= ArmoredVan.LastZone '; b='' ;;
		mur) f=server/Services/ArmoredVanService.luau; a='if typeof(opened) == "Vector3" then'; b='if false then' ;;
		zonesix) f=shared/ZoneBoxOdds.luau; a='return zone - math.max(math.floor(rule.ZoneStep), 0)'; b='return zone' ;;
		zonecinq) f=shared/ZoneBoxOdds.luau; a='local EVENT_TOP_ZONE = 6'; b='local EVENT_TOP_ZONE = 5' ;;
		etiquette) f=server/Services/TruckEventService.luau; a='ZoneBoxEverywhere.EventReference(entry.Rule, truck.Zone)'; b='truck.Zone' ;;
		tirage) f=server/Services/TruckEventService.luau; a='ZoneBoxEverywhere.EventReference(name, zone)'; b='zone' ;;
		palier) f=server/Services/ArmoredVanService.luau; a='ZoneBoxOdds.EventReference(rule, zone)'; b='zone' ;;
		apres) f=server/Services/ArmoredVanService.luau; a='== ArmoredVan.LastZone + 1 and'; b='== 99 and' ;;
		*) echo "mutation inconnue $1"; return 1 ;;
	esac
	A="$a" R="$b" perl -0pi -e 's/\r//g; my $n = () = /\Q$ENV{A}\E/g; die "motif trouvé $n fois\n" unless $n == 1; s/\Q$ENV{A}\E/$ENV{R}/' "$T/mut/src/$f"
}
play() { "$LUAU" "$(cygpath -w "$1")" 2>&1 | tr -d '\r'; }
result() { printf '%s\n' "$1" | grep -E "^$NAME : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1; }
checks=0; fails=0
if [ -z "${MUTATION:-}" ]; then
	assemble "$ROOT/src" "$T/tout.luau"; out=$(play "$T/tout.luau"); line=$(result "$out")
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" | head -40 || true; fi
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -15; echo "$NAME : arrêté avant la fin : 0 vérification(s), 1 échec(s)"; exit 1; fi
	checks=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérif.*/\1/'); fails=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
fi
for m in ${MUTATION:-limite fermee moyenne orange sac disco camion arches mur apres zonesix zonecinq etiquette tirage palier}; do
	rm -rf "$T/mut"; mkdir -p "$T/mut"; cp -r "$ROOT/src" "$T/mut/src"; checks=$((checks + 1))
	if ! mutate "$m"; then echo "ÉCHEC mutant $m : non appliqué"; fails=$((fails + 1)); continue; fi
	assemble "$T/mut/src" "$T/mut.luau"; out=$(play "$T/mut.luau"); line=$(result "$out")
	if [ -n "$line" ] && ! printf '%s' "$line" | grep -q ", 0 échec"; then echo "  mutant $m : rouge comme attendu : $(printf '%s\n' "$out" | grep -m1 ÉCHEC)"
	else echo "ÉCHEC mutant $m : resté vert ou en erreur : $(printf '%s\n' "$out" | tail -1)"; fails=$((fails + 1)); fi
done
echo "$NAME : $checks vérification(s), $fails échec(s)"
exit $((fails > 0))

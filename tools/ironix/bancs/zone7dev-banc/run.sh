#!/usr/bin/env bash
# Banc zone7dev (L-1019, 23/12) : ZoneMapService pose les rues des zones 7 à 12 allumées dans une place simulée (noms, places et
# tailles relevés dans le DEV les 23 et 24/12, en lecture seule), NextZoneService range les fins du milieu, ContractChecker compte une
# zone encore rangée (Edit), DecorLoopController joue le petit dragon. Vrais modules ; attendus en littéraux.
#   bash run.sh [racine du dépôt]   VERBOSE=1 ; MUTATION=<nom> (mutants.sh ; sur la copie assemblée, jamais dans le dépôt)
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc zone7dev"
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
cp -r "$ROOT/src" "$T/src"; SRC="$T/src"
FIN=""
if [ -n "${MUTATION:-}" ]; then
	Z=server/Services/ZoneMapService.luau; D=client/Controllers/DecorLoopController.luau
	case "$MUTATION" in
		toujours) f=$Z; a='if Rarities.ZoneOdds[zone] == nil then'; b='if zone > 7 and Rarities.ZoneOdds[zone] == nil then' ;;
		tags) f=$Z; a='CollectionService:AddTag(instance, tag)'; b='' ;;
		inconnu) f=$Z; a='if known[tag] then'; b='if true then' ;;
		fjord) f=$Z; a='{ [9] = { "Fond", "Au_Dela" } }'; b='{}' ;;
		bout) f=$Z; a='if root and closeStreet(root) then'; b='if root == nil then' ;;
		tour) f=$Z; a='if tag == TOWER_TAG then'; b='if false then' ;;
		mur) f=$Z; a='{ Root = "Bounds_Invisible", Name = "Bnd_Fin", Sides = true },'; b='' ;;
		cotes) f=$Z; a='keepSides(part, half, center, if entry.Fit then root else nil)'; b='' ;;
		recul) f=$Z; a='fit = math.max(fit, box.Inner)'; b='' ;;
		trouee) f=$Z; a='if box.From > reached + FIT_GAP then'; b='if false then' ;;
		court) f=$Z; a='return if reached >= to - FIT_GAP then fit else half'; b='return fit' ;;
		apercu) f=$Z; a='stash(preview)'; b='' ;;
		derniere) f=server/Services/NextZoneService.luau; a='pcall(NextZoneService.ApplyMapEnds, Workspace:GetAttribute("MapLastZone") :: any)'; b='pcall(NextZoneService.ApplyMapEnds, nil)' ;;
		milieu) f=server/Services/NextZoneService.luau; a='zone == last then'; b='zone >= 7 then' ;;
		tot) f=$Z; a='ZoneMapService.Priority = -100'; b='ZoneMapService.Priority = 100' ;;
		loin) f=$D; a='<= RANGE then'; b='<= 9999 then' ;;
		souffle) f=$D; a='if entry.breath == breath then'; b='if true then' ;;
		edit) f=server/Services/ContractChecker.luau; a='for value = 7, ZONE_COUNT do'; b='for value = 7, 12 do' ;;
		*) echo "$NAME : mutation inconnue $MUTATION : 0 vérification(s), 1 échec(s)"; exit 1 ;;
	esac
	A="$a" R="$b" perl -0pi -e 's/\r//g; my $n = () = /\Q$ENV{A}\E/g; die "motif trouvé $n fois\n" unless $n == 1; s/\Q$ENV{A}\E/$ENV{R}/' "$SRC/$f" \
		|| { echo "$NAME : mutation $MUTATION non appliquée : 0 vérification(s), 1 échec(s)"; exit 1; }
	FIN=" (mutation : $MUTATION)"
fi
{
	echo "--!nocheck"
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "PRIORITES = {}"
	(cd "$SRC/server/Services" && grep -HoE '^[A-Za-z]+\.Priority = -?[0-9]+' *.luau) | tr -d '\r' | sed -E 's/^([A-Za-z0-9]+)\.luau:.*= (-?[0-9]+)$/PRIORITES["\1"] = \2/'
	echo "SOURCES = {}"
	(cd "$SRC" && { find shared -name '*.luau' | sort; for s in ZoneMapService NextZoneService ContractChecker; do echo "server/Services/$s.luau"; done; echo client/Controllers/DecorLoopController.luau; }) | while read -r f; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$SRC/$f"; printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/tests.luau"
} > "$T/tout.luau"
out=$("$LUAU" "$(cygpath -w "$T/tout.luau")" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" | head -40 || true; fi
line=$(printf '%s\n' "$out" | grep -E "^banc zone7dev : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -15; echo "$NAME : arrêté avant la fin : 0 vérification(s), 1 échec(s)$FIN"; exit 1; fi
echo "$line$FIN"
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
exit $((f > 0))

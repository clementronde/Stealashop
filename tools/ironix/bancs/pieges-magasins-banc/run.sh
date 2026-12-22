#!/usr/bin/env bash
# Banc pieges-magasins (Cantin 18/12 ; Features.StoreHazards) : vrais StoreHazardService, StoreHazardController, Config/StoreHazards,
# Guard/Switch et Config/DeepFreeze, dans un faux magasin ; GuardService, StatsService, StoreHeistService et le réseau sont des
# témoins qui notent ce qu'on leur demande. Attendus en littéraux.
#   bash run.sh [racine du dépôt]   VERBOSE=1 ; MUTATION=<nom> (mutants.sh ; sur la copie assemblée, jamais dans le dépôt)
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(cd "$H/../../../.." && pwd)}"; ROOT="${ROOT%/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc pieges-magasins"
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
FILES="shared/Config/StoreHazards shared/Config/DeepFreeze shared/Config/Features shared/Config/LiveFeatures server/Services/Guard/Switch server/Services/StoreHazardService client/Controllers/StoreHazardController"
for f in $FILES; do mkdir -p "$T/src/$(dirname "$f")"; tr -d '\r' < "$ROOT/src/$f.luau" > "$T/src/$f.luau" || { echo "$NAME : $f absent : 0 vérification(s), 1 échec(s)"; exit 1; }; done
FIN=""
if [ -n "${MUTATION:-}" ]; then
	S=server/Services/StoreHazardService; C=shared/Config/StoreHazards; K=client/Controllers/StoreHazardController
	case "$MUTATION" in
		zone) f=$S; a='or zone < Config.FirstZone'; b='' ;;
		retard) f=$S; a='local t = now - lagOf(player)'; b='local t = now' ;;
		bord) f=$S; a='phase == "On" and at >= Config.EdgeTime and at <= hazards.Level.Laser.On - Config.EdgeTime'; b='phase == "On"' ;;
		trajet) f=$S; a='local from = current.Last or position'; b='local from = position' ;;
		repetee) f=$S; a='record.ArmedAt = now + Config.AlertCooldown'; b='record.ArmedAt = now' ;;
		poursuite) f=$S; a='or GuardService.IsChased(player)'; b='' ;;
		annonce) f=$S; a='ArmedAt = now + Config.AnnounceTime,'; b='ArmedAt = now,' ;;
		mur) f=$S; a='rayParams) == nil then'; b='rayParams) ~= 0 then' ;;
		lent) f=$S; a='if current.SlowUntil ~= nil and now >= current.SlowUntil then'; b='if false then' ;;
		cone) f=$C; a='size.X / 2 * depth / size.Z - margin'; b='size.X / 2' ;;
		coupe) f=$S; a='if StoreHazardService.On() then'; b='if true then' ;;
		image) f=$K; a='armedAt ~= Config.OffValue and'; b='' ;;
		*) echo "$NAME : mutation inconnue $MUTATION : 0 vérification(s), 1 échec(s)"; exit 1 ;;
	esac
	A="$a" R="$b" perl -0pi -e 'my $n = () = /\Q$ENV{A}\E/g; die "motif trouvé $n fois\n" unless $n == 1; s/\Q$ENV{A}\E/$ENV{R}/' "$T/src/$f.luau" \
		|| { echo "$NAME : mutation $MUTATION non appliquée : 0 vérification(s), 1 échec(s)"; exit 1; }
	FIN=" (mutation : $MUTATION)"
fi
{
	echo "--!nocheck"
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	if [ -n "${MUTATION:-}" ]; then echo "RAPIDE = true"; else echo "RAPIDE = false"; fi # mutants : sans les temps de vol
	echo "SOURCES = {}"
	for f in $FILES; do printf 'SOURCES["%s"] = [==========[\n' "$f"; cat "$T/src/$f.luau"; printf '\n]==========]\n'; done
	tr -d '\r' < "$H/monde.luau"
	tr -d '\r' < "$H/tests.luau"
} > "$T/tout.luau"
out=$(timeout 120 "$LUAU" "$(cygpath -w "$T/tout.luau")" 2>&1)
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|^MESURE" | head -40 || true; fi
line=$(printf '%s\n' "$out" | grep -E "^banc pieges-magasins : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -15; echo "$NAME : arrêté avant la fin : 0 vérification(s), 1 échec(s)$FIN"; exit 1; fi
echo "$line$FIN"
f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
exit $((f > 0))

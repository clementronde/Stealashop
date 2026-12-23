#!/usr/bin/env bash
# Étude du 23/12 (L-1024, Features.NightStreetOpen) : rue ouverte la nuit et deux remises à neuf des magasins par cycle, contre une.
# Vrais modules de src/ (Config, ItemWeight, OpenLuck), joueur de sim-v1 ; seuls le cycle jour / nuit et le moment des
# remplissages sont changés, sur une copie temporaire.
#   bash tools/ironix/equilibrage/sim-v1/etudes/nuitouverte-2312/lance.sh     GRAINES (1001)
set -eu
H="$(cd "$(dirname "$0")" && pwd)"; SIM="$(cd "$H/../.." && pwd)"; ROOT="$(cd "$SIM/../../../.." && pwd)"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
S="$ROOT/src/shared"; OUT="$TMP/z.luau"
emit() { awk -v key="$1" '{ sub(/\r$/, ""); lines = lines $0 "\n" } END { printf "SOURCES[\"%s\"] = [==========[\n%s]==========]\n", key, lines }' "$2"; }
tr -d '\r' < "$SIM/joueur.luau" | perl -0777 -pe '
	sub un { my ($a, $b) = @_; my $n = () = /\Q$a\E/g; die "retouche introuvable : $a\n" unless $n == 1; s/\Q$a\E/$b/; }
	un("local cycleLength = J.Night.DayDuration + J.Night.NightDuration", "local R = o.Regle\n\tlocal cycleLength = R.Jour + R.Nuit");
	un("local cycle = (s.t + lever) // cycleLength", "local cycle = (s.t + lever) // cycleLength\n\t\tif R.Ouverte and not R.Une then cycle = 2 * cycle + (if (s.t + lever) % cycleLength >= R.Jour then 1 else 0) end");
	un("local isDay = (s.t + lever) % cycleLength < J.Night.DayDuration", "local isDay = R.Ouverte or (s.t + lever) % cycleLength < R.Jour");
	un("local boundary = if inCycle < J.Night.DayDuration then J.Night.DayDuration - inCycle else", "local boundary = if inCycle < R.Jour then R.Jour - inCycle else");
	un("advance(math.max(1, cycleLength - (s.t + lever) % cycleLength), true)", "local c = (s.t + lever) % cycleLength\n\t\t\t\tadvance(math.max(1, if R.Ouverte and not R.Une and c < R.Jour then R.Jour - c else cycleLength - c), true)");
	un("while s.t < maxSeconds and out.Z[zoneCount].PremierBraquage == nil do", "while s.t < maxSeconds and (out.Z[zoneCount].PremierBraquage == nil or s.t < out.Z[zoneCount].PremierBraquage.T + (o.Apres or 0)) do");
' > "$TMP/joueur.luau"
{
	echo "--!nocheck"; echo "SOURCES = {}"; echo "OPTIONS = { Graines = ${GRAINES:-1001} }"
	for f in "$S"/Config/*.luau; do emit "Config/$(basename "$f" .luau)" "$f"; done
	for m in ItemWeight OpenLuck EconomyProfile Format; do emit "$m" "$S/$m.luau"; done
	emit "Outil/jeu" "$SIM/jeu.luau"; emit "Outil/joueur" "$TMP/joueur.luau"
	tr -d '\r' < "$ROOT/tools/ironix/commun/charge.luau"
	tr -d '\r' < "$H/rapport.luau"
} > "$OUT"
"$LUAU" "$(cygpath -w "$OUT")"

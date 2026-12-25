#!/usr/bin/env bash
# Banc sonscasse2512 (Clément 25/12, docs/claude/notes/2026-12-25_chargement_sons.md) : les trois sons de la casse de l'écran de
# chargement. Vrais src/first (LoadingScreen, LoadingFlow, LoadingConfig, LoadingBreak) sur le faux Roblox à images du banc arrivee2212 :
# le bon son à chaque moment, sons absents, un seul posé, pas encore chargés, en erreur, SKIP, visite suivante, casse abandonnée ; et,
# à chaque fois, la même casse et la même entrée dans le jeu, à l'image près, que sans son.
#   bash run.sh [racine du dépôt] [mutants…|vrai]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
A="$H/../arrivee2212-banc"
ROOT="${1:-$(git -C "$H" rev-parse --show-toplevel)}"; ROOT="${ROOT%/src}"; shift || true
SRC="$ROOT/src"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
NAME="banc sonscasse2512"
TMP="$(mktemp -d)"
trap 'rm -rf "${TMP:?}"' EXIT
total=0; failed=0
mutant() { # <nom> : ligne du vrai code cassée ; code 1 si elle n'y est pas exactement une fois
	perl - "$1" "$TMP/$1.luau" <<'PL'
use strict; use warnings;
my ($nom, $p) = @ARGV;
my %m = (
	charge => ['if sound.IsLoaded then', 'if true then'],
	protege => ["		attempt(function()\n			if sound.IsLoaded then -- sinon il partirait en retard\n				sound:Play()\n			end\n		end)", "		if sound.IsLoaded then\n			sound:Play()\n		end"],
	apart => ["			task.spawn(function()\n				attempt(function()\n					readySounds(B)\n				end)\n			end)", "			readySounds(B)"],
	skip => ['if sound.IsPlaying and skipped then', 'if false then'],
	coupe => ['rest = math.max(sound.TimeLength - sound.TimePosition, 0) + fade', 'rest = 0'],
	reste => ["		endSounds(skipped, B.SoundStop)\n", ''],
	ordre => ['{ "Loading_GlassHit1", "Loading_GlassHit2" }', '{ "Loading_GlassHit2", "Loading_GlassHit1" }'],
);
my $c = $m{$nom} or die "mutant inconnu : $nom\n";
open(my $h, '<:raw', $p) or die; local $/; my $t = <$h>; close $h;
my $n = () = $t =~ /\Q$c->[0]\E/g; exit 1 if $n != 1;
$t =~ s/\Q$c->[0]\E/$c->[1]/; open($h, '>:raw', $p) or die; print $h $t; close $h;
PL
}
for name in ${*:-vrai charge protege apart skip coupe reste ordre}; do
	OUT="$TMP/$name.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		echo "SOURCES = {}"
		for f in first/LoadingScreen.local.luau first/LoadingConfig.luau first/LoadingFlow.luau first/LoadingBreak.luau shared/CameraWall.luau; do
			printf 'SOURCES["%s"] = [==========[\n' "$f"
			tr -d '\r' < "$SRC/$f"
			printf '\n]==========]\n'
		done
		tr -d '\r' < "$A/harness.luau"
		# Le vrai Moment joue encore, derrière celui qui note ; un crochet pour poser les sons dans le monde.
		tr -d '\r' < "$A/monde.luau" | perl -0pe 's/value\.Moment = function\(name, rank\) (table\.insert\(w\.moments, [^\n]*?\}\)) end/local vrai = value.Moment\n\t\t\t\tvalue.Moment = function(name, rank) $1; vrai(name, rank) end/ or die "Moment"; s/\n\tbuildScreen\(w, opts\)\n\treturn w\n/\n\tbuildScreen(w, opts)\n\tposerSons(w, opts)\n\treturn w\n/ or die "poserSons"'
		tr -d '\r' < "$H/tests.luau"
	} > "$OUT" || { echo "$NAME : monde pas adapté"; failed=$((failed + 1)); continue; }
	if [ "$name" != vrai ] && ! mutant "$name"; then echo "  ÉCHEC mutant $name : pas posé"; total=$((total + 1)); failed=$((failed + 1)); continue; fi
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ "$name" != vrai ]; then
		total=$((total + 1))
		if printf '%s\n' "$out" | grep -q "^ÉCHEC "; then echo "  mutant $name : attrapé ($(printf '%s\n' "$out" | grep -m1 "^ÉCHEC " | cut -c1-140))"
		else echo "  ÉCHEC mutant $name : pas attrapé (${line:-arrêté avant la fin})"; failed=$((failed + 1)); fi
		continue
	fi
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -25; echo "  arrêté avant la fin"; failed=$((failed + 1)); continue; fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; fi
	c=${line%% *}; f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	total=$((total + c)); failed=$((failed + f))
done
echo "$NAME (sons de la casse) : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

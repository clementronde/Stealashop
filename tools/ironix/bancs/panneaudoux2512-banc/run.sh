#!/usr/bin/env bash
# Banc panneaudoux2512 (L-1050 point 19, retour de Clément du 25/12 ; docs/claude/notes/2026-12-25_panneaux_magasins.md) : le panneau
# d'un magasin quand son modèle porte ValuesOnly. Vrais StoreInfoController, AdvicePanel, Config ; faux Roblox du banc ecrans2512.
#   doux     attribut posé : le nombre seul, entrée en 0,20 s depuis son centre, sortie en fondu de 0,18 s, un magasin en remplace un autre ;
#   ancien   sans l'attribut : textes entiers, montré et retiré d'un coup, tailles jamais touchées ;
#   mutants  une ligne du vrai code cassée : au moins un échec attendu.
#   bash run.sh [racine du dépôt] [parties ou mutants…]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && { NOTES="$d"; break; }; done
fi
ROOT="${1:-$(git -C "$H" rev-parse --show-toplevel)}"; ROOT="${ROOT%/src}"; shift || true
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc panneaudoux2512 (panneaux des magasins, ValuesOnly)"
STUBS="${NOTES:-}/a83-banc/autres-bancs/a52-banc/stubs.luau"
[ -f "$STUBS" ] || { echo "$LABEL : faux Roblox introuvable : 0 vérification(s), 1 échec(s)"; exit 1; }
TMP="$(mktemp -d)"; trap 'rm -rf "${TMP:?}"' EXIT
total=0; failed=0
sources() {
	(cd "$1" && find shared client/Controllers/StoreInfoController.luau -name '*.luau' | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
mutant() { # <nom> <fichier>
	perl - "$1" "$2" <<'PL'
use strict; use warnings;
my ($nom, $p) = @ARGV;
my %m = (
	attribut => ['if gui:GetAttribute(VALUES_ONLY) == true then', 'if true then'],
	centre => ['gui.SizeOffset = soft.SizeOffset / s', 'gui.SizeOffset = soft.SizeOffset'],
	seche => ["	elseif panel.Soft then\n", "	elseif false then\n"],
	point => ['local point = aimAttachment(soft)', 'local point = aimAttachment(nil)'],
	retour => ["			gui.Enabled = false\n			setAlpha(soft, 1)\n", "			gui.Enabled = false\n"],
	reprise => ["	leaving[panel] = nil\n	local point", "	local point"],
	menage => ["	if soft and soft.Point then\n		soft.Point:Destroy()\n	end\n", ''],
);
my $c = $m{$nom} or die "mutant inconnu : $nom\n";
open(my $h, '<:raw', $p) or die; local $/; my $t = <$h>; close $h;
my $n = () = $t =~ /\Q$c->[0]\E/g; exit 1 if $n != 1;
$t =~ s/\Q$c->[0]\E/$c->[1]/; open($h, '>:raw', $p) or die; print $h $t; close $h;
PL
}
for name in ${*:-doux ancien attribut centre seche point retour reprise menage}; do
	mode=doux; [ "$name" = ancien ] || [ "$name" = attribut ] && mode=ancien
	OUT="$TMP/$name.luau"
	{ echo "MODE = \"$mode\""; [ "${VERBOSE:-}" = 1 ] && echo "VERBOSE = true"; cat "$STUBS"; sources "$ROOT/src"; tr -d '\r' < "$H/tests.luau"; } > "$OUT"
	est=0; [ "$name" = doux ] || [ "$name" = ancien ] || est=1
	if [ $est = 1 ] && ! mutant "$name" "$OUT"; then echo "  ÉCHEC mutant $name : pas posé"; total=$((total + 1)); failed=$((failed + 1)); continue; fi
	out=$(timeout 300 "$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ $est = 1 ]; then
		total=$((total + 1))
		if printf '%s\n' "$out" | grep -qE "^ *ÉCHEC "; then echo "  mutant $name : attrapé ($(printf '%s\n' "$out" | grep -m1 -oE "ÉCHEC .*" | cut -c1-140))"
		else echo "  ÉCHEC mutant $name : pas attrapé (${line:-arrêté avant la fin})"; failed=$((failed + 1)); fi
		continue
	fi
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -20 | cut -c1-300; echo "  $name : arrêté avant la fin"; failed=$((failed + 1)); continue; fi
	if [ "${VERBOSE:-}" = 1 ]; then printf '%s\n' "$out" | cut -c1-300; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to" | head -30 | cut -c1-300; fi
	c=${line%% *}; f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $name : $c contrôles, $f raté(s)"; total=$((total + c)); failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

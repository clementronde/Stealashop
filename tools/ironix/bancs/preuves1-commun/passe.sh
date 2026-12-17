#!/usr/bin/env bash
# Lot PREUVES-1 (17/12) : copie de src pour une passe des bancs preuves1-*.
#   bash passe.sh <src> <copie> <coupee|candidate>
# Les deux passes sont la vue PROD (aucun jeu DEV) : chaque variante « XDev = … » prend la valeur de son « X » (le code lit
# partout « X == true or (XDev and IsDev) », donc le faux Roblox d'un banc, même vu comme Studio ou DEV, joue la PROD).
#   coupee     : les interrupteurs de main (ou de l'arbre testé) tels quels ;
#   candidate  : en plus, les 106 « X » de candidate-allumes.txt (branche candidate/1712, 0fddd1ec) à true ; chacun doit être
#                trouvé, sinon code 1.
# Code 1 aussi si la copie n'a aucune variante Dev réécrite (fichier changé de forme).
set -u
SRC="$1"; DST="$2"; PASS="$3"
ME="$(cd "$(dirname "$0")" && pwd)"
rm -rf "$DST"; mkdir -p "$(dirname "$DST")"
cp -r "$SRC" "$DST" || exit 1
F="$DST/shared/Config/Features.luau"
[ -f "$F" ] || { echo "passe.sh : $F absent"; exit 1; }
if [ "$PASS" = "candidate" ]; then
	miss=""
	for x in $(tr -d '\r' < "$ME/candidate-allumes.txt"); do
		if grep -qE "^[[:space:]]$x = (true|false)," "$F"; then
			perl -pi -e "s/^(\\s)\Q$x\E = (true|false),/\${1}$x = true,/" "$F"
		else
			miss="$miss $x"
		fi
	done
	[ -z "$miss" ] || { echo "passe.sh : interrupteurs candidats introuvables :$miss"; exit 1; }
elif [ "$PASS" != "coupee" ]; then
	echo "passe.sh : passe inconnue $PASS"; exit 1
fi
n=$(perl -0pi -e 'my %v; while (/^\s(\w+) = (true|false),/mg) { $v{$1} = $2 } my $n = 0; s/^(\s)(\w+)Dev = (true|false),/exists $v{$2} ? do { $n++; "$1$2Dev = $v{$2}," } : $&/mge; print STDERR "$n\n"' "$F" 2>&1 >/dev/null)
[ "${n:-0}" -gt 50 ] || { echo "passe.sh : variantes Dev réécrites : ${n:-0} (forme du fichier changée ?)"; exit 1; }
exit 0

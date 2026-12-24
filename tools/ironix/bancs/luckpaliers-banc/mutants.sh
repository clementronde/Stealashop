#!/usr/bin/env bash
# Mutants du banc luckpaliers (liste : mutant.pl) : chacun casse une règle dans une copie de src et doit faire rougir sa passe.
#   bash mutants.sh [racine du dépôt]      LISTE="1 5" ; MUTANTS_JOBS=4
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
one() { # one <n> <partie:passe> <nom>
	local out
	out="$(MUTANT="$1" PARTS="${2%%:*}" PASSES="${2#*:}" bash "$ME/run.sh" "$ROOT" 2>&1)"
	if printf '%s\n' "$out" | grep -q "ÉCHEC"; then
		echo "  ok mutant $1 ($2, $3) : $(printf '%s\n' "$out" | grep -m1 'ÉCHEC' | cut -c1-200)" > "$T/$1"
	else
		echo "  ÉCHEC mutant $1 ($2, $3) : resté vert ou pas posé ; $(printf '%s\n' "$out" | tail -1 | cut -c1-200)" > "$T/$1"
	fi
}
n=0
while IFS='|' read -r id where name; do
	case " ${LISTE:-$id} " in *" $id "*) ;; *) continue ;; esac
	one "$id" "$where" "$name" &
	n=$((n + 1))
	while [ "$(jobs -rp | wc -l)" -ge "${MUTANTS_JOBS:-4}" ]; do wait -n || true; done
done < <(perl "$ME/mutant.pl" liste | tr -d '\r')
wait
cat $(ls "$T"/* | sort -V)
bad=$(cat "$T"/* | grep -c '^  ÉCHEC')
echo "mutants de luckpaliers : $n vérification(s), $bad échec(s)"
exit $((bad > 0))

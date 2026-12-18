#!/usr/bin/env bash
# Mutants du banc trouexpulsion (18/12) : chacun, sur une copie de src, doit rougir la passe « on ».
#   1 demi-tour dehors jamais vu ; 2 retour dedans entre deux relevés jamais vu ; 3 mur du fond ignoré.
#   bash mutants.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-$(cd "$H/../../../.." && pwd)}"
ROOT="${ROOT%/src}"
rouges=0
for m in 1 2 3; do
	D="$(mktemp -d)"
	cp -r "$ROOT/src" "$D/src"
	F="$D/src/server/Services/LockTrapService.luau"
	case $m in
		1) perl -pi -e 's/if out < record\.Peak - slack then/if false then/' "$F" ;;
		2) perl -pi -e 's/elseif record\.Peak >= slack then/elseif false then/' "$F" ;;
		3) perl -pi -e 's/local back = ShopInside\.BackWall\(plot\)/local back = nil/' "$F" ;;
	esac
	if cmp -s "$ROOT/src/server/Services/LockTrapService.luau" "$F"; then
		echo "mutant $m : non posé (code changé ?)"
	else
		line=$(bash "$H/run.sh" "$D" on 2>&1 | tail -1)
		f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
		if [ "${f:-0}" -gt 0 ] 2>/dev/null; then echo "mutant $m : rouge ($f raté(s))"; rouges=$((rouges + 1)); else echo "mutant $m : VERT, banc trop faible"; fi
	fi
	rm -rf "$D"
done
echo "banc trouexpulsion, mutants : 3 vérification(s), $((3 - rouges)) échec(s)"
exit $((rouges < 3))

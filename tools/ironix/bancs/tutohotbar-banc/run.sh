#!/usr/bin/env bash
# Banc tutohotbar (Cantin 18/12, Features.TutoHotbarOnSafe) : tuto v7, barre du bas montrée dès l'arrivée en zone safe avec
# l'objet du premier braquage, batte cachée, CLICK / TAP YOUR ITEM BELOW avant PLACE IT ON THE FLOOR. Attentes écrites à la main.
#   passe « on »  : les sources telles quelles (interrupteur allumé) ;
#   passe « off » : copie des sources, TutoHotbarOnSafe et TutoHotbarOnSafeDev à false.
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc tutohotbar"
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT
total_c=0
total_f=0
for pass in on off; do
	OUT="$T/pure.$pass.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
		echo "PASS = \"$pass\""
		echo "SOURCES = {}"
		for f in $(cd "$SRC" && find shared -name '*.luau' | sort) client/Controllers/TutorialV4Controller.luau; do
			[ -f "$SRC/$f" ] || continue
			printf 'SOURCES["%s"] = [==========[\n' "$f"
			if [ "$pass" = "off" ] && [ "$f" = "shared/Config/Features.luau" ]; then
				tr -d '\r' < "$SRC/$f" | sed 's/^\tTutoHotbarOnSafe = true,/\tTutoHotbarOnSafe = false,/; s/^\tTutoHotbarOnSafeDev = true,/\tTutoHotbarOnSafeDev = false,/'
			else
				tr -d '\r' < "$SRC/$f"
			fi
			printf '\n]==========]\n'
		done
		tr -d '\r' < "$H/pure.luau"
	} > "$OUT"
	if [ "$pass" = "off" ] && grep -qE "^\sTutoHotbarOnSafe(Dev)? = true," "$OUT"; then
		echo "$NAME : passe off, interrupteur pas coupé : 0 vérification(s), 1 échec(s)"; total_f=$((total_f + 1)); continue
	fi
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^banc tutohotbar \($pass\) : [0-9]+ vérification" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "$NAME : passe $pass arrêtée avant la fin"
		total_f=$((total_f + 1))
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" | sed "s/^/[$pass] /" || true; fi
	echo "[$pass] $line"
	c=$(printf '%s' "$line" | sed -E 's/.* ([0-9]+) vérification.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	total_c=$((total_c + c))
	total_f=$((total_f + f))
done
echo "$NAME : $total_c vérification(s), $total_f échec(s)"
exit $((total_f > 0))

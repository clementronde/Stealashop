#!/usr/bin/env bash
# Banc admin1412, passe coupée (L-901 points 1 à 3, L-871) : les bancs du panneau d'avant (adminv5, adminv6, adminabuse,
# admineventguards) tournent sur une copie de src où AdminEventsTab, AdminPresetsOff, AdminEventsAllServers, AdminBoostDecors et
# leurs …Dev sont remis à false : preuve que, coupé, rien ne change. Allumé : admin1412-banc/run.sh. Modèle :
# tools/ironix/bancs/vitreferme-banc/coupe.sh.
#   bash coupe.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
REPO="${1:-/c/StealAShop}"; REPO="${REPO%/src}"
if command -v cygpath >/dev/null 2>&1; then REPO="$(cygpath -u "$REPO")"; fi
NAME="banc admin1412 coupé"
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
mkdir -p "$T/repo"
cp -r "$REPO/src" "$T/repo/src"
SWITCHES="AdminEventsTab AdminPresetsOff AdminEventsAllServers AdminBoostDecors"
for name in $SWITCHES; do
	perl -pi -e "s/^(\\s)${name}(Dev)? = true,/\$1${name}\$2 = false,/" "$T/repo/src/shared/Config/Features.luau"
done
if grep -qE "^\s(AdminEventsTab|AdminPresetsOff|AdminEventsAllServers|AdminBoostDecors)(Dev)? = true," "$T/repo/src/shared/Config/Features.luau"; then
	echo "$NAME : un interrupteur pas coupé : 0 vérification(s), 1 échec(s)"
	exit 1
fi
total=0
fails=0
for banc in adminv5 adminv6 adminabuse admineventguards; do
	out=$(bash "$H/../$banc-banc/run.sh" "$T/repo" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^banc $banc : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -15
		echo "$NAME : $banc arrêté avant la fin"
		fails=$((fails + 1))
		continue
	fi
	printf '%s\n' "$out" | grep -E "ÉCHEC" || true
	echo "  (coupé) $line"
	t=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	total=$((total + t)); fails=$((fails + f))
done
echo "$NAME : $total vérification(s), $fails échec(s)"
[ "$fails" -eq 0 ]

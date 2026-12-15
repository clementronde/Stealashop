#!/usr/bin/env bash
# Banc adminv6b, passe coupée (L-856) : les bancs du panneau et des titres d'avant (adminv6, l797) tournent sur une copie de src
# où les interrupteurs L-856 (AdminPollsTab, AdminTitlesTab et leurs …Dev) sont remis à false : preuve que, coupé, rien ne change.
# Allumé : adminv6b-banc/run.sh (ses parties vérifient aussi le coupé). Modèle : tools/ironix/bancs/vitreferme-banc/coupe.sh.
#   bash coupe.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
REPO="${1:-/c/StealAShop}"; REPO="${REPO%/src}"
if command -v cygpath >/dev/null 2>&1; then REPO="$(cygpath -u "$REPO")"; fi
F="$REPO/src/shared/Config/Features.luau"
if ! grep -q "AdminPollsTab = " "$F" 2>/dev/null; then
	echo "banc adminv6b coupé : SAUTÉ, pas d'interrupteur AdminPollsTab : 0 vérification(s), 0 échec(s)"
	exit 0
fi
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
mkdir -p "$T/repo"
cp -r "$REPO/src" "$T/repo/src"
for name in AdminPollsTab AdminTitlesTab; do
	perl -pi -e "s/^(\\s)${name}(Dev)? = true,/\$1${name}\$2 = false,/" "$T/repo/src/shared/Config/Features.luau"
done
if grep -qE "^\s(AdminPollsTab|AdminTitlesTab)(Dev)? = true," "$T/repo/src/shared/Config/Features.luau"; then
	echo "banc adminv6b coupé : un interrupteur L-856 pas coupé : 0 vérification(s), 1 échec(s)"
	exit 1
fi
total=0
fails=0
for banc in adminv6 l797; do
	out=$(bash "$H/../$banc-banc/run.sh" "$T/repo" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^banc $banc : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -15
		echo "banc adminv6b coupé : $banc arrêté avant la fin"
		fails=$((fails + 1))
		continue
	fi
	printf '%s\n' "$out" | grep -E "ÉCHEC" || true
	echo "  (coupé) $line"
	t=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	total=$((total + t)); fails=$((fails + f))
done
echo "banc adminv6b coupé : $total vérification(s), $fails échec(s)"
[ "$fails" -eq 0 ]

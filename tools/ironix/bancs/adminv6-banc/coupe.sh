#!/usr/bin/env bash
# Banc adminv6, passe coupée (L-892, L-857) : les bancs du panneau d'avant (adminv5, l880) tournent sur une copie de src où les
# interrupteurs du panneau v6 (AdminScopeRows, AdminLogTab, AdminMailTab, AdminAbusePresets, AdminSwitchesTab et leurs …Dev) sont
# remis à false : preuve que, coupé, le panneau v5 d'avant ne change pas. Allumé : adminv6-banc/run.sh. Modèle :
# tools/ironix/bancs/vitreferme-banc/coupe.sh.
#   bash coupe.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
REPO="${1:-/c/StealAShop}"; REPO="${REPO%/src}"
if command -v cygpath >/dev/null 2>&1; then REPO="$(cygpath -u "$REPO")"; fi
F="$REPO/src/shared/Config/Features.luau"
if ! grep -q "AdminScopeRows = " "$F" 2>/dev/null; then
	echo "banc adminv6 coupé : SAUTÉ, pas d'interrupteur AdminScopeRows : 0 vérification(s), 0 échec(s)"
	exit 0
fi
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
mkdir -p "$T/repo"
cp -r "$REPO/src" "$T/repo/src"
for name in AdminScopeRows AdminLogTab AdminMailTab AdminAbusePresets AdminSwitchesTab; do
	perl -pi -e "s/^(\\s)${name}(Dev)? = true,/\$1${name}\$2 = false,/" "$T/repo/src/shared/Config/Features.luau"
done
if grep -qE "^\s(AdminScopeRows|AdminLogTab|AdminMailTab|AdminAbusePresets|AdminSwitchesTab)(Dev)? = true," "$T/repo/src/shared/Config/Features.luau"; then
	echo "banc adminv6 coupé : un interrupteur v6 pas coupé : 0 vérification(s), 1 échec(s)"
	exit 1
fi
total=0
fails=0
for banc in adminv5 l880; do
	out=$(bash "$H/../$banc-banc/run.sh" "$T/repo" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^banc $banc : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -15
		echo "banc adminv6 coupé : $banc arrêté avant la fin"
		fails=$((fails + 1))
		continue
	fi
	printf '%s\n' "$out" | grep -E "ÉCHEC" || true
	echo "  (coupé) $line"
	t=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	total=$((total + t)); fails=$((fails + f))
done
echo "banc adminv6 coupé : $total vérification(s), $fails échec(s)"
[ "$fails" -eq 0 ]

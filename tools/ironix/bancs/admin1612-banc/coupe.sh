#!/usr/bin/env bash
# Banc admin1612, passe coupée (lot D du 16/12) : les bancs du panneau admin d'avant (adminv5, adminf2r, adminv6b, admin1412)
# tournent sur une copie de src où AdminFixes1612 et AdminFixes1612Dev sont remis à false : preuve que, coupé, rien ne change.
# Allumé : admin1612-banc/run.sh (ses parties vérifient aussi le coupé). Modèle : tools/ironix/bancs/vitreferme-banc/coupe.sh.
#   bash coupe.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
REPO="${1:-/c/StealAShop}"; REPO="${REPO%/src}"
if command -v cygpath >/dev/null 2>&1; then REPO="$(cygpath -u "$REPO")"; fi
F="$REPO/src/shared/Config/Features.luau"
if ! grep -q "AdminFixes1612 = " "$F" 2>/dev/null; then
	echo "banc admin1612 coupé : SAUTÉ, pas d'interrupteur AdminFixes1612 : 0 vérification(s), 0 échec(s)"
	exit 0
fi
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
mkdir -p "$T/repo"
cp -r "$REPO/src" "$T/repo/src"
for p in tools/clement/f2r_ui_admin_pret.luau; do # écran F2R lu par le banc adminf2r
	if [ -e "$REPO/$p" ]; then mkdir -p "$T/repo/$(dirname "$p")" && cp "$REPO/$p" "$T/repo/$p"; fi
done
perl -pi -e 's/^(\s)AdminFixes1612(Dev)? = true,/$1AdminFixes1612$2 = false,/' "$T/repo/src/shared/Config/Features.luau"
if grep -qE "^\sAdminFixes1612(Dev)? = true," "$T/repo/src/shared/Config/Features.luau"; then
	echo "banc admin1612 coupé : AdminFixes1612 pas coupé : 0 vérification(s), 1 échec(s)"
	exit 1
fi
total=0
fails=0
for banc in adminv5 adminf2r adminv6b admin1412; do
	out=$(bash "$H/../$banc-banc/run.sh" "$T/repo" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^banc $banc : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -15
		echo "banc admin1612 coupé : $banc arrêté avant la fin"
		fails=$((fails + 1))
		continue
	fi
	printf '%s\n' "$out" | grep -E "ÉCHEC" || true
	echo "  (coupé) $line"
	t=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	total=$((total + t)); fails=$((fails + f))
done
echo "banc admin1612 coupé : $total vérification(s), $fails échec(s)"
[ "$fails" -eq 0 ]

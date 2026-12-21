#!/usr/bin/env bash
# Banc prodreset, passe coupée côté client (N9, Cantin 21/12) : le banc adminf2r d'avant (tests.f2r.luau.avant-n9) tourne sur une
# copie de src où ProdProfileReset et ProdProfileResetDev sont à false : preuve que, coupé, la fenêtre RESET est celle d'avant.
# Coupé côté serveur : run.sh (passes prodcoupe et coupe). Modèle : tools/ironix/bancs/vitreferme-banc/coupe.sh.
#   bash coupe.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
REPO="${1:-/c/StealAShop}"; REPO="${REPO%/src}"
if command -v cygpath >/dev/null 2>&1; then REPO="$(cygpath -u "$REPO")"; fi
if ! grep -q "ProdProfileReset = " "$REPO/src/shared/Config/Features.luau" 2>/dev/null; then
	echo "banc prodreset coupé : SAUTÉ, pas d'interrupteur ProdProfileReset : 0 vérification(s), 0 échec(s)"; exit 0
fi
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
mkdir -p "$T/repo/tools/clement"
cp -r "$REPO/src" "$T/repo/src"
cp "$REPO/tools/clement/f2r_ui_admin_pret.luau" "$T/repo/tools/clement/" 2>/dev/null
cp -r "$H/../adminf2r-banc" "$T/banc"
cp "$T/banc/tests.f2r.luau.avant-n9" "$T/banc/tests.f2r.luau"
F="$T/repo/src/shared/Config/Features.luau"
perl -pi -e 's/^(\s)ProdProfileReset(Dev)? = true,/$1ProdProfileReset$2 = false,/' "$F"
if grep -qE "^\sProdProfileReset(Dev)? = true," "$F"; then echo "banc prodreset coupé : pas coupé : 0 vérification(s), 1 échec(s)"; exit 1; fi
out=$(bash "$T/banc/run.sh" "$T/repo" 2>&1)
printf '%s\n' "$out" | grep -E "ÉCHEC" || true
line=$(printf '%s\n' "$out" | grep -E "^banc adminf2r : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then printf '%s\n' "$out" | tail -15; echo "banc prodreset coupé : 0 vérification(s), 1 échec(s)"; exit 1; fi
echo "banc prodreset coupé : ${line#banc adminf2r : }"
[ "$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')" -eq 0 ]

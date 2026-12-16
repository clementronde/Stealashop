#!/usr/bin/env bash
# Passe coupée de grosobjets (Cantin 16/12, modèle vitreferme-banc/coupe.sh) : le banc d'avant, bigprompt-banc dans sa
# version d'avant (bigprompt-banc/tests.luau.avant-grosobjets : face d'une boîte de 640 studs acceptée), tourne sur une
# copie de src où Features.HugeGrabNearFoot et HugeGrabNearFootDev sont à false : preuve que, coupé, rien ne change.
# Allumé : grosobjets-banc/run.sh (ses sections 3 et 4 vérifient aussi le coupé dans le même arbre).
#   bash coupe.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
REPO="${1:-/c/StealAShop}"; REPO="${REPO%/src}"
BP="$H/../bigprompt-banc"
F="$REPO/src/shared/Config/Features.luau"
[ -f "$BP/tests.luau.avant-grosobjets" ] || { echo "grosobjets coupe : bigprompt-banc/tests.luau.avant-grosobjets introuvable : 0 vérification(s), 1 échec(s)"; exit 1; }
# Arbre d'avant (sans l'interrupteur) : le banc d'avant tel quel.
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
mkdir -p "$T/banc"
cp "$BP/run.sh" "$T/banc/run.sh"
cp "$BP/tests.luau.avant-grosobjets" "$T/banc/tests.luau"
if ! grep -q "HugeGrabNearFoot = " "$F" 2>/dev/null; then
	bash "$T/banc/run.sh" "$REPO"
	exit $?
fi
mkdir -p "$T/repo"
cp -r "$REPO/src" "$T/repo/src"
if [ -f "$REPO/.git" ]; then cp "$REPO/.git" "$T/repo/.git"; elif [ -d "$REPO/.git" ]; then echo "gitdir: $(cd "$REPO/.git" && pwd)" > "$T/repo/.git"; fi
for p in tools/ironix/commun tools/ironix/sortie-v1-candidate.changements.tsv; do
	if [ -e "$REPO/$p" ]; then mkdir -p "$T/repo/$(dirname "$p")" && cp -r "$REPO/$p" "$T/repo/$p"; fi
done
perl -0pi -e 's/^(\s)HugeGrabNearFoot = true,/$1HugeGrabNearFoot = false,/m; s/^(\s)HugeGrabNearFootDev = true,/$1HugeGrabNearFootDev = false,/m' "$T/repo/src/shared/Config/Features.luau"
grep -qE "^\sHugeGrabNearFoot(Dev)? = true," "$T/repo/src/shared/Config/Features.luau" \
	&& { echo "grosobjets coupe : HugeGrabNearFoot pas coupé : 0 vérification(s), 1 échec(s)"; exit 1; }
grep -qE "^\sHugeGrabNearFootDev = false," "$T/repo/src/shared/Config/Features.luau" \
	|| { echo "grosobjets coupe : HugeGrabNearFootDev introuvable : 0 vérification(s), 1 échec(s)"; exit 1; }
bash "$T/banc/run.sh" "$T/repo"

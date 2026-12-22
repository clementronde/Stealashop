#!/usr/bin/env bash
# Vitre qui se referme avec quelqu'un dedans (Cantin 12/12) : un banc d'avant qui suppose que la porte cassée d'une boutique
# de joueur attend que son intrus sorte (l605 : Dan reste dedans plus de 30 s après la casse) tourne sur une copie de src où
# Features.ShopGlassRebuildWithInside et ShopGlassRebuildWithInsideDev sont remis à false : preuve que, coupé, rien ne
# change. Allumé : vitreferme-banc/run.sh.
#   bash coupe.sh <entrée du banc, relative au dossier des notes de bancs> [racine du dépôt]
set -u
ENTREE="$1"
REPO="${2:-/c/StealAShop}"; REPO="${REPO%/src}"
NOTES="${NOTES_BANCS:-}"
if [ -z "$NOTES" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"; command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && NOTES="$d"; done
fi
[ -f "$NOTES/$ENTREE" ] || { echo "vitreferme coupe : entrée $ENTREE introuvable : 0 vérification(s), 1 échec(s)"; exit 1; }
F="$REPO/src/shared/Config/Features.luau"
# Arbre d'avant (sans l'interrupteur) : le banc tel quel.
grep -q "ShopGlassRebuildWithInside = " "$F" 2>/dev/null || exec bash "$NOTES/$ENTREE" "$REPO"
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
mkdir -p "$T/repo"
cp -r "$REPO/src" "$T/repo/src"
if [ -f "$REPO/.git" ]; then cp "$REPO/.git" "$T/repo/.git"; elif [ -d "$REPO/.git" ]; then echo "gitdir: $(cd "$REPO/.git" && pwd)" > "$T/repo/.git"; fi
for p in tools/ironix/commun tools/ironix/sortie-v1-candidate.changements.tsv; do
	if [ -e "$REPO/$p" ]; then mkdir -p "$T/repo/$(dirname "$p")" && cp -r "$REPO/$p" "$T/repo/$p"; fi
done
perl -0pi -e 's/^(\s)ShopGlassRebuildWithInside = true,/$1ShopGlassRebuildWithInside = false,/m; s/^(\s)ShopGlassRebuildWithInsideDev = true,/$1ShopGlassRebuildWithInsideDev = false,/m' "$T/repo/src/shared/Config/Features.luau"
grep -qE "^\sShopGlassRebuildWithInside(Dev)? = true," "$T/repo/src/shared/Config/Features.luau" \
	&& { echo "vitreferme coupe : ShopGlassRebuildWithInside pas coupé : 0 vérification(s), 1 échec(s)"; exit 1; }
# 22/12 : COUPE_PLUS="X Y" coupe en plus X, XDev, Y, YDev sur la copie (une décision postérieure au banc rejoué).
for x in ${COUPE_PLUS:-}; do
	x="$x" perl -0pi -e 's/^(\s)\Q$ENV{x}\E(Dev)? = true,/$1$ENV{x}$2 = false,/mg' "$T/repo/src/shared/Config/Features.luau"
	[ "$(grep -cE "^\s$x(Dev)? = false," "$T/repo/src/shared/Config/Features.luau")" = 2 ] \
		|| { echo "vitreferme coupe : $x et ${x}Dev pas coupés : 0 vérification(s), 1 échec(s)"; exit 1; }
done
bash "$NOTES/$ENTREE" "$T/repo"

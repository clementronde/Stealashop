#!/usr/bin/env bash
# Like de la boutique du bot (Cantin 17/12, L-929 point 10) : le banc d'avant des likes (likes-banc) tourne sur une copie de
# src où Features.ShopLikesBot et ShopLikesBotDev sont remis à false : preuve que, coupé, rien ne change. Allumé :
# likesbot-banc/run.sh (passes on et off).
#   bash coupe.sh [racine du dépôt]
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
REPO="${1:-/c/StealAShop}"; REPO="${REPO%/src}"
F="$REPO/src/shared/Config/Features.luau"
# Arbre d'avant (sans l'interrupteur) : le banc tel quel.
grep -q "ShopLikesBot = " "$F" 2>/dev/null || exec bash "$ME/../likes-banc/run.sh" "$REPO"
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
mkdir -p "$T/repo"
cp -r "$REPO/src" "$T/repo/src"
perl -0pi -e 's/^(\s)ShopLikesBot = true,/$1ShopLikesBot = false,/m; s/^(\s)ShopLikesBotDev = true,/$1ShopLikesBotDev = false,/m' "$T/repo/src/shared/Config/Features.luau"
grep -qE "^\sShopLikesBot(Dev)? = true," "$T/repo/src/shared/Config/Features.luau" \
	&& { echo "likesbot coupe : ShopLikesBot pas coupé : 0 vérification(s), 1 échec(s)"; exit 1; }
bash "$ME/../likes-banc/run.sh" "$T/repo"

#!/usr/bin/env bash
# Banc l894, passe coupée (Cantin 14/12, Features.CrateEachReveal ; L-894, Features.UnboxChestV5) : un banc d'avant qui suppose
# qu'un lot de la caisse exclusive ne joue qu'une ouverture (la plus rare) et envoie les messages des autres objets à sa fin
# (a294, a297) tourne sur une copie de src où CrateEachReveal, CrateEachRevealDev, UnboxChestV5 et UnboxChestV5Dev sont
# remis à false : preuve que, coupé, rien ne change. Allumé : l894-banc/run.sh (tests-caisse.luau).
#   bash coupe.sh <entrée du banc, relative au dossier des notes de bancs> [racine du dépôt]
set -u
ENTREE="$1"
REPO="${2:-/c/StealAShop}"; REPO="${REPO%/src}"
NOTES="${NOTES_BANCS:-}"
if [ -z "$NOTES" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"; command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && NOTES="$d"; done
fi
[ -f "$NOTES/$ENTREE" ] || { echo "l894 coupe : entrée $ENTREE introuvable : 0 vérification(s), 1 échec(s)"; exit 1; }
F="$REPO/src/shared/Config/Features.luau"
# Arbre d'avant (sans les interrupteurs) : le banc tel quel.
grep -q "CrateEachReveal = " "$F" 2>/dev/null || exec bash "$NOTES/$ENTREE" "$REPO"
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
mkdir -p "$T/repo"
cp -r "$REPO/src" "$T/repo/src"
if [ -f "$REPO/.git" ]; then cp "$REPO/.git" "$T/repo/.git"; elif [ -d "$REPO/.git" ]; then echo "gitdir: $(cd "$REPO/.git" && pwd)" > "$T/repo/.git"; fi
for p in tools/ironix/commun tools/ironix/profil-lancement.pl tools/ironix/profil-lancement.exceptions.tsv tools/ironix/sortie-v1-candidate.changements.tsv; do
	if [ -e "$REPO/$p" ]; then mkdir -p "$T/repo/$(dirname "$p")" && cp -r "$REPO/$p" "$T/repo/$p"; fi
done
perl -0pi -e 's/^(\s)CrateEachReveal = true,/$1CrateEachReveal = false,/m; s/^(\s)CrateEachRevealDev = true,/$1CrateEachRevealDev = false,/m; s/^(\s)UnboxChestV5 = true,/$1UnboxChestV5 = false,/m; s/^(\s)UnboxChestV5Dev = true,/$1UnboxChestV5Dev = false,/m' "$T/repo/src/shared/Config/Features.luau"
grep -qE "^\s(CrateEachReveal|UnboxChestV5)(Dev)? = true," "$T/repo/src/shared/Config/Features.luau" \
	&& { echo "l894 coupe : interrupteurs pas coupés : 0 vérification(s), 1 échec(s)"; exit 1; }
bash "$NOTES/$ENTREE" "$T/repo"

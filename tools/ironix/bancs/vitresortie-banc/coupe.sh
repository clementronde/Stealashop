#!/usr/bin/env bash
# Vitre traversable en sortant (Cantin 11/12) : un banc d'avant qui attend la téléportation hors d'une boutique à la porte
# intacte (sortie « Only the owner… », DoorBack à la reconstruction ; a468, a483) tourne sur une copie de src où
# Features.ShopGlassExitThroughDev est remis à false : preuve que, coupé, rien ne change. Allumé : vitresortie-banc.
#   bash coupe.sh <entrée du banc, relative au dossier des notes de bancs> [racine du dépôt]
set -u
ENTREE="$1"
REPO="${2:-/c/StealAShop}"; REPO="${REPO%/src}"
NOTES="${NOTES_BANCS:-}"
if [ -z "$NOTES" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"; command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && NOTES="$d"; done
fi
[ -f "$NOTES/$ENTREE" ] || { echo "vitresortie coupe : entrée $ENTREE introuvable : 0 vérification(s), 1 échec(s)"; exit 1; }
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
mkdir -p "$T/repo"
cp -r "$REPO/src" "$T/repo/src"
if [ -f "$REPO/.git" ]; then cp "$REPO/.git" "$T/repo/.git"; elif [ -d "$REPO/.git" ]; then echo "gitdir: $(cd "$REPO/.git" && pwd)" > "$T/repo/.git"; fi
for p in tools/ironix/commun tools/ironix/profil-lancement.pl tools/ironix/profil-lancement.exceptions.tsv; do
	if [ -e "$REPO/$p" ]; then mkdir -p "$T/repo/$(dirname "$p")" && cp -r "$REPO/$p" "$T/repo/$p"; fi
done
perl -0pi -e 's/^(\s)ShopGlassExitThroughDev = true,/$1ShopGlassExitThroughDev = false,/m or die "introuvable\n"' "$T/repo/src/shared/Config/Features.luau" \
	|| { echo "vitresortie coupe : ShopGlassExitThroughDev introuvable : 0 vérification(s), 1 échec(s)"; exit 1; }
bash "$NOTES/$ENTREE" "$T/repo"

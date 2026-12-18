#!/usr/bin/env bash
# Pose automatique au rez-de-chaussée (Cantin 18/12, Features.AutoFloorPlace) coupée : un banc d'avant de la pose au sol
# (clicpose : pose sous les pieds avec ClickToPlace ; etagepose : pose à l'étage ; l755p4 : visée en dézoomant) tourne sur
# une copie de src où AutoFloorPlace et AutoFloorPlaceDev sont remis à false : preuve que, coupé, rien ne change. Allumé :
# poseauto-banc/run.sh (le module) ; ces bancs supposent la pose d'avant, ils passent tous par ici.
#   bash coupe.sh <entrée du banc : relative au dépôt, sinon au dossier des notes de bancs> [racine du dépôt] [arguments…]
set -u
ENTREE="$1"
REPO="${2:-/c/StealAShop}"; REPO="${REPO%/src}"
shift 2 2>/dev/null || shift $#
NOTES="${NOTES_BANCS:-}"
if [ -z "$NOTES" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"; command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && NOTES="$d"; done
fi
if [ -f "$REPO/$ENTREE" ]; then SCRIPT="$REPO/$ENTREE"
elif [ -f "$NOTES/$ENTREE" ]; then SCRIPT="$NOTES/$ENTREE"
else echo "poseauto coupe : entrée $ENTREE introuvable : 0 vérification(s), 1 échec(s)"; exit 1; fi
F="$REPO/src/shared/Config/Features.luau"
# Arbre d'avant (sans l'interrupteur) : le banc tel quel.
grep -q "AutoFloorPlace = " "$F" 2>/dev/null || exec bash "$SCRIPT" "$REPO" "$@"
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
mkdir -p "$T/repo"
cp -r "$REPO/src" "$T/repo/src"
if [ -f "$REPO/.git" ]; then cp "$REPO/.git" "$T/repo/.git"; elif [ -d "$REPO/.git" ]; then echo "gitdir: $(cd "$REPO/.git" && pwd)" > "$T/repo/.git"; fi
for p in tools/ironix/commun tools/ironix/sortie-v1-candidate.changements.tsv; do
	if [ -e "$REPO/$p" ]; then mkdir -p "$T/repo/$(dirname "$p")" && cp -r "$REPO/$p" "$T/repo/$p"; fi
done
perl -0pi -e 's/^(\s)AutoFloorPlace = true,/$1AutoFloorPlace = false,/m; s/^(\s)AutoFloorPlaceDev = true,/$1AutoFloorPlaceDev = false,/m' "$T/repo/src/shared/Config/Features.luau"
grep -qE "^\sAutoFloorPlace(Dev)? = true," "$T/repo/src/shared/Config/Features.luau" \
	&& { echo "poseauto coupe : AutoFloorPlace pas coupé : 0 vérification(s), 1 échec(s)"; exit 1; }
bash "$SCRIPT" "$T/repo" "$@"

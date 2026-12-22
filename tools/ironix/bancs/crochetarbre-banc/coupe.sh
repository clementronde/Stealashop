#!/usr/bin/env bash
# Passe coupée du crochetage dans l'arbre (L-941, lot L ; Features.LockpickSkill / LockpickSkillDev ; modèle
# v22fixes-banc/coupe.sh) : un banc d'avant tourne sur une copie de src où LockpickSkill et LockpickSkillDev sont remis à
# false : preuve que, coupé, Box Luck et le crochetage pour tous restent exactement comme avant (bancs crochetage, a476,
# a486, qui vérifient Box Luck ou la série dans le jeu DEV). Allumé : crochetarbre-banc/run.sh.
#   bash coupe.sh <entrée du banc> [racine du dépôt]
#   entrée : relative au dossier des notes de bancs (a584-bancs/a476.sh), ou « depot: » + chemin dans le dépôt
#            (depot:tools/ironix/bancs/v22fixes-banc/crochetage-coupe.sh)
set -u
ENTREE="$1"
REPO="${2:-/c/StealAShop}"; REPO="${REPO%/src}"
NOTES="${NOTES_BANCS:-}"
if [ -z "$NOTES" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"; command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && NOTES="$d"; done
fi
case "$ENTREE" in
depot:*) SCRIPT_REL="${ENTREE#depot:}"; IN_REPO=1 ;;
*) SCRIPT_REL="$ENTREE"; IN_REPO=0 ;;
esac
if [ "$IN_REPO" = 1 ]; then SCRIPT="$REPO/$SCRIPT_REL"; else SCRIPT="$NOTES/$SCRIPT_REL"; fi
[ -f "$SCRIPT" ] || { echo "crochetarbre coupe : entrée $ENTREE introuvable : 0 vérification(s), 1 échec(s)"; exit 1; }
F="$REPO/src/shared/Config/Features.luau"
# Arbre d'avant (sans l'interrupteur) : le banc tel quel.
grep -q "LockpickSkill = " "$F" 2>/dev/null || exec bash "$SCRIPT" "$REPO"
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
mkdir -p "$T/repo"
cp -r "$REPO/src" "$T/repo/src"
if [ -f "$REPO/.git" ]; then cp "$REPO/.git" "$T/repo/.git"; elif [ -d "$REPO/.git" ]; then echo "gitdir: $(cd "$REPO/.git" && pwd)" > "$T/repo/.git"; fi
for p in tools/ironix/commun tools/ironix/sortie-v1-candidate.changements.tsv tools/ironix/bancs/v22fixes-banc tools/ironix/bancs/notes/bancs-rouges-2212 "$(dirname "$SCRIPT_REL")"; do
	if [ "$IN_REPO" = 1 ] || [ "$p" != "$(dirname "$SCRIPT_REL")" ]; then
		if [ -e "$REPO/$p" ] && [ ! -e "$T/repo/$p" ]; then mkdir -p "$T/repo/$(dirname "$p")" && cp -r "$REPO/$p" "$T/repo/$p"; fi
	fi
done
perl -0pi -e 's/^(\s)LockpickSkill = true,/$1LockpickSkill = false,/m; s/^(\s)LockpickSkillDev = true,/$1LockpickSkillDev = false,/m' "$T/repo/src/shared/Config/Features.luau"
grep -qE "^\sLockpickSkill(Dev)? = true," "$T/repo/src/shared/Config/Features.luau" \
	&& { echo "crochetarbre coupe : LockpickSkill pas coupé : 0 vérification(s), 1 échec(s)"; exit 1; }
grep -qE "^\sLockpickSkillDev = false," "$T/repo/src/shared/Config/Features.luau" \
	|| { echo "crochetarbre coupe : LockpickSkillDev introuvable : 0 vérification(s), 1 échec(s)"; exit 1; }
if [ "$IN_REPO" = 1 ]; then bash "$T/repo/$SCRIPT_REL" "$T/repo"; else bash "$SCRIPT" "$T/repo"; fi

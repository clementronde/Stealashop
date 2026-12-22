#!/usr/bin/env bash
# Passe coupée des corrections de l'ouverture (L-932 / L-935, Features.UnboxV22Fixes / UnboxV22FixesDev ; modèle
# lockpicktiming-banc/coupe.sh) : un banc d'avant tourne sur une copie de src où UnboxV22Fixes et UnboxV22FixesDev sont
# remis à false : preuve que, coupé, rien ne change. Allumé : v22fixes-banc/run.sh.
#   bash coupe.sh <entrée du banc> [racine du dépôt]
#   entrée : relative au dossier des notes de bancs (crochetage-banc/run.sh), ou « depot: » + chemin dans le dépôt
#            (depot:tools/ironix/bancs/l749-banc/run.sh)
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
[ -f "$SCRIPT" ] || { echo "v22fixes coupe : entrée $ENTREE introuvable : 0 vérification(s), 1 échec(s)"; exit 1; }
F="$REPO/src/shared/Config/Features.luau"
# Arbre d'avant (sans l'interrupteur) : le banc tel quel.
grep -q "UnboxV22Fixes = " "$F" 2>/dev/null || exec bash "$SCRIPT" "$REPO"
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
mkdir -p "$T/repo"
cp -r "$REPO/src" "$T/repo/src"
if [ -f "$REPO/.git" ]; then cp "$REPO/.git" "$T/repo/.git"; elif [ -d "$REPO/.git" ]; then echo "gitdir: $(cd "$REPO/.git" && pwd)" > "$T/repo/.git"; fi
for p in tools/ironix/commun tools/ironix/sortie-v1-candidate.changements.tsv "$(dirname "$SCRIPT_REL")"; do
	if [ "$IN_REPO" = 1 ] || [ "$p" != "$(dirname "$SCRIPT_REL")" ]; then
		if [ -e "$REPO/$p" ]; then mkdir -p "$T/repo/$(dirname "$p")" && cp -r "$REPO/$p" "$T/repo/$p"; fi
	fi
done
perl -0pi -e 's/^(\s)UnboxV22Fixes = true,/$1UnboxV22Fixes = false,/m; s/^(\s)UnboxV22FixesDev = true,/$1UnboxV22FixesDev = false,/m' "$T/repo/src/shared/Config/Features.luau"
# L-953 suite QTE (UnboxV29Qte : le film attend la fin du résultat de la roue, StoreHeistService.Pick.FilmHold) : les bancs
# d'avant lisent le tirage dans l'instant de la fin de la série ; coupé ici aussi (comme avant). Allumé : crochetfilm-banc/run.sh.
perl -0pi -e 's/^(\s)UnboxV29Qte(Dev)? = true,/$1UnboxV29Qte$2 = false,/mg' "$T/repo/src/shared/Config/Features.luau"
# LockpickSnap (Cantin 21/12 : borne de l'heure d'appui 0,7 s) : les bancs d'avant attendent 0,3 s ; allumé : crochetsnap-banc.
perl -0pi -e 's/^(\s)LockpickSnap(Dev)? = true,/$1LockpickSnap$2 = false,/mg' "$T/repo/src/shared/Config/Features.luau"
# 22/12 : COUPE_PLUS="X Y" coupe aussi X, XDev, Y et YDev sur la copie (palier plus récent que le banc d'avant).
for x in ${COUPE_PLUS:-}; do
	x="$x" perl -0pi -e 's/^(\s)\Q$ENV{x}\E(Dev)? = true,/$1$ENV{x}$2 = false,/mg' "$T/repo/src/shared/Config/Features.luau"
	[ "$(grep -cE "^\s$x(Dev)? = false," "$T/repo/src/shared/Config/Features.luau")" = 2 ] || { echo "v22fixes coupe : $x pas coupé : 0 vérification(s), 1 échec(s)"; exit 1; }
done
# 22/12 : PROD_COUPE="X Y" remet X et Y (pas leur …Dev) à false sur la copie : l'état d'avant l'alignement PROD = DEV (Cantin
# 17/12, f0cd3ef2) que supposent des bancs d'avant. Le fichier réel doit les avoir à true, sinon 1 échec.
for x in ${PROD_COUPE:-}; do
	grep -qE "^\s$x = true," "$F" || { echo "v22fixes coupe : $x n'est plus à true dans le fichier (Cantin 17/12) : 0 vérification(s), 1 échec(s)"; exit 1; }
	x="$x" perl -0pi -e 's/^(\s)\Q$ENV{x}\E = true,/$1$ENV{x} = false,/m' "$T/repo/src/shared/Config/Features.luau"
done
grep -qE "^\sUnboxV22Fixes(Dev)? = true," "$T/repo/src/shared/Config/Features.luau" \
	&& { echo "v22fixes coupe : UnboxV22Fixes pas coupé : 0 vérification(s), 1 échec(s)"; exit 1; }
grep -qE "^\sUnboxV22FixesDev = false," "$T/repo/src/shared/Config/Features.luau" \
	|| { echo "v22fixes coupe : UnboxV22FixesDev introuvable : 0 vérification(s), 1 échec(s)"; exit 1; }
if [ "$IN_REPO" = 1 ]; then bash "$T/repo/$SCRIPT_REL" "$T/repo"; else bash "$SCRIPT" "$T/repo"; fi

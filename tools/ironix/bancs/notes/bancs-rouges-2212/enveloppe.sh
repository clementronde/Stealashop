#!/usr/bin/env bash
# bancs-rouges-2212 (22/12) : rejoue un banc du dossier des notes (hors dépôt, jamais modifié) avec des corrections gardées ici.
#   1. coupe, sur une copie de src, des interrupteurs plus récents que le banc (X et XDev à false) ;
#   2. si <id>.pl existe, l'applique (perl -0777) au fichier Luau assemblé, juste avant luau.exe : attentes mises à jour avec
#      la décision qui les a changées, ou faux Roblox complété. Le patch pose lui-même PATCH_OK : s'il n'a rien trouvé à
#      changer dans aucun des fichiers lancés, le banc échoue.
#   bash enveloppe.sh <id> <entrée relative au dossier des notes, ou bancs:<chemin sous tools/ironix/bancs>> "<X Y…>" [racine du dépôt ou de src]
set -u
ICI="$(cd "$(dirname "$0")" && pwd)"
ID="$1"; ENTREE="$2"; COUPE="$3"; ARG="${4:-/c/StealAShop}"
REPO="${ARG%/src}"
rate() { echo "bancs-rouges-2212, $ID : $1 : 0 vérification(s), 1 échec(s)"; exit 1; }
NOTES="${NOTES_BANCS:-}"
if [ -z "$NOTES" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"; command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && NOTES="$d"; done
fi
export NOTES_BANCS="$NOTES"
case "$ENTREE" in bancs:*) SCRIPT="$ICI/../../${ENTREE#bancs:}" ;; *) SCRIPT="$NOTES/$ENTREE" ;; esac
[ -f "$SCRIPT" ] || rate "entrée $ENTREE introuvable"
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
CIBLE="$REPO"
if [ -n "$COUPE" ]; then
	CIBLE="$T/repo"
	mkdir -p "$CIBLE/tools/ironix"
	cp -r "$REPO/src" "$CIBLE/src"
	if [ -f "$REPO/.git" ]; then cp "$REPO/.git" "$CIBLE/.git"; elif [ -d "$REPO/.git" ]; then echo "gitdir: $(cygpath -m "$(cd "$REPO/.git" && pwd)")" > "$CIBLE/.git"; fi
	for p in commun sortie-v1-candidate.changements.tsv; do [ -e "$REPO/tools/ironix/$p" ] && cp -r "$REPO/tools/ironix/$p" "$CIBLE/tools/ironix/$p"; done
	F="$CIBLE/src/shared/Config/Features.luau"
	for x in $COUPE; do
		x="$x" perl -0pi -e 's/^(\s)\Q$ENV{x}\E(Dev)? = true,/$1$ENV{x}$2 = false,/mg' "$F"
		grep -qE "^\s$x = false," "$F" || rate "$x introuvable ou pas coupé"
		grep -qE "^\s${x}Dev = true," "$F" && rate "${x}Dev pas coupé"
	done
fi
export REPO_SRC="$CIBLE/src"
ARGF="$CIBLE"; [ "$ARG" != "$REPO" ] && ARGF="$CIBLE/src"
if [ ! -f "$ICI/$ID.pl" ]; then bash "$SCRIPT" "$ARGF"; exit $?; fi
VRAI="$HOME"
mkdir -p "$T/home/.rokit/bin"
{
	echo '#!/usr/bin/env bash'
	echo 'f="$(cygpath -u "$1")"'
	echo "PATCH_OK=\"$T/ok\" perl -0777 -pi \"$ICI/$ID.pl\" \"\$f\" || { echo \"bancs-rouges-2212 : patch $ID en erreur\"; exit 1; }"
	[ -n "${BANCS_ROUGES_DUMP:-}" ] && echo "cp \"\$f\" \"$BANCS_ROUGES_DUMP/$ID.\$(basename \"\$f\")\""
	echo "exec \"$VRAI/.rokit/bin/luau.exe\" \"\$@\""
} > "$T/home/.rokit/bin/luau.exe"
chmod +x "$T/home/.rokit/bin/luau.exe"
HOME="$T/home" bash "$SCRIPT" "$ARGF"
code=$?
[ -f "$T/ok" ] || rate "le patch $ID.pl n'a rien trouvé à changer (banc ou jeu changé : le relire)"
exit $code

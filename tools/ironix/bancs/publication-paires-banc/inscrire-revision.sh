#!/usr/bin/env bash
# F-057 (chantier de fidélité du 16/12) : révision git des scripts dans Shared/Version au moment d'une publication.
#   bash inscrire-revision.sh [dépôt]              écrit Revision = "<commit court> <date du commit>[ +modifs]" dans
#                                                  src/shared/Version.luau (copie de travail, jamais commitée) : Script Sync
#                                                  l'envoie dans la place, qu'on publie ensuite ; « +modifs » si src a des
#                                                  changements non commités (hors Version.luau).
#   bash inscrire-revision.sh --remettre [dépôt]   après la publication : Revision = "?" (état du dépôt).
# Noter la valeur écrite dans la ligne de docs/claude/publications.md. Ne touche que la ligne Revision (fins de ligne gardées).
set -u
MODE="inscrire"
if [ "${1:-}" = "--remettre" ]; then MODE="remettre"; shift; fi
REPO="${1:-$(git rev-parse --show-toplevel 2>/dev/null)}"
[ -n "$REPO" ] || { echo "inscrire-revision.sh : dépôt introuvable" >&2; exit 2; }
F="$REPO/src/shared/Version.luau"
[ -f "$F" ] || { echo "inscrire-revision.sh : $F introuvable" >&2; exit 2; }
grep -qE '^	Revision = "[^"]*",'$'\r''?$' "$F" || { echo "inscrire-revision.sh : ligne « Revision = \"…\", » absente de $F" >&2; exit 2; }
if [ "$MODE" = "remettre" ]; then
	VAL="?"
else
	SHA="$(git -C "$REPO" rev-parse --short=8 HEAD)" || exit 2
	DATE="$(git -C "$REPO" log -1 --format=%cs HEAD)"
	VAL="$SHA $DATE"
	if [ -n "$(git -C "$REPO" status --porcelain -- src ':(exclude)src/shared/Version.luau')" ]; then VAL="$VAL +modifs"; fi
fi
REV="$VAL" perl -i -pe 's/^(\tRevision = ")[^"]*(",\r?)$/$1$ENV{REV}$2/' "$F" || exit 2
echo "Revision = \"$VAL\" écrit dans src/shared/Version.luau"

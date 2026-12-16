#!/usr/bin/env bash
# Contrôle UI-11 avant une publication (F-041 ; docs/claude/chantier-fidelite/PROCEDURE-PROD.md, étapes 5 et 6) :
# chaque écran ou contenu de la place à publier a ses interrupteurs allumés dans la configuration de la publication, et
# aucune clé n'est allumée sans ses prérequis. Lecture seule.
#   bash verifier.sh --place <relevé> [--cles <fichier>]… [--env prod|dev] [--repo <dépôt>]
# Relevé : sortie de releve-place.luau (MCP, mode Edit, sur la place à publier), préfixe « [ReleveUI11] » retiré ou non.
# Configuration : src/shared/Config/Features.luau du dépôt (--repo, défaut : celui de ce script), plus les clés Configs du
# jeu visé. Sans --cles : le registre des clés de docs/claude/publications.md s'il existe (lignes « Feature_X … true|false »,
# les lignes qui contiennent « retirée » ignorées) ; à vérifier : ce registre doit être celui du jeu visé (PROD).
# Code : 0 = publiable pour ce contrôle ; 1 = incohérence (allumer la clé dans la même publication, ou remettre l'ancien
# écran dans la copie publiée) ; 2 = entrée invalide.
set -u
H="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$H/../../../.." && pwd)"
PLACE=""
ENVJ="prod"
CLES=()
while [ $# -gt 0 ]; do
	case "$1" in
		--place) PLACE="$2"; shift 2 ;;
		--cles) CLES+=(--cles "$2"); shift 2 ;;
		--env) ENVJ="$2"; shift 2 ;;
		--repo) REPO="${2%/}"; shift 2 ;;
		*) echo "verifier.sh : argument inconnu : $1" >&2; exit 2 ;;
	esac
done
[ -n "$PLACE" ] && [ -f "$PLACE" ] || { echo "verifier.sh : --place <relevé> manquant ou introuvable" >&2; exit 2; }
if [ ${#CLES[@]} -eq 0 ] && [ -f "$REPO/docs/claude/publications.md" ]; then
	CLES=(--cles "$REPO/docs/claude/publications.md")
	echo "verifier.sh : clés Configs lues dans docs/claude/publications.md"
fi
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT
# Le préfixe du relevé (« [ReleveUI11] ») et les lignes de fin sont retirés.
sed -e 's/\r$//' -e '/^\[ReleveUI11-fin\]/d' -e 's/^\[ReleveUI11\] //' "$PLACE" > "$T/releve.txt"
# Features copié en .txt : sous le lanceur des bancs, un perl lancé sur un .luau passe pour un correctif.
tr -d '\r' < "$REPO/src/shared/Config/Features.luau" > "$T/features.txt" || exit 2
perl "$H/paires.pl" --features "$T/features.txt" --place "$T/releve.txt" --env "$ENVJ" "${CLES[@]}"

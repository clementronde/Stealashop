#!/usr/bin/env bash
# Banc hors Studio de L-738 (10/12 au soir, Clément, validé par Cantin ; Features.DailyJ2J7 / DailyJ2J7Dev) : récompenses
# du jour J2 = colis de la zone 3 (règle Zone3), J7 = objet Légendaire de n'importe quelle zone (règle LegendaryAnyZone).
#   rewards-on    DailyJ2J7 + RewardsV2 (le jeu DEV) : calendrier, J2 zone 3 quelle que soit la référence, J7 toujours
#                 Légendaire dans une zone qui en a (plusieurs zones vues), un seul don par jour, profil gardé après
#                 reconnexion, inventaire plein refusé sans rien noter, textes Day2 / Day7 de UI_Rewards (vrai contrôleur) ;
#   rewards-v1    DailyJ2J7 sans RewardsV2 : J2 et J7 remplacés, les autres jours du calendrier v1 ;
#   rewards-off   RewardsV2 seul (DailyJ2J7 coupé) : calendrier v2 exactement (J2 Épique, J7 NextZone), règles des colis
#                 de zone d'avant inchangées, textes de Clément gardés ;
#   rewards-prod  interrupteurs du fichier (PROD) : calendrier v1 exactement.
#   rewards-group, rewards-groupoff (11/12, Features.GroupJoinGift et DailyJ2OGTitle) : cadeau unique du groupe du studio
#                 (GroupGiftService) et titre OG en plus au J2 ; coupés : rien de lu ni de donné (tests-group.luau).
# Harnais des notes partagées (a598-banc, a150-banc/autres-bancs/a53-banc, a166-banc), retrouvé comme bancs.sh ;
# NOTES=<dossier> pour forcer. Arbre où le lot 1 est allumé en PROD : passe par sortie-lot1-banc/coupe.sh des notes.
#   bash run.sh [racine du dépôt]      VERBOSE=1 : sortie complète
set -u
H="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
export NOTES
if [ -z "${SORTIE_LOT1_COUPE:-}" ] && [ -f "$NOTES/sortie-lot1-banc/coupe.sh" ]; then
	exec bash "$NOTES/sortie-lot1-banc/coupe.sh" "$0" "$@"
fi
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
LABEL="banc j2j7 (L-738 : J2 colis de la zone 3, J7 objet Légendaire de n'importe quelle zone)"
if ! grep -q "DailyJ2J7" "$ROOT/src/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, L-738 pas encore fusionné : 0 vérification(s), 0 échec(s)"
	exit 0
fi
total_checks=0
total_fails=0
add() {
	local l
	l=$(printf '%s\n' "$1" | grep -E "^  [a-z0-9-]+ : [0-9]+ contrôles, [0-9]+ raté\(s\)$" | tail -1)
	if [ -z "$l" ]; then
		total_fails=$((total_fails + 1))
		return
	fi
	total_checks=$((total_checks + $(printf '%s' "$l" | sed -E 's/.*: ([0-9]+) contrôles.*/\1/')))
	total_fails=$((total_fails + $(printf '%s' "$l" | sed -E 's/.*, ([0-9]+) raté.*/\1/')))
}
for s in on v1 off prod group groupoff; do # group, groupoff (11/12) : cadeau du groupe et titre OG du jour 2
	out=$(bash "$H/rewards.sh" "$ROOT" "$s" 2>&1)
	printf '%s\n' "$out"
	add "$out"
done
echo "$LABEL : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))

#!/usr/bin/env bash
# Banc hors Studio de FirstHeistZone et ToolBought (Cantin, 12/12 ; Features.FirstHeistEvent / FirstHeistEventDev,
# ToolBoughtEvent / ToolBoughtEventDev) :
#   rewards-on   FirstHeistEvent allumé (vrais RewardService, UnboxService, DataService… du harnais d'a598) : premier
#                braquage d'une zone envoyé une fois (temps de jeu, Zone du magasin, Rebirths, Origin New), le 2e non,
#                camion / fourgon / rayon d'événement / magasin inconnu / cadeaux (GiveItem) exclus, reconnexion,
#                renaissance simulée (le champ FirstHeists gardé, Rebirths - 1), ancien profil Old avec zones prouvées à -1,
#                profil avec du temps de jeu mais sans braquage New, braquages faits pendant une coupure → Old ;
#   rewards-off  FirstHeistEvent coupé (HeistSecured allumé) : rien d'écrit ni d'envoyé, HeistSecured comme avant ;
#   telem        ToolBought (vrai TelemetryService sur un faux Roblox minimal) : outil acheté → temps de jeu, outil, zone,
#                renaissances ; amélioration ignorée ; GetPlaySeconds ; coupé : rien.
#   static       RebirthService ne touche pas à FirstHeists (la renaissance garde le suivi).
# Harnais des notes partagées (a598-banc, a150-banc/autres-bancs/a53-banc, a166-banc), retrouvé comme bancs.sh ;
# NOTES=<dossier> pour forcer. Arbre où le lot 1 est allumé en PROD : passe par sortie-lot1-banc/coupe.sh des notes.
# Entrée du lanceur à ajouter par le chef :  "firstheist:$REPO/tools/ironix/bancs/firstheist-banc/run.sh:$REPO"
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
LABEL="banc firstheist (FirstHeistZone : premier braquage par zone ; ToolBought : achat d'outil)"
if ! grep -q "FirstHeistEvent" "$ROOT/src/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, FirstHeistEvent pas encore fusionné : 0 vérification(s), 0 échec(s)"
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
for s in on off; do
	out=$(bash "$H/rewards.sh" "$ROOT" "$s" 2>&1)
	printf '%s\n' "$out"
	add "$out"
done
out=$(bash "$H/telem.sh" "$ROOT" 2>&1)
printf '%s\n' "$out"
add "$out"
# La renaissance garde le suivi : RebirthService n'écrit jamais FirstHeists (ses remises à zéro sont champ par champ).
if grep -q "FirstHeists" "$ROOT/src/server/Services/RebirthService.luau"; then
	echo "ÉCHEC RebirthService touche à FirstHeists"
	echo "  static : 1 contrôles, 1 raté(s)"
	add "  static : 1 contrôles, 1 raté(s)"
else
	add "  static : 1 contrôles, 0 raté(s)"
fi
echo "$LABEL : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))

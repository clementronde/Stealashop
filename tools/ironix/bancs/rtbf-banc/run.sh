#!/usr/bin/env bash
# Banc rtbf (audit du 15/12, droit à l'effacement ; Features.RtbfKeysFix / …Dev) : aucune clé de DataStore partagée ne garde
# l'UserId ou le nom d'un joueur, et les lecteurs MAIL et LOG du panneau lisent toujours.
#   F. Vrai FeedbackService (faux Roblox du banc) : clé du jour de Feedback_v1 sans uid allumé, avec uid coupé.
#   J. Vrai AdminService (harnais du banc a98) : AdminLog_v1, ligne d'un admin dans « User_<UserId> » (UserIds posés), sans
#      la cible ; non-admin anonyme dans la clé du jour ; aucune clé ne mêle deux joueurs ; coupé = une clé par jour, comme avant.
#   L. Vrai AdminPanelService (faux serveur du banc adminv6) : LOG lit aussi les clés « User_<UserId> » des admins, MAIL lit les
#      entrées sans uid ; coupé = les clés de jour seules.
# Arbre sans l'interrupteur (base) : les parties tournent quand même et rougissent (ce banc prouve le correctif).
# Passe coupée des bancs d'avant : coupe.sh. Usage : bash run.sh [racine du dépôt]      VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
if command -v cygpath >/dev/null 2>&1; then ROOT="$(cygpath -u "$ROOT")"; fi
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
NAME="banc rtbf"
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
w() { if command -v cygpath >/dev/null 2>&1; then cygpath -w "$1"; else echo "$1"; fi; }
total=0
fails=0
partie() { # $1 = nom de la partie, $2 = fichier luau
	local out line t f
	out=$("$LUAU" "$(w "$2")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^$NAME $1 : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25
		echo "$NAME $1 : arrêté avant la fin (erreur ci-dessus)"
		fails=$((fails + 1))
		return
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; fi
	t=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	total=$((total + t)); fails=$((fails + f))
}
entete() { if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi; echo "SOURCES = {}"; }

# F : boîte aux lettres --------------------------------------------------------------------------------------------------------
{
	entete
	for f in shared/Config/Feedback.luau shared/Config/DeepFreeze.luau server/Services/FeedbackService.luau shared/Config/Features.luau; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"; tr -d '\r' < "$SRC/$f"; printf '\n]==========]\n'
	done
	tr -d '\r' < "$H/tests.feedback.luau"
} > "$T/f.luau"
partie F "$T/f.luau"

# J : journal admin (harnais a98) ------------------------------------------------------------------------------------------------
HARNESS="$H/../notes/a98-banc/harness.luau"
FILES="shared/ItemWeight.luau server/Services/AdminService.luau server/Services/LiveFeaturesService.luau shared/Config/LiveFeatures.luau shared/AdminLists.luau shared/Format.luau shared/Types/Profile.luau shared/Net/Definitions.luau shared/Net/Validate.luau"
for m in Admin Balance Cosmetics DeepFreeze Features Items LiveEvents Boosts Weight Tools Disguise Monetization Mutations Potions Rarities SkillTree Unbox Upgrades Zones; do
	FILES="$FILES shared/Config/$m.luau"
done
{
	entete
	printf '%s\n' $FILES | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
	tr -d '\r' < "$HARNESS"
	tr -d '\r' < "$H/tests.journal.luau"
} > "$T/j.luau"
partie J "$T/j.luau"

# L : lecteurs LOG et MAIL (faux serveur du banc adminv6) -----------------------------------------------------------------------
{
	entete
	for f in shared/Config/Admin.luau shared/Config/Feedback.luau shared/Config/DeepFreeze.luau shared/Config/AdminAbuse.luau shared/Config/LiveFeatures.luau server/Services/AdminPanelService.luau server/Services/AdminSwitchesService.luau; do
		if [ -f "$SRC/$f" ]; then printf 'SOURCES["src/%s"] = [==========[\n' "$f"; tr -d '\r' < "$SRC/$f"; printf '\n]==========]\n'; fi
	done
	tr -d '\r' < "$H/../adminv6-banc/fauxserveur.luau"
	tr -d '\r' < "$H/tests.lecture.luau"
} > "$T/l.luau"
partie L "$T/l.luau"

echo "$NAME : $total vérification(s), $fails échec(s)"
[ "$fails" -eq 0 ]

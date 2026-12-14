#!/usr/bin/env bash
# Banc l791 (12/12, L-791, Clément : admin abuse à thème, EVT-001 ; Features.AdminAbuseThemes / AdminAbuseThemesDev) :
# thème CLOVERFALL (×2 Luck) lancé sur tous les serveurs (format 3 du message, formats 1 et 2 gardés), un seul thème, arrêt
# du thème seul, STOP ALL, fin à l'heure, serveur neuf qui le rejoint ; thèmes coupés : comme avant. Puis les fonctions pures
# d'EventThemeController (mélange de la lumière, thème voulu) et la lecture (grep) du branchement : jamais ClockTime, ni le
# mur de nuit, ni les vigiles dans le décor.
# Harnais : le début du banc adminabuse (faux Roblox, plusieurs serveurs qui partagent MessagingService et MemoryStore),
# recopié jusqu'à sa fonction startMessage, puis tests.luau.
# Usage : bash run.sh <racine du dépôt>      VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
NAME="banc l791"
LUAU="$HOME/.rokit/bin/luau.exe"
HARNESS="$H/../adminabuse-banc/tests.luau"
if [ ! -f "$SRC/client/Controllers/EventThemeController.luau" ]; then
	echo "$NAME : SAUTÉ, pas d'EventThemeController : 0 vérification(s), 0 échec(s)"
	exit 0
fi
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
OUT="$T/l791.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	for f in shared/Config/AdminAbuse.luau shared/Config/LiveEvents.luau shared/Config/DeepFreeze.luau server/Services/AdminAbuseService.luau server/Services/EventService.luau client/Controllers/EventThemeController.luau; do
		printf 'SOURCES["src/%s"] = [==========[\n' "$f"
		tr -d '\r' < "$SRC/$f"
		printf '\n]==========]\n'
	done
	tr -d '\r' < "$HARNESS" | awk '/^local function startMessage/ { exit } { print }'
	tr -d '\r' < "$H/tests.luau"
} > "$OUT"
W="$OUT"
if command -v cygpath >/dev/null 2>&1; then W="$(cygpath -w "$OUT")"; fi
out=$("$LUAU" "$W" 2>&1)
line=$(printf '%s\n' "$out" | grep -E "^$NAME : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then
	printf '%s\n' "$out" | tail -25
	echo "$NAME : arrêté avant la fin (erreur ci-dessus) : 0 vérification(s), 1 échec(s)"
	exit 1
fi
if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true; fi

# Branchement (lu) : chaque contrôle compte pour une vérification.
n=0
k=0
chk() { k=$((k+1)); if grep -q -- "$3" "$SRC/$2"; then [ "${VERBOSE:-}" = "1" ] && echo "ok    lu : $1"; else echo "ÉCHEC lu : $1"; n=$((n+1)); fi; }
nochk() { k=$((k+1)); if grep -q -E -- "$3" "$SRC/$2"; then echo "ÉCHEC lu : $1"; n=$((n+1)); else [ "${VERBOSE:-}" = "1" ] && echo "ok    lu : $1"; fi; }
C=client/Controllers/EventThemeController.luau
chk "Features : AdminAbuseThemes = true (PROD, décision de Cantin du 14/12)" shared/Config/Features.luau '^	AdminAbuseThemes = true,'
chk "Features : AdminAbuseThemesDev = true (DEV)" shared/Config/Features.luau '^	AdminAbuseThemesDev = true,'
nochk "décor : jamais ClockTime" $C 'ClockTime *='
nochk "décor : jamais Brightness, Ambient, OutdoorAmbient de Lighting" $C 'Lighting\.(Brightness|Ambient|OutdoorAmbient) *='
nochk "décor : jamais le mur de nuit ni les vigiles" $C 'NightWall|GuardService|NightPatrol'
chk "décor : Atmosphere de Lighting" $C 'Lighting:FindFirstChildOfClass("Atmosphere")'
chk "décor : ColorCorrection de Lighting" $C 'Lighting:FindFirstChildOfClass("ColorCorrectionEffect")'
chk "décor : retour exact aux valeurs d'avant" $C 'write(state, state.orig)'
chk "décor : la nuit à NightFactor" $C 'num(current.attrs.NightFactor, 0.5)'
chk "décor : appareil faible = lumière seule" $C 'local tintOnly = lowEnd()'
chk "décor : pluie éteinte pendant l'ouverture d'un colis" $C 'not revealing()'
chk "décor : téléphone, émetteurs sans Mobile retirés" $C 'child:GetAttribute("Mobile") ~= true'
chk "AdminController : un bouton par thème" client/Controllers/AdminController.luau 'send("AdminAbuse", nil, AdminAbuse.ThemePrefix .. id'
chk "AdminController : STOP du thème en cours (RunningList)" client/Controllers/AdminController.luau 'table.insert(ids, AdminAbuse.ThemeStopId)'
chk "EventBannerController : nom du thème dans la bannière" client/Controllers/EventBannerController.luau 'setText(gui, "Title", themedTitle(tostring(abuse.BannerTitle)))'
chk "EventBannerController : attributs du thème suivis" client/Controllers/EventBannerController.luau 'name == abuse.ThemeAttribute'
chk "Contract/UI : AdminAbuseSection.ThemeList.Template" shared/Contract/UI.luau 'Path = "AdminAbuseSection.ThemeList.Template", Class = BUTTON, Template = true'
total=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/')
fails=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
total=$((total + k)); fails=$((fails + n))
echo "$NAME : $total vérification(s), $fails échec(s)"
[ "$fails" -eq 0 ]

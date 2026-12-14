#!/usr/bin/env bash
# Banc l797 (12/12, L-797, Clément : boosts d'un admin pour UN joueur ciblé, pour ses vidéos ; Features.AdminTargetBoosts /
# AdminTargetBoostsDev) : méga tirage (prochaine ouverture seulement), méga lock (même verrou du jeu éteint), méga force
# (vitrine PNJ cassée d'un coup), titre de la session. Interrupteur coupé : comme avant.
# Vrais Config/AdminTarget, Config/AdminAbuse, Config/Titles, DeepFreeze, AdminTargetService, PlayerTitleService (via
# loadstring) ; faux Roblox minimal (tests.luau). Puis compilation des gros fichiers touchés et lecture (grep) du branchement.
# Usage : bash run.sh <racine du dépôt>      VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
NAME="banc l797"
LUAU="$HOME/.rokit/bin/luau.exe"
if [ ! -f "$SRC/server/Services/AdminTargetService.luau" ]; then
	echo "$NAME : SAUTÉ, pas d'AdminTargetService : 0 vérification(s), 0 échec(s)"
	exit 0
fi
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
OUT="$T/l797.luau"
COMPILE="server/Services/StoreHeistService.luau server/Services/AdminService.luau client/Controllers/AdminController.luau client/Controllers/Admin/TargetBoosts.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	echo "COMPILE = {}"
	for f in shared/Config/AdminTarget.luau shared/Config/AdminAbuse.luau shared/Config/Titles.luau shared/Config/DeepFreeze.luau server/Services/AdminTargetService.luau server/Services/PlayerTitleService.luau $COMPILE; do
		printf 'SOURCES["src/%s"] = [==========[\n' "$f"
		tr -d '\r' < "$SRC/$f"
		printf '\n]==========]\n'
	done
	for f in $COMPILE; do printf 'table.insert(COMPILE, "src/%s")\n' "$f"; done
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
chk "Features : AdminTargetBoosts = true (PROD, décision de Cantin du 14/12)" shared/Config/Features.luau '^	AdminTargetBoosts = true,'
chk "Features : AdminTargetBoostsDev = true (DEV)" shared/Config/Features.luau '^	AdminTargetBoostsDev = true,'
chk "Config/Admin : MegaLuck (cible)" shared/Config/Admin.luau 'Id = "MegaLuck", Section = "TargetBoost", Target = true'
chk "Config/Admin : MegaLock (cible)" shared/Config/Admin.luau 'Id = "MegaLock", Section = "TargetBoost", Target = true'
chk "Config/Admin : MegaForce (cible)" shared/Config/Admin.luau 'Id = "MegaForce", Section = "TargetBoost", Target = true'
chk "Config/Admin : GiveTitle (cible)" shared/Config/Admin.luau 'Id = "GiveTitle", Section = "TargetBoost", Target = true'
chk "AdminService : handlers des 4 commandes" server/Services/AdminService.luau 'for _, id in { "MegaLuck", "MegaLock", "MegaForce", "GiveTitle" } do'
chk "AdminService : AdminTargetService.Command avec la cible" server/Services/AdminService.luau 'service.Command(call.admin, commandId, call.target, call.value, nonEmpty(call.text))'
chk "AdminService : permises en PROD (le service décide)" server/Services/AdminService.luau 'return true -- L-797 (vidéos) : AdminTargetService décide'
chk "AdminService : toujours au journal" server/Services/AdminService.luau 'logged = true -- L-797'
chk "StoreHeistService : accroche AdminLuckBoost déclarée" server/Services/StoreHeistService.luau '^StoreHeistService.AdminLuckBoost = nil'
chk "StoreHeistService : méga tirage sur un contenu tiré (startReveal)" server/Services/StoreHeistService.luau 'if not adminContent and not imposed and not luckForced and StoreHeistService.AdminLuckBoost ~= nil then'
chk "StoreHeistService : méga tirage sur un rayon d'événement (startOpening)" server/Services/StoreHeistService.luau 'if not (forced and not store.Event) and StoreHeistService.AdminLuckBoost ~= nil then'
chk "PlayerTitleService : AdminGrant" server/Services/PlayerTitleService.luau '^function PlayerTitleService.AdminGrant(player: Player, titleId: string?)'
chk "AdminController : section TargetBoosts branchée avant les onglets" client/Controllers/AdminController.luau 'pcall(TargetBoosts.Bind, current.targetBoosts)'
chk "AdminController : onglet montré ou caché par le serveur" client/Controllers/AdminController.luau 'TargetBoosts.OnAttributeName()'
chk "TargetBoosts : MegaLuck envoyé avec le facteur" client/Controllers/Admin/TargetBoosts.luau 'ctx.send("MegaLuck", factor)'
chk "TargetBoosts : titre donné" client/Controllers/Admin/TargetBoosts.luau 'ctx.send("GiveTitle", nil, chosenTitle)'
chk "Contract/UI : TargetBoostSection.MegaLuckButton facultatif" shared/Contract/UI.luau 'Path = "TargetBoostSection.MegaLuckButton"'
chk "Contract/UI : TargetBoostSection.TitleList.Template" shared/Contract/UI.luau 'Path = "TargetBoostSection.TitleList.Template", Class = BUTTON, Template = true'
total=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/')
fails=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
total=$((total + k)); fails=$((fails + n))
echo "$NAME : $total vérification(s), $fails échec(s)"
[ "$fails" -eq 0 ]

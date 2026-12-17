#!/usr/bin/env bash
# Banc pastilles (14/12, L-875 et fin de L-851 ; Features.BoostPillsAll / BoostPillsAllDev, EventPillsV4Finish / …Dev) :
# chaque boost acheté qui dure (Sleeping Guards, ×3 Luck, ×2 Luck du cadeau, ×2 Cash et ×2 Speed de 30 min) a sa pastille
# tant qu'il dure, retirée à la fin, prolongée par un rachat ; coupé : aucune. Fin de L-851 : icônes de Clément et tailles
# du téléphone sur PC ; coupé : comme avant (le banc l851 tourne aussi sur une copie coupée : coupe.sh).
# Vrais Config/AdminAbuse, LiveEvents, DeepFreeze et EventPillsController (loadstring) ; faux Roblox minimal dans tests.luau
# (repris du banc l851). Les noms d'attributs des boosts sont relus dans les services qui les posent (contrôles « lu »).
# Usage : bash run.sh <racine du dépôt>      VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
NAME="banc pastilles"
LUAU="$HOME/.rokit/bin/luau.exe"
if ! grep -q "BoostPills" "$SRC/shared/Config/LiveEvents.luau" 2>/dev/null; then
	echo "$NAME : SAUTÉ, pas de LiveEvents.BoostPills : 0 vérification(s), 0 échec(s)"
	exit 0
fi
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
OUT="$T/pastilles.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	for f in shared/Config/AdminAbuse.luau shared/Config/LiveEvents.luau shared/Config/DeepFreeze.luau client/Controllers/EventPillsController.luau; do
		printf 'SOURCES["src/%s"] = [==========[\n' "$f"
		tr -d '\r' < "$SRC/$f"
		printf '\n]==========]\n'
	done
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
chk "Features : BoostPillsAll allumé en PROD (alignement du 17/12 tard)" shared/Config/Features.luau 'BoostPillsAll = true,'
chk "Features : BoostPillsAllDev allumé" shared/Config/Features.luau 'BoostPillsAllDev = true,'
chk "Features : EventPillsV4Finish allumé en PROD (alignement du 17/12 tard)" shared/Config/Features.luau 'EventPillsV4Finish = true,'
chk "Features : EventPillsV4FinishDev allumé" shared/Config/Features.luau 'EventPillsV4FinishDev = true,'
chk "Sleeping Guards : GuardsSleepEndsAt posé par Config/Boosts" shared/Config/Boosts.luau 'EndsAtAttribute = "GuardsSleepEndsAt"'
chk "Sleeping Guards : Guard/Sleep écrit l'attribut sur le Workspace" server/Services/Guard/Sleep.luau 'Workspace:SetAttribute(cfg.EndsAtAttribute'
chk "×3 Luck : PersonalLuck (Config/ShelfOpen)" shared/Config/ShelfOpen.luau 'PersonalAttribute = "PersonalLuck",'
chk "×3 Luck : PersonalLuckEndsAt (Config/ShelfOpen)" shared/Config/ShelfOpen.luau 'PersonalEndsAtAttribute = "PersonalLuckEndsAt",'
chk "×3 Luck : MonetizationService écrit la fin sur le joueur" server/Services/MonetizationService.luau 'setAttribute(player, LUCK_V2.PersonalEndsAtAttribute, endsAt)'
chk "cadeau : GiftLuck (OpenLuck)" shared/OpenLuck.luau 'OpenLuck.GiftAttribute = "GiftLuck"'
chk "cadeau : GiftLuckEndsAt (OpenLuck)" shared/OpenLuck.luau 'OpenLuck.GiftEndsAtAttribute = "GiftLuckEndsAt"'
chk "Pastilles : PreferredInput, pas TouchEnabled" client/Controllers/EventPillsController.luau 'PreferredInput'
tests_ok=$(printf '%s\n' "$line" | sed -E "s/^$NAME : ([0-9]+) vérification\(s\), ([0-9]+) échec\(s\)$/\1 \2/")
c=${tests_ok% *}
f=${tests_ok#* }
echo "$NAME : $((c + k)) vérification(s), $((f + n)) échec(s)"
[ $((f + n)) -eq 0 ]

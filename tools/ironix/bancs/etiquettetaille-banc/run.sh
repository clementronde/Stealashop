#!/usr/bin/env bash
# Banc etiquettetaille (Cantin, 17/12 tard ; Features.ItemLabelScale / ItemLabelScaleDev) : l'étiquette au-dessus d'un objet
# (BB_Item exposé ou en main, BB_Carry porté, BB_HeldIncome en main) est ×1 à 10 kg et grandit comme le modèle avec son poids
# (134 kg, 1 000 kg, 10 000 kg en littéraux ; exposé, tenu, porté) ; deux clients voient la même échelle ; coupé = comme avant
# (passe coupée dans tests.luau : ItemLabelScale à false, puis les deux à false ; aucun autre fichier du jeu n'est modifié).
# Vrais modules de src/shared et vrai ItemLabelScaleController (faux arbre script/require, faux Roblox dans tests.luau).
# Usage : bash run.sh <racine du dépôt>      VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
NAME="banc etiquettetaille"
LUAU="$HOME/.rokit/bin/luau.exe"
if [ ! -f "$SRC/client/Controllers/ItemLabelScaleController.luau" ]; then
	echo "$NAME : SAUTÉ, pas d'ItemLabelScaleController : 0 vérification(s), 0 échec(s)"
	exit 0
fi
T="$(mktemp -d)"
trap 'rm -rf "${T:?}"' EXIT
OUT="$T/etiquettetaille.luau"
{
	if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; else echo "VERBOSE = false"; fi
	echo "SOURCES = {}"
	(cd "$SRC" && find shared -name '*.luau' | sort; echo client/Controllers/ItemLabelScaleController.luau) | while read -r f; do
		printf 'SOURCES["%s"] = [==========[\n' "$f"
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

n=0
k=0
chk() { k=$((k+1)); if grep -q -- "$3" "$SRC/$2"; then [ "${VERBOSE:-}" = "1" ] && echo "ok    lu : $1"; else echo "ÉCHEC lu : $1"; n=$((n+1)); fi; }
chk "Features : ItemLabelScale allumé partout (Cantin 17/12)" shared/Config/Features.luau 'ItemLabelScale = true,'
chk "Features : ItemLabelScaleDev allumé" shared/Config/Features.luau 'ItemLabelScaleDev = true,'
chk "client : contrôleurs chargés par le Loader (dossier Controllers)" client/Main.local.luau 'Loader.start(script.Parent:FindFirstChild("Controllers")'
chk "HeldIncomeController : copie nommée HeldIncome dans le Tool (Hud.HeldIncome.Name)" shared/Config/Hud.luau 'Name = "HeldIncome"'
chk "HeldItemService : tag CarriedItem sur le modèle en main" server/Services/HeldItemService.luau 'CollectionService:AddTag(model, HeldItem.CarriedTag)'
chk "CarryService : poids et taille répliqués sur l'objet porté" server/Services/CarryService.luau 'model:SetAttribute(WeightConfig.Attribute, ItemWeight.Sanitize(payload.Weight))'
chk "DisplayService : poids répliqué sur l'objet exposé" server/Services/DisplayService.luau 'display:SetAttribute(WeightConfig.Attribute, weight)'
chk "DisplayService : réduction du présentoir répliquée (FitScale)" server/Services/DisplayService.luau 'display:SetAttribute(WeightConfig.FitScaleAttribute, fit)'
tests_ok=$(printf '%s\n' "$line" | sed -E "s/^$NAME : ([0-9]+) vérification\(s\), ([0-9]+) échec\(s\)$/\1 \2/")
c=${tests_ok% *}
f=${tests_ok#* }
echo "$NAME : $((c + k)) vérification(s), $((f + n)) échec(s)"
[ $((f + n)) -eq 0 ]

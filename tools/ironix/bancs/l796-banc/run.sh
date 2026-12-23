#!/usr/bin/env bash
# Banc l796 (12/12 : L-796 point 1 LockTimeLeft, L-786 point 2 TrailShopOneTab, L-790 points 2 et 4) : lecture statique des
# sources (interrupteurs allumés en PROD et en DEV, branchements, textes). bash run.sh [racine du dépôt]
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; S="$ROOT/src"
total=0; failed=0
chk() { total=$((total+1)); if ! grep -qE -- "$2" "$3"; then failed=$((failed+1)); echo "ECHEC : $1"; fi; }
no() { total=$((total+1)); if grep -qE -- "$2" "$3"; then failed=$((failed+1)); echo "ECHEC : $1"; fi; }
F="$S/shared/Config/Features.luau"
# 23/12 : allumés aussi en PROD depuis le 17/12 (f0cd3ef2, Cantin : « je ne veux plus aucune différence entre dev et prod »).
chk "LockTimeLeft = true (PROD)" "^\s*LockTimeLeft = true," "$F"
chk "LockTimeLeftDev = true" "^\s*LockTimeLeftDev = true," "$F"
chk "TrailShopOneTab = true (PROD)" "^\s*TrailShopOneTab = true," "$F"
chk "TrailShopOneTabDev = true" "^\s*TrailShopOneTabDev = true," "$F"
U="$S/client/Controllers/UnboxController.luau"
chk "invite : Unlocks in" 'Unlocks in \{floorTimeText\(remaining\)\}' "$U"
chk "invite derrière LockTimeLeft" 'lockTimeLeftOn\(\)' "$U"
chk "retour au nom seul" 'else view\.itemName' "$U"
A="$S/client/Controllers/AuraShopController.luau"
chk "onglet Trails masqué derrière TrailShopOneTab" '"TrailShopOneTab"' "$A"
chk "Tabs.TrailsTab masqué" 'guiObject\(current\.gui, "Tabs\.TrailsTab"\)' "$A"
chk "Bubbles PriceText = %d" 'PriceText = "%d"' "$S/shared/Config/Bubbles.luau"
no "Bubbles sans R\$" 'PriceText = "R\$' "$S/shared/Config/Bubbles.luau"
no "Tutorial sans Aura Shop" 'Aura Shop|buy an Aura|aura multiplies' "$S/shared/Config/Tutorial.luau"
no "ShopService FarFromTrailShop sans Aura" 'FarFromTrailShop = "[^"]*Aura' "$S/server/Services/ShopService.luau"
echo "banc l796 : $total vérification(s), $failed échec(s)"
[ "$failed" -eq 0 ]

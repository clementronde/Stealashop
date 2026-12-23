#!/usr/bin/env bash
# Banc bandeaux (L-905, 14/12 : bandeau Next Zone seulement sur le tapis, accroché au HUD ; bandeaux Unlock, BUY = achat
# par le remote serveur ou boutique ouverte sur l'objet). Deux parties :
#   1. règles hors Studio (tests.luau) : Shared/UnlockBannerRules et Controllers/UI/ScrollTo, chargés tels quels (seul
#      « export » est retiré pour les mettre dans une fonction) ;
#   2. lecture des sources : interrupteurs (éteints en PROD, allumés en DEV), branchements, et coupé = comme avant (les
#      chemins neufs ne partent que des interrupteurs ou de OpenOn, que seul UnlockBannerController appelle).
#   bash run.sh [racine du dépôt]
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; S="$ROOT/src"
NAME="banc bandeaux (L-905)"
LUAU="${LUAU:-$HOME/.rokit/bin/luau.exe}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
OUT="$TMP/run.luau"
module() { # $1 = nom de la variable, $2 = fichier de src
	printf 'local %s = (function()\n' "$1"
	sed -e 's/\r$//' -e 's/^--!strict$//' -e 's/^export type /type /' "$S/$2"
	printf '\nend)()\n'
}
{
	module Rules shared/UnlockBannerRules.luau
	module ScrollTo client/Controllers/UI/ScrollTo.luau
	sed -e 's/\r$//' "$H/tests.luau"
} > "$OUT"
w="$OUT"; command -v cygpath >/dev/null 2>&1 && w="$(cygpath -w "$OUT")"
out=$("$LUAU" "$w" 2>&1)
line=$(printf '%s\n' "$out" | grep -E "^[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
if [ -z "$line" ]; then
	printf '%s\n' "$out" | tail -25
	echo "$NAME : arrêté avant la fin (erreur ci-dessus) : 0 vérification(s), 1 échec(s)"
	exit 1
fi
printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true
total=$(printf '%s' "$line" | sed -E 's/^([0-9]+) .*/\1/')
failed=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')

# 2. Sources
chk() { total=$((total+1)); if ! grep -qE -- "$2" "$3"; then failed=$((failed+1)); echo "ÉCHEC : $1"; fi; }
no() { total=$((total+1)); if grep -qE -- "$2" "$3"; then failed=$((failed+1)); echo "ÉCHEC : $1"; fi; }
count() { total=$((total+1)); local n; n=$(grep -rlE -- "$2" "$S" | wc -l); if [ "$n" -ne "$3" ]; then failed=$((failed+1)); echo "ÉCHEC : $1 ($n fichier(s) au lieu de $3)"; fi; }
F="$S/shared/Config/Features.luau"
chk "NextZoneTreadmillOnly = true (PROD, alignement du 17/12 tard)" "^\s*NextZoneTreadmillOnly = true," "$F"
chk "NextZoneTreadmillOnlyDev = true" "^\s*NextZoneTreadmillOnlyDev = true," "$F"
chk "UnlockBannerAction = true (PROD, alignement du 17/12 tard)" "^\s*UnlockBannerAction = true," "$F"
chk "UnlockBannerActionDev = true" "^\s*UnlockBannerActionDev = true," "$F"
G="$S/client/Controllers/TreadmillGoalController.luau"
chk "Next Zone : interrupteur lu" "Features\.NextZoneTreadmillOnly == true or \(Features\.NextZoneTreadmillOnlyDev == true and ProductIds\.IsDev == true\)" "$G"
chk "Next Zone : la règle du banc décide" "Rules\.NextZoneMode\(on, hudMode, localPlayer:GetAttribute\(MACHINE_ATTRIBUTE\), adornee ~= nil\)" "$G"
chk "Next Zone : tapis = TrainingMachine" 'MACHINE_ATTRIBUTE = "TrainingMachine"' "$G"
chk "Next Zone : accroché à UI_HUD" 'HUD_SCREEN = "UI_HUD"' "$G"
chk "Next Zone : descend (Out) à l'entrée" "slideHud\(frame, UDim2\.new\(0\.5, 0, 0, math\.max\(hudTop\(\), low or -math\.huge\)\), HUD_ENTER, Enum\.EasingDirection\.Out" "$G"
chk "Next Zone : remonte à la sortie" "slideHud\(frame, hudAway\(frame\), HUD_LEAVE, Enum\.EasingDirection\.In" "$G"
chk "Next Zone : hors mode HUD, le cadre remonte" 'if mode ~= "Hud" then' "$G"
chk "Next Zone coupé : panneau du tapis comme avant" "local adornee = if on and not hudMode then board\(\) else nil" "$G"
U="$S/client/Controllers/UnlockBannerController.luau"
chk "Unlock : interrupteur" 'SWITCH = "UnlockBannerAction"' "$U"
chk "Unlock : coupé, rien n'est branché" "if not on and view == nil then" "$U"
chk "Unlock : relu au clic" "if not LiveFeatures\.On\(SWITCH\) then" "$U"
chk "Unlock : la règle du banc choisit (coupé)" "return Rules\.Pick\(input\)" "$U"
chk "Unlock : chacun son tour (allumé)" "if LiveFeatures\.On\(TURNS\) then" "$U"
chk "Unlock : tour après le dernier genre montré" "return Rules\.PickTurn\(input, lastKind\)" "$U"
chk "Unlock : dernier genre noté à l'affichage" "lastKind = c\.kind" "$U"
chk "Unlock : interrupteur TURNS" 'TURNS = "BannerTakeTurns"' "$U"
chk "BannerTakeTurns = true (PROD, alignement du 17/12 tard)" "^\s*BannerTakeTurns = true," "$F"
chk "BannerTakeTurnsDev = true" "^\s*BannerTakeTurnsDev = true," "$F"
chk "Unlock : la règle du banc autorise" "Rules\.CanShow\(\{" "$U"
chk "Unlock : BUY tapis = remote BuyItem" 'if Rules\.BuyAction\(c\.kind\) == "Buy" then' "$U"
chk "Unlock : BuyItem avec l'Id seul" "net\.Client\.BuyItem:Fire\(c\.id\)" "$U"
no "Unlock : aucun prix envoyé au serveur" "BuyItem:Fire\([^)]*price" "$U"
chk "Unlock : tapis = Treadmill" 'UPGRADE_ID = "Treadmill"' "$U"
chk "Unlock : arme ou trail = OpenOn" 'sibling\(shopName, "OpenOn"\)' "$U"
chk "Unlock : le niveau obtenu est montré" "bought\(now\)" "$U"
W="$S/client/Controllers/WeaponShopController.luau"
A="$S/client/Controllers/AuraShopController.luau"
chk "armes : OpenOn" "^function WeaponShopController\.OpenOn\(toolId: string\): boolean" "$W"
chk "armes : ouverture puis carte" "applyFocus\(\) -- L-905" "$W"
chk "trails : OpenOn" "^function AuraShopController\.OpenOn\(id: string\): boolean" "$A"
chk "trails : onglet de l'objet" "local wanted = focusTab\(\) -- L-905" "$A"
chk "trails : ouverture puis carte" "applyFocus\(current\) -- L-905" "$A"
count "OpenOn appelé seulement par le bandeau" '"OpenOn"' 1
count "UnlockBannerRules lu par les deux contrôleurs seulement" 'WaitForChild\("UnlockBannerRules"\)' 2
total=$((total+1)); n=$(grep -cE "^\s*focusId = (toolId|id)$" "$W" "$A" | awk -F: '{ s += $2 } END { print s }')
if [ "$n" -ne 2 ]; then failed=$((failed+1)); echo "ÉCHEC : focusId posé ailleurs que dans OpenOn ($n)"; fi
chk "contrat : UI_NextPurchase" 'Name = "UI_NextPurchase"' "$S/shared/Contract/UI.luau"

echo "$NAME : $total vérification(s), $failed échec(s)"
[ "$failed" -eq 0 ]

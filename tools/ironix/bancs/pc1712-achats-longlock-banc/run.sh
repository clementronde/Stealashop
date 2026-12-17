#!/usr/bin/env bash
# Banc pc1712-achats-longlock (17/12 tard, parcours T-884 vérifié par Claude) : le banc longlock (Long Lock ×2, verrou sans
# trou, bouton au sol seulement en bougeant) tel quel, sauf son aide `lock(player)` : depuis le 15/12
# (Features.LockShopServerRange, audit), le serveur n'arme LockShop qu'à sa porte (20 studs) ; longlock, écrit le 14/12,
# envoie LockShop depuis l'apparition (loin de la porte) et lit 59 « verrou de 0 s ». Ici, `lock` pose d'abord le
# personnage à 5 studs devant sa vitre (même point que le banc lockshoprange : x 0, z -44,5 du gabarit), puis envoie
# LockShop. run.sh et le reste de tests.luau : ceux de longlock (lus sur place, jamais modifiés sur le disque).
#   bash run.sh [racine du dépôt] [scénarios…]
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
LL="$ME/../longlock-banc"
[ -f "$LL/run.sh" ] && [ -f "$LL/tests.luau" ] || { echo "banc pc1712-achats-longlock : longlock-banc introuvable : 0 vérification(s), 1 échec(s)"; exit 1; }
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
cp "$LL/run.sh" "$TMP/run.sh"
perl -0pe 's/(local function lock\(player\)\r?\n)(\tfireAs\(player, "LockShop"\))/${1}\tmoveTo(player, (shopOf(player).PrimaryPart.CFrame * CFrame.new(0, -0.15, 0)) * Vector3.new(0, 3, -44.5)) -- pc1712 : à sa porte (LockShopServerRange)\n\tflush()\n${2}/' "$LL/tests.luau" > "$TMP/tests.luau"
if [ "$(grep -c "pc1712 : à sa porte" "$TMP/tests.luau")" != "1" ]; then
	echo "banc pc1712-achats-longlock : aide lock(player) de longlock introuvable ou changée : 0 vérification(s), 1 échec(s)"
	exit 1
fi
bash "$TMP/run.sh" "$@" | sed 's/^banc longlock /banc pc1712-achats-longlock (longlock, lock à sa porte) /'
exit "${PIPESTATUS[0]}"

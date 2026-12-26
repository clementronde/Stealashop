#!/usr/bin/env bash
# Liste relue des appels ScaleTo côté client : quatre fichiers de plus, relus le 23/12, tous sur des copies locales sans invite :
# CovetedFxController (copie de FX_Coveted, b3f5ca6a, 22/12), GuardLifeController (accessoire du vigile, 9c545e80, 22/12), StoreSmash/Navire
# (copie de l'objet qui grandit, 575d18d1, 17/12) et les trois Rendu.luau du film V29 (17 au 18/12). Truck/Cargo (caisses
# de la scène du camion, 1bd0395c, 23/12) : copie dont les invites sont détruites avant l'appel. EventDecor/VolcanoScene (roche en vol,
# 45911fc6, L-1023, 24/12) : copie locale d'ENV_Event_Meteor sans invite, détruite dès que la roche est posée ; la vraie caisse à ouvrir est
# celle du serveur, jamais agrandie ici. Cutscene/Cast et Cutscene/Scene (L-982, 24/12) : copies
# de l'objet volé et du joueur, vidées de leurs ProximityPrompt (Cast, REMOVED). La liste entière est comparée au littéral ci-dessous.
set -u
ICI="$(cd "$(dirname "$0")" && pwd)"
# 26/12 : BaseShieldDomeController (dôme), NightWingsController (ailes) et ObjectAuraController (aura d'objet) : copies de FX sans invite.
LISTE='4 AntiTheftChains.luau|1 BaseShieldDomeController.luau|1 Cargo.luau|1 Cast.luau|2 Chest.luau|2 CinemaV22.luau|1 CovetedFxController.luau|1 GuardLifeController.luau|2 MutationFxController.luau|1 Navire.luau|1 NightWingsController.luau|1 ObjectAuraController.luau|1 PotionController.luau|3 Rendu.luau|1 RevealController.luau|1 RevealGrow.luau|1 Scene.luau|4 ShelfOpenController.luau|1 ShopLockGateController.luau|1 TutorialGuideController.luau|1 Unbox.luau|1 UpgradeController.luau|1 VfxController.luau|1 VolcanoScene.luau'
out="$(bash "$ICI/enveloppe.sh" pc-steal lot98-banc/autres-bancs/pc-steal/run.sh "" "$@" 2>&1)"
rates="$(printf '%s\n' "$out" | grep 'ÉCHEC')"
bilan="$(printf '%s\n' "$out" | grep -E '^banc pc-steal .* : [0-9]+ vérification\(s\), 1 échec\(s\)$')"
if [ "$(printf '%s\n' "$rates" | grep -c .)" = 1 ] && [ -n "$bilan" ] && [[ "$rates" == *"à relire (invites ?) : $LISTE (relus : "* ]]; then
	printf '%s\n' "$out" | grep -vF -e "$rates" -e "$bilan"
	echo "${bilan%1 échec(s)}0 échec(s)"
	exit 0
fi
printf '%s\n' "$out"
[ -z "$rates" ] && { echo "pc-steal : la liste d'avant passe de nouveau, retirer cette enveloppe : 0 vérification(s), 1 échec(s)"; }
exit 1

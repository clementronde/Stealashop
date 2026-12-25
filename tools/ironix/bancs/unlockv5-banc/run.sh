#!/usr/bin/env bash
# Banc unlockv5 (L-1014, Clément 23/12 ; Features.UnlockCardsV5 / UnlockCardsV5Dev) : cartes Unlocked v5 (UI_NextPurchase) :
# image du tapis proposé, valeurs avant et après, valeur seule au-delà de 5 caractères, écart posé par Clément, couleurs du trail, « OWNED! ». Vrais
# UnlockBannerController, Config et Contract ; faux moteur et monde de panneaux1612-banc/tests.luau. Passes on (jeu DEV), prod
# (IsDev faux, Features du dépôt), coupe (les deux à false) ; puis un mutant par règle sur une copie du contrôleur.
#   bash run.sh <racine du dépôt>      VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
CTRL="client/Controllers/UnlockBannerController.luau"
SWITCH="UnlockCardsV5"
NAME="banc unlockv5"
EXTRA="shared"
MUTANTS() {
	mutant "ligne des valeurs cachée" 's/^\tvalues\.row\.Visible = true/\tlocal _ = nil/'
	mutant "puissance sans la fusion des auras" 's/merge\.ToolPower\(tool\)/tool.Power/'
	mutant "arme portée ignorée" 's/local equipped = localPlayer:GetAttribute\(EQUIPPED_TOOL\)/local equipped = nil/'
	mutant "trail porté ignoré" 's/if old then old\.Multiplier else 1/1/'
	mutant "gain du tapis brut" 's/local level, factor = number\(LEVEL\), treadmillFactor\(\)/local level, factor = number(LEVEL), 1/'
	mutant "limite à 6 caractères" 's/VALUE_MAX = 5/VALUE_MAX = 6/'
	mutant "écart ignoré" 's/(TextBounds\.X \/ width) \+ gap/\1/'
	mutant "fond du trail oublié" 's/card\.back\.Color = back$/local _ = back/'
	mutant "texte du trail oublié" 's/gradient\.Color = text/local _ = text/'
	mutant "couleurs pas rendues" 's/^\t\tgradient\.Color = color/\t\tlocal _ = color/'
	mutant "icône des valeurs oubliée" 's/values\.icon\.Image = icon/local _ = icon/'
	mutant "image du tapis porté, pas du proposé" 's/TreadmillShownLevel\(number\(LEVEL\) \+ 1\)$/TreadmillShownLevel(number(LEVEL))/'
	mutant "ancien titre du tapis" 's/"NEW TREADMILL!"/"NEW UPGRADE UNLOCKED!"/'
	mutant "nom sans capitales" 's/string\.upper\(itemName\(c\)\)/itemName(c)/'
	mutant "niveau écrit Lv" 's/"LEVEL %d"/"Lv %d"/'
	mutant "OWNED jamais montré" 's/owned\.Visible = true;/local _ = nil;/'
	mutant "OWNED jamais rangé" 's/card\.owned\.Visible = false/local _ = nil/'
}
. "$H/passes.sh"

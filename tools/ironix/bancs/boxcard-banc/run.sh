#!/usr/bin/env bash
# Banc boxcard (L-1013, Clément 23/12 ; Features.BoxAnnounceCard / BoxAnnounceCardDev) : annonces de colis dans la carte
# UI_Announce.BoxCard. Vrais Shared/Announce (le texte du serveur), AnnounceController, UI/TopSlot, Config et Contract ; faux
# moteur et monde de panneaux1612-banc/tests.luau (sa partie « Faux Roblox » et « Monde », lue telle quelle), horloge à nous.
# Passes on (jeu DEV), prod (IsDev faux, Features du dépôt), coupe (les deux à false) ; puis un mutant par règle sur une copie
# d'AnnounceController : la passe « on » doit échouer.
#   bash run.sh <racine du dépôt>      VERBOSE=1 : lignes ok
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"; SRC="$ROOT/src"
CTRL="client/Controllers/AnnounceController.luau"
SWITCH="BoxAnnounceCard"
NAME="banc boxcard"
EXTRA="shared client/Controllers/UI/TopSlot.luau"
MUTANTS() {
	mutant "Legendary en doré" 's/Legendary = false, Mythic = true/Legendary = true, Mythic = true/'
	mutant "Mythic sans doré" 's/Mythic = true, Secret/Mythic = false, Secret/'
	mutant "Divin dans la carte" 's/Secret = true \}/Secret = true, Divine = true }/'
	mutant "icône de zone ignorée" 's/cardImage\(`ANNONCE_Z\{zone\}_\{rarity\}`\) or //'
	mutant "zone figée" 's/`ZONE \{zone\}`/"ZONE 6"/'
	mutant "bandeau laissé visible" 's/^(\t\t\t)bannerObject\.Visible = false/\1local _ = nil/'
	mutant "bandeau jamais rendu" 's/bannerObject\.Visible = bannerShown/local _ = nil/'
	mutant "carte laissée visible" 's/^\t\tboxCard\.Visible = false/\t\tlocal _ = nil/'
	mutant "entrée du bandeau perdue" 's/^\t\t\tboxCard:SetAttribute.*$//'
	mutant "sortie de l'aube perdue" 's/entry\.Scroll == true and gui\.Parent ~= nil then$/false then/'
	mutant "texte pas remis" 's/^\t\t\trestoreScroll\(state\)/\t\t\tlocal _ = state/'
}
. "$H/passes.sh"

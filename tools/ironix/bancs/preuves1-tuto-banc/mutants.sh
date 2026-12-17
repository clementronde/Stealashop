#!/usr/bin/env bash
# Mutants du banc preuves1-tuto (lot PREUVES-1) : chaque mutation, appliquée à une copie temporaire du dépôt (src et bancs
# utiles), doit faire rougir le banc sur la vérification qui nomme son critère. Le dépôt n'est jamais modifié.
#   bash mutants.sh [racine du dépôt]      code 0 : tous les mutants rouges (attendu)
set -u
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
ok=0; bad=0
mutant() { # mutant <nom> <fichier sous src> <expression perl> <motif de l'ÉCHEC attendu>
	local name="$1" file="$2" expr="$3" want="$4" R="$T/$1" out
	mkdir -p "$R/tools/ironix/bancs/tutov5-banc"
	cp -r "$ROOT/src" "$R/src"
	cp -r "$ROOT/tools/ironix/bancs/preuves1-commun" "$ROOT/tools/ironix/bancs/preuves1-tuto-banc" "$ROOT/tools/ironix/bancs/tutodefend-banc" "$R/tools/ironix/bancs/"
	cp "$ROOT/tools/ironix/bancs/tutov5-banc/pre.luau" "$R/tools/ironix/bancs/tutov5-banc/"
	perl -0pi -e "$expr" "$R/src/$file"
	if cmp -s "$ROOT/src/$file" "$R/src/$file"; then echo "mutant $name : mutation pas appliquée (fichier changé de forme)"; bad=$((bad + 1)); return; fi
	out=$(bash "$R/tools/ironix/bancs/preuves1-tuto-banc/run.sh" "$R" 2>&1)
	if printf '%s\n' "$out" | grep -qE "ÉCHEC.*$want"; then
		echo "mutant $name : ROUGE comme attendu"; printf '%s\n' "$out" | grep "ÉCHEC" | head -4 | sed 's/^/    /'
		ok=$((ok + 1))
	else
		echo "mutant $name : PAS ROUGE (le banc ne voit pas la mutation)"; printf '%s\n' "$out" | tail -8 | sed 's/^/    /'
		bad=$((bad + 1))
	fi
}
# T-776 (1) : la vitrine de la caisse ouvre la fenêtre d'achat à l'entrée dans la zone, même pendant le tuto.
mutant vitrine client/Controllers/ExclusiveShowcaseController.luau 's/if entered and not prime and not Monetization\.TutorialNoPaidOffers\(localPlayer\) then/if entered and not prime then/' "T-776 \(1\) vitrine : l'entrée"
# T-776 (1) : un nouvel appel automatique (fenêtre d'achat du Starter Pack dès l'ouverture de l'offre).
mutant appelneuf client/Controllers/StarterPackOfferController.luau 's/(local function openScreen\(gui: ScreenGui\)\r?\n)/$1\tMarketplaceService:PromptProductPurchase(localPlayer, 1)\n/' "T-776 \(1\) relevé"
# T-776 (2) : la fête du tapis affiche la Speed totale au lieu du gain.
mutant fete client/Controllers/GainController.luau 's/local gain = speed - base/local gain = speed/' "T-776 \(2\) candidate"
# T-813 (1) : le tuto v4 ne saute plus le magasin dont le chrono est fini.
mutant sneak server/Services/TutorialService.luau 's/local skipClosed = auditOn\("TutorialStoreClosedSkip"\) or v4\(\)/local skipClosed = auditOn("TutorialStoreClosedSkip")/' "T-813 \(1\) candidate"
# T-857 (1) : le tuto v5 renvoie SneakIn (GO INSIDE) après la casse.
mutant goinside server/Services/TutorialService.luau 's/if v5\(\) then\r?\n(\t+)return nil, stableBox\(session, store, position\) or breachPoint\(store\), nil, nil/if false then\n$1return nil, stableBox(session, store, position) or breachPoint(store), nil, nil/' "T-857 \(1\) candidate"
# T-501 : l'objet exposé ne ferme plus le tuto aux étapes 1 à 4.
mutant vieux server/Services/TutorialService.luau 's/if session\.step <= STEP_PLACE and next\(data\.Display\) ~= nil then/if false and next(data.Display) ~= nil then/' "T-501 \(a\)"
echo "mutants rouges : $ok, pas rouges ou pas appliqués : $bad"
exit $((bad > 0))

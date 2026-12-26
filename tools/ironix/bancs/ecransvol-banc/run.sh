#!/usr/bin/env bash
# Banc ecransvol (L-1002, L-994 ; Cantin 23/12 ; Features.Revenge, StealWin, WantedList) : les trois écrans de vol de Clément.
# Attentes écrites à la main d'après L-1002 (12 s, 2,5 s, 1 s, 0,25 s, 0,15 s, 19/49/99 R$) ; écrans refaits d'après la place DEV.
#   ecran    vrais TheftScreensController, PlayerView, UiFeelController, WantedController, OfferGate, TopSlot, HudMask, Motion,
#            NotifyController, Net (faux Roblox de bandeau2212) : chaque élément, moments, file, achat, achats fermés, StealWin ;
#   coupe    interrupteurs coupés : rien de branché, la carte ITEM SECURED d'avant ;
#   affiche  UI_Wanted : objet porté, affiche large, « +N », place sous l'alerte de vol (5 tailles d'écran) ;
#   serveur  vrais PvPService, RevengeService et WantedService (faux Roblox d'a32), src tel quel, jeu DEV : offre fermée au vrai
#            prix, aucune fiche ni fenêtre, objet porté envoyé à WANTED ; serveurprod : le même vol en PROD, rien.
#   bash run.sh [racine du dépôt] [parties…]   VERBOSE=1 ; MUTANT=<nom> (mutants.sh)
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASEDIR="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASEDIR="$(cygpath -u "$BASEDIR")"
	for d in "$BASEDIR"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && { NOTES="$d"; break; }; done
fi
ROOT="${1:-$(git -C "$ME" rev-parse --show-toplevel)}"; ROOT="${ROOT%/src}"; shift || true
PARTS="${*:-ecran coupe affiche serveur serveurprod}"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc ecransvol (UI_Revenge, UI_StealWin, UI_Wanted)"
B60="${NOTES:-}/a62-banc/autres-bancs/a60-banc"; A75="${NOTES:-}/a85-banc/autres-bancs/a75-banc"; A32="${NOTES:-}/a37-banc/autres-bancs/a32-banc"
if [ ! -f "$B60/stubs.luau" ] || [ ! -f "$A32/stubs.luau" ]; then echo "$LABEL : faux Roblox introuvable : 0 vérification(s), 1 échec(s)"; exit 1; fi
TMP="$(mktemp -d)"; trap 'rm -rf "${TMP:?}"' EXIT
total=0; failed=0
CLIENT="shared client/Controllers/UI client/Controllers/Escape client/Controllers/HudController.luau client/Controllers/GainController.luau client/Controllers/UiFeelController.luau client/Controllers/NotifyController.luau client/Controllers/WantedController.luau client/Controllers/TheftScreensController.luau"
SERVER="shared client/Controllers/UI server/Services/TheftAlertService.luau server/Services/PvPService.luau server/Services/BatService.luau server/Services/StatsService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/WindowService.luau server/Services/CarryService.luau server/Services/PvP/RobRules.luau server/Services/RevengeService.luau server/Services/WantedService.luau client/Controllers/TheftAlertController.luau client/Controllers/BatController.luau client/Controllers/ShelfBoxController.luau"
sources() {
	(cd "$1" && find $2 -name '*.luau' 2>/dev/null | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
copie() { # <partie> : src, environnement forcé, mutant ; pose COPY
	COPY="$TMP/src-$1"; cp -r "$ROOT/src" "$COPY"
	local F="$COPY/shared/Config/Features.luau" E=Dev
	[ "$1" = serveurprod ] && E=Prod
	perl -pi -e "s/^local ENVIRONMENT: Environment = \"Auto\"/local ENVIRONMENT: Environment = \"$E\"/" "$COPY/shared/Config/ProductIds.luau"
	grep -q "^local ENVIRONMENT: Environment = \"$E\"" "$COPY/shared/Config/ProductIds.luau" || { echo "  $1 : environnement pas posé"; return 1; }
	perl -pi -e 's/^(\tRobuxShop = )false,/${1}true,/; s/^(\tRobbedOneDisplay(?:Dev)? = )true,/${1}false,/' "$F" # RobbedOneDisplay (L-1050) : banc braquee2512
	case "$1" in
	coupe) perl -pi -e 's/^(\t(?:Revenge|StealWin|WantedList)(?:Dev)? = )true,/${1}false,/' "$F" ;;
	serveur*) # 23/12 : produits DEV créés ; ces parties jouent l'achat fermé (Ids à 0 dans la copie). La vraie vente : banc revenge2212.
		perl -pi -e 's/^(\tRevenge[123] = )\d+,/${1}0,/' "$COPY/shared/Config/ProductIds.luau"
		perl -pi -e 's{Id = 37524498(?:56|64|70), Price}{Id = 0, Price}' "$COPY/shared/Config/Monetization.luau" # 26/12 : produits de la PROD créés
		[ "$(grep -cE '^	Revenge[123] = 0,' "$COPY/shared/Config/ProductIds.luau")" = 3 ] || { echo "  $1 : Ids du rachat pas remis à 0"; return 1; }
		perl -pi -e 's/^(\t)(ItemsV3|ItemsPrehistoGreece) = true,/${1}${2} = false,/; s/^(\t(?!Revenge|StealWin|WantedList)\w+Dev = )true,/${1}false,/' "$F" # gestes du banc a32
		# En PROD, l'interrupteur entier allumé : seule la règle « jamais montré si pas vendu » reste.
		[ "$1" = serveurprod ] && perl -pi -e 's/^(\t(?:Revenge|WantedList) = )false,/${1}true,/' "$F" ;;
	esac
	if [ -n "${MUTANT:-}" ]; then perl "$ME/mutant.pl" "$MUTANT" "$COPY" || { echo "  $1 : mutant $MUTANT pas posé"; return 1; }; fi
	return 0
}
joue() {
	local out line c f
	out=$(timeout 300 "$LUAU" "$(cygpath -w "$2")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -20; echo "  $1 : arrêté avant la fin"; failed=$((failed + 1)); return; fi
	if [ "${VERBOSE:-}" = 1 ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to" | head -60; fi
	c=${line%% *}; f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $1 : $c contrôles, $f raté(s)"; total=$((total + c)); failed=$((failed + f))
}
for part in $PARTS; do
	if ! copie "$part"; then failed=$((failed + 1)); continue; fi
	OUT="$TMP/$part.luau"
	case "$part" in
	ecran | coupe | affiche)
		{
			echo "MODE = \"$part\""; [ "${VERBOSE:-}" = 1 ] && echo "VERBOSE = true"
			cat "$B60/stubs.luau" "$B60/ext-motion.luau" "$B60/ext-a60.luau" "$A75/ext-a75.luau"
			tr -d '\r' < "$ME/../bandeau2212-banc/pre.luau"; tr -d '\r' < "$ME/pre.luau"
			sources "$COPY" "$CLIENT"
			cat "$B60/setup.luau" "$B60/setup-a60.luau" "$A75/setup-a75.luau"; tr -d '\r' < "$ME/client.luau"
		} > "$OUT" ;;
	serveur | serveurprod)
		{
			echo "PART = \"$part\""; [ "${VERBOSE:-}" = 1 ] && echo "VERBOSE = true"
			cat "$A32/stubs.luau" "$A32/ext29.luau" "$A32/ext32.luau" "$A32/../stub-anticheat.luau" | sed 's/WalkSpeed = 16 }/WalkSpeed = 16, JumpHeight = 7.2, JumpPower = 50 }/' # personnage complet : CarryWeightPhysics les lit
			sources "$COPY" "$SERVER"; cat "$A32/setup.luau"; tr -d '\r' < "$ME/serveur.luau"
		} > "$OUT"
		perl "$NOTES/a265-banc/etape.pl" "$OUT" ;;
	*) echo "  partie inconnue : $part"; failed=$((failed + 1)); continue ;;
	esac
	joue "$part" "$OUT"
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

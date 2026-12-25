#!/usr/bin/env bash
# Banc offresmoment (Cantin 24/12) : trois propositions d'achat au moment où le joueur bloque. Features.SpeedOfferAllZones,
# WeaponOfferOnFail, DisplayOfferOnFull. Attentes en littéraux ; Config/Features lu tel quel (jeu DEV : allumés ; jeu PROD : coupés).
#   dev       vrais MomentOfferController, UnlockBannerController, HelpInviteController, CashShortController, HudController, OfferGate,
#             HudMask, TopSpace, Motion, AutoOffer, Net (faux Roblox a60 de hautlibre-banc) : chaque moment, ses interdits un par un,
#             une fois par partie et par article, pas assez d'argent, bouton Robux facultatif, carte +4 Displays ;
#   prod      les mêmes, interrupteurs coupés : rien de neuf, l'offre de Speed en zone 2 seule, le bandeau ordinaire d'avant ;
#   boutique  vrai RobuxShopController (faux Roblox a39, écran a208) : la boutique s'arrête sur la carte +4 Displays, et l'achat
#             passe par son clic et le serveur ;
#   serveur   vrais WindowService, InventoryService, DisplayService, ShopService, ToolService, DataService (faux Roblox a53) : à
#             l'échéance du chrono et à « All your displays are full! », l'envoi suit le message ; achat du bandeau ; serveurprod : coupé.
# Mutants : bash mutants.sh (une règle cassée dans une copie de src, par mutant.pl).
#   bash run.sh [racine du dépôt] [parties…]   VERBOSE=1 : lignes ok ; MUTANT=<nom>
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASEDIR="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASEDIR="$(cygpath -u "$BASEDIR")"
	for d in "$BASEDIR"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && { NOTES="$d"; break; }; done
fi
ROOT="${1:-$(git -C "$ME" rev-parse --show-toplevel)}"; ROOT="${ROOT%/src}"; shift || true
PARTS="${*:-dev prod boutique serveur serveurprod}"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc offresmoment (l'achat proposé au moment où le joueur bloque)"
B60="${NOTES:-}/a62-banc/autres-bancs/a60-banc"; A75="${NOTES:-}/a85-banc/autres-bancs/a75-banc"
A39="${NOTES:-}/a164-banc/autres-bancs/a39-banc"; B53="${NOTES:-}/a150-banc/autres-bancs/a53-banc"
if [ ! -f "$B60/stubs.luau" ] || [ ! -f "$A39/stubs.luau" ] || [ ! -f "$B53/stubs.luau" ]; then echo "$LABEL : faux Roblox introuvable : 0 vérification(s), 1 échec(s)"; exit 1; fi
if [ ! -f "$ROOT/src/client/Controllers/MomentOfferController.luau" ]; then echo "$LABEL : SAUTÉ (arbre d'avant MomentOfferController), 0 vérification(s), 0 échec(s)"; exit 0; fi
TMP="$(mktemp -d)"; trap 'rm -rf "${TMP:?}"' EXIT
total=0; failed=0
C=client/Controllers
CLIENT="shared $C/UI $C/HeistController.luau $C/HudController.luau $C/GainController.luau $C/UiFeelController.luau $C/NotifyController.luau $C/UnlockBannerController.luau $C/CashShortController.luau $C/HelpInviteController.luau $C/MomentOfferController.luau"
SHOP="shared $C/UI $C/HudController.luau $C/RobuxShopController.luau $C/CashShortController.luau $C/UnlockBannerController.luau $C/MomentOfferController.luau"
SERVER="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau server/Services/WindowService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
sources() { # <src> <chemins>
	(cd "$1" && find $2 -name '*.luau' 2>/dev/null | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
copie() { # <partie> : src, jeu DEV ou PROD, boutique Robux ouverte, mutant ; pose COPY
	COPY="$TMP/src-$1"; local E=Dev
	case "$1" in prod | serveurprod) E=Prod ;; esac
	cp -r "$ROOT/src" "$COPY"
	perl -pi -e "s/^local ENVIRONMENT: Environment = \"Auto\"/local ENVIRONMENT: Environment = \"$E\"/" "$COPY/shared/Config/ProductIds.luau"
	perl -pi -e 's/^(\tRobuxShop = )false,/${1}true,/' "$COPY/shared/Config/Features.luau"
	if ! grep -q "^local ENVIRONMENT: Environment = \"$E\"" "$COPY/shared/Config/ProductIds.luau" || ! grep -q "^	RobuxShop = true," "$COPY/shared/Config/Features.luau"; then echo "  $1 : copie pas préparée"; failed=$((failed + 1)); return 1; fi
	if [ -n "${MUTANT:-}" ] && ! perl "$ME/mutant.pl" "$MUTANT" "$COPY"; then echo "  $1 : mutant $MUTANT pas posé"; failed=$((failed + 1)); return 1; fi
}
client() { # <src> <mode>
	echo "MODE = \"$2\""; [ "${VERBOSE:-}" = 1 ] && echo "VERBOSE = true"
	cat "$B60/stubs.luau" "$B60/ext-motion.luau" "$B60/ext-a60.luau" "$A75/ext-a75.luau"
	tr -d '\r' < "$ME/../bandeau2212-banc/pre.luau"; tr -d '\r' < "$ME/../ecransvol-banc/pre.luau"; tr -d '\r' < "$ME/../hautlibre-banc/pre.luau"; tr -d '\r' < "$ME/pre.luau"; tr -d '\r' < "$ME/../argentmanque-banc/boutiques.luau"
	sources "$1" "$CLIENT"
	cat "$B60/setup.luau" "$B60/setup-a60.luau" "$A75/setup-a75.luau"; tr -d '\r' < "$ME/client.luau"
}
boutique() { # <src>
	printf -- '--!nocheck\nAM_PASS = "client"\n'; [ "${VERBOSE:-}" = 1 ] && echo "VERBOSE = true"
	cat "$A39/stubs.luau" "$A39/ext29.luau" "$A39/ext38.luau"
	sources "$1" "$SHOP"
	cat "$NOTES/a208-banc/common.luau"; tr -d '\r' < "$ME/../argentmanque-banc/pre.luau"
	cat "$A39/setup.luau"; tr -d '\r' < "$ME/boutique.luau"
}
serveur() { # <src> <mode>
	printf -- '--!nocheck\nMODE = "%s"\n' "$2"; [ "${VERBOSE:-}" = 1 ] && echo "VERBOSE = true"
	cat "$NOTES/a584-banc/pre.luau"
	cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/'
	sources "$1" "$SERVER"
	cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$NOTES/a266-banc/setup266.luau"; tr -d '\r' < "$ME/serveur.luau"
}
for part in $PARTS; do
	copie "$part" || continue
	F="$TMP/$part.luau"
	case "$part" in
	dev | prod) client "$COPY" "$part" > "$F" ;;
	boutique) boutique "$COPY" > "$F"; perl "$NOTES/pc3-lot98-bancs/uis/uis.pl" "$F" || { echo "  $part : uis.pl en échec"; failed=$((failed + 1)); continue; } ;;
	serveur | serveurprod) serveur "$COPY" "$part" > "$F" ;;
	*) echo "  partie inconnue : $part"; failed=$((failed + 1)); continue ;;
	esac
	out="$(timeout 550 "$LUAU" "$(cygpath -w "$F")" 2>&1)"
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -20; echo "  $part : arrêté avant la fin"; failed=$((failed + 1)); continue; fi
	if [ "${VERBOSE:-}" = 1 ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to" | head -60; fi
	c=${line%% *}; f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $part : $c contrôles, $f raté(s)"; total=$((total + c)); failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

#!/usr/bin/env bash
# Banc argentmanque (Cantin 24/12, Features.CashShortOffer / CashShortOfferDev) : un achat en argent du jeu refusé faute d'argent
# ouvre la boutique Robux sur les packs d'argent (Shared/CashShort, CashShortController). Attentes en littéraux.
#   regle        vrai Shared/CashShort seul : ce qui manque, le bon pack, moments interdits, carte présente ou absente, plaques
#                (une fois par passage et par 30 s), envoi du serveur allumé et coupé ;
#   serveur      vrais ShopService, SkillTreeService, GearService et DataService (faux Roblox d'a53) : chaque achat refusé
#                faute d'argent envoie CashShort (montant qui manque, nom) juste après son message ; les autres refus et un achat
#                réussi n'envoient rien ;
#   serveuroff   interrupteur coupé : les mêmes messages, aucun envoi ;
#   client       vrais CashShortController, RobuxShopController, HudMask, Motion (faux Roblox d'a39, écran v2 d'a208) : boutique
#                ouverte sur CashSection, arrêtée sur le pack qui couvre ; moments interdits ; aucune fenêtre d'achat sans clic ;
#   carte        UI_CashShop dans la place (L-1039, 25/12) : la petite boutique (UI/PackShop), seulement les packs qui suffisent, BUY, CLOSE ;
#   clientoff    interrupteur coupé ; ferme (jeu TEST) et bloque (achats fermés sur ce client) : rien ne s'ouvre.
# Mutants : mutants.sh (MUTANT=<nom>, posé sur une copie de src par mutant.pl).
#   bash run.sh [racine du dépôt] [parties…]   VERBOSE=1 : lignes ok
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASEDIR="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASEDIR="$(cygpath -u "$BASEDIR")"
	NOTES=""
	for d in "$BASEDIR"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
ROOT="${1:-$(git -C "$ME" rev-parse --show-toplevel)}"; ROOT="${ROOT%/src}"; shift || true
PARTS="${*:-regle serveur serveuroff client carte clientoff ferme bloque}"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc argentmanque (achat refusé faute d'argent : la boutique s'ouvre sur les packs d'argent)"
P584="$NOTES/a584-banc"; B53="$NOTES/a150-banc/autres-bancs/a53-banc"; H266="$NOTES/a266-banc"
A39="$NOTES/a164-banc/autres-bancs/a39-banc"
if [ ! -f "$A39/stubs.luau" ] || [ ! -f "$B53/stubs.luau" ]; then echo "$LABEL : faux Roblox introuvable ($NOTES) : 0 vérification(s), 1 échec(s)"; exit 1; fi
if ! grep -q "^	CashShortOffer = " "$ROOT/src/shared/Config/Features.luau" 2>/dev/null; then echo "$LABEL : SAUTÉ, pas de Features.CashShortOffer : 0 vérification(s), 0 échec(s)"; exit 0; fi
TMP="$(mktemp -d)"; trap 'rm -rf "${TMP:?}"' EXIT
total=0; failed=0
CLIENT="shared client/Controllers/UI client/Controllers/HudController.luau client/Controllers/RobuxShopController.luau client/Controllers/CashShortController.luau"
SERVER="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau server/Services/SkillTreeService.luau server/Services/GearService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
sources() { # <src> <chemins>
	(cd "$1" && find $2 -name '*.luau' 2>/dev/null | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
copie() { # <nom> <CashShortOffer> : src avec l'interrupteur posé (…Dev coupé : le jeu du banc n'est pas le DEV) et le mutant ; pose COPY
	COPY="$TMP/src-$1"; [ -d "$COPY" ] && return 0
	cp -r "$ROOT/src" "$COPY"
	local F="$COPY/shared/Config/Features.luau"
	perl -pi -e "s/^(\\tCashShortOffer = )(true|false),/\${1}$2,/; s/^(\\tCashShortOfferDev = )true,/\${1}false,/; s/^(\\t(?:RobuxShop|Gear) = )false,/\${1}true,/" "$F"
	if ! grep -q "^	CashShortOffer = $2," "$F" || ! grep -q "^	RobuxShop = true," "$F" || ! grep -q "^	Gear = true," "$F"; then echo "  $1 : interrupteurs pas posés"; failed=$((failed + 1)); return 1; fi
	if [ -n "${MUTANT:-}" ] && ! perl "$ME/mutant.pl" "$MUTANT" "$COPY"; then echo "  $1 : mutant $MUTANT pas posé"; failed=$((failed + 1)); return 1; fi
	return 0
}
regle() { # <src>
	printf -- '--!nocheck\nSOURCE = [==========[\n'; tr -d '\r' < "$1/shared/CashShort.luau"; printf ']==========]\n'
	[ "${VERBOSE:-}" = 1 ] && echo "VERBOSE = true"
	tr -d '\r' < "$ME/regle.luau"
}
client() { # <src> <passe>
	printf -- '--!nocheck\nAM_PASS = "%s"\n' "$2"; [ "${VERBOSE:-}" = 1 ] && echo "VERBOSE = true"
	cat "$A39/stubs.luau" "$A39/ext29.luau" "$A39/ext38.luau"
	sources "$1" "$CLIENT"
	cat "$NOTES/a208-banc/common.luau"; tr -d '\r' < "$ME/pre.luau"; tr -d '\r' < "$ME/boutiques.luau"
	cat "$A39/setup.luau"; tr -d '\r' < "$ME/client.luau"
}
serveur() { # <src> <passe>
	printf -- '--!nocheck\nAM_PASS = "%s"\n' "$2"; [ "${VERBOSE:-}" = 1 ] && echo "VERBOSE = true"
	cat "$P584/pre.luau"
	cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/'
	sources "$1" "$SERVER"
	cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"; tr -d '\r' < "$ME/serveur.luau"
}
joue() { # <étiquette> <fichier>
	local out line c f
	out=$(timeout 300 "$LUAU" "$(cygpath -w "$2")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then printf '%s\n' "$out" | tail -20; echo "  $1 : arrêté avant la fin"; failed=$((failed + 1)); return; fi
	if [ "${VERBOSE:-}" = 1 ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to" | head -80; fi
	c=${line%% *}; f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $1 : $c contrôles, $f raté(s)"; total=$((total + c)); failed=$((failed + f))
}
for part in $PARTS; do
	case "$part" in
	regle) copie on true || continue; regle "$COPY" > "$TMP/$part.luau"; joue "$part" "$TMP/$part.luau" ;;
	serveur) copie on true || continue; serveur "$COPY" on > "$TMP/$part.luau"; joue "$part" "$TMP/$part.luau" ;;
	serveuroff) copie off false || continue; serveur "$COPY" off > "$TMP/$part.luau"; joue "$part" "$TMP/$part.luau" ;;
	client | carte | ferme | bloque)
		copie on true || continue; client "$COPY" "$part" > "$TMP/$part.luau"
		perl "$NOTES/pc3-lot98-bancs/uis/uis.pl" "$TMP/$part.luau" || { echo "  $part : uis.pl en échec"; failed=$((failed + 1)); continue; }
		joue "$part" "$TMP/$part.luau" ;;
	clientoff)
		copie off false || continue; client "$COPY" off > "$TMP/$part.luau"
		perl "$NOTES/pc3-lot98-bancs/uis/uis.pl" "$TMP/$part.luau" || { echo "  $part : uis.pl en échec"; failed=$((failed + 1)); continue; }
		joue "$part" "$TMP/$part.luau" ;;
	*) echo "  partie inconnue : $part"; failed=$((failed + 1)) ;;
	esac
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

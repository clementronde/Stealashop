#!/usr/bin/env bash
# Comme bouclierbase (scénario vol-achat) : le faux Roblox d'a32 suppose les interrupteurs de main d'avant l'alignement DEV = PROD ;
# le banc tourne sur une copie de src passée par sortie-lot1-banc/coupe.sh, puis chaque scénario pose lui-même ses interrupteurs.
# Banc offresuncoup (L-817, L-905 ; Réserve) : offres Robux selon l'endroit. Vrais MonetizationService (ProcessReceipt),
# ContextOfferService, WindowService, PvPService, SkillTreeService, BaseShieldService, PlotService, CarryService et Config.
# Bouchons : profil (DataService d'a32), objets au sol (UnboxService), temps de jeu (NightCycleService), tuto du propriétaire.
# Le dépôt garde les Ids à 0 et deux prix à fixer ; Ids de banc 9201 à 9204, prix de banc 25 et 15, 3 prises de banc.
#   on          tout allumé ; reçus, rejeu, deux achats, départ avant usage, chaque refus, propositions, fenêtre d'achat ;
#   file        « on » avec StealFirstCome (L-1051) : un autre voleur a commencé avant l'acheteur de Quick Grab ;
#   vente       les quatre ventes coupées, effet allumé : rien de proposé, un reçu payé est livré et sert ;
#   off         effet coupé, ventes allumées : reçu laissé à Roblox, ce qui est déjà payé attend sans servir ;
#   libre       les quatre limites (A19 à A22) à 0 ;
#   verrou      verrou du jeu coupé (ShopLock) : reçu de Lock 30 min laissé à Roblox ;
#   id0, prix0  Ids à 0, ou prix et nombre de prises à fixer : rien de proposé ;
#   dev, prod   le dépôt tel quel, jeu DEV ou PROD : rien de proposé, rien d'écrit ;
#   mut-<nom>   « on » (ou la passe dite dans tests.luau) avec une ligne du vrai code cassée : au moins un échec attendu.
#   bash run.sh [racine du dépôt] [scénarios…]      VERBOSE=1 : sortie complète
if [ -z "${SORTIE_LOT1_COUPE:-}" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
set -u
H="$(cd "$(dirname "$0")" && pwd)"
NOTES="${NOTES_BANCS:-}"
if [ -z "$NOTES" ]; then
	base="${LOCALAPPDATA:-$HOME/AppData/Local}"; command -v cygpath >/dev/null 2>&1 && base="$(cygpath -u "$base")"
	for d in "$base"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && NOTES="$d"; done
fi
O="$NOTES/a37-banc/autres-bancs/a32-banc"
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
shift || true
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
SCENARIOS="${*:-on file vente off libre verrou id0 prix0 dev prod mut-cumul mut-deuxfois mut-refus mut-ventecoupee mut-effetcoupe mut-verroucoupe mut-gratuit mut-toutprendre mut-sanseffet mut-gaspille mut-evenement mut-avantrefus mut-protege mut-confondu mut-tuto mut-offsert mut-portee mut-prise mut-fileattend mut-filedepense mut-rate mut-sol mut-perdu mut-repose mut-compte mut-panne mut-megalock mut-megaretire mut-rallume mut-rallumefin mut-cible mut-cibleproprio mut-entamee mut-offreentamee mut-attributperdu mut-offreautrevitrine mut-offrebraquage mut-offredeguise mut-lockbouclier mut-lockdebutant mut-a19 mut-a20 mut-a20offre mut-a21 mut-a22 mut-a22casse mut-a22client mut-zero19 mut-zero21 mut-zero22 mut-invite mut-invitedebut mut-vendu mut-id0 mut-prix0 mut-offreverrou mut-offrebouclier mut-offreinterdite mut-offredebutant mut-offretuto mut-offresafe mut-offretutojoueur mut-offreportee mut-offrereserve mut-fenetrepayee mut-fenetre}"
LABEL="banc offresuncoup (offres Robux selon l'endroit, L-817 L-905)"
[ -f "$O/setup.luau" ] || { echo "$LABEL : mise en place d'a32 introuvable ($O) : 0 vérification(s), 1 échec(s)"; exit 1; }
if ! grep -q "ContextOffers = " "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, pas de Features.ContextOffers : 0 vérification(s), 0 échec(s)"
	exit 0
fi
FILES="shared $(if [ -d "$SRC/client/Controllers/UI" ]; then echo client/Controllers/UI; fi) server/Services/TheftAlertService.luau server/Services/PvPService.luau server/Services/BaseShieldService.luau server/Services/ContextOfferService.luau server/Services/AdminTargetService.luau server/Services/PvP/ShopAttack.luau server/Services/PvP/RobRules.luau server/Services/SkillTreeService.luau server/Services/BatService.luau server/Services/StatsService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/WindowService.luau server/Services/CarryService.luau server/Services/ToolService.luau server/Services/MonetizationService.luau client/Controllers/ShopGlassExitController.luau client/Controllers/PvPController.luau client/Controllers/ShopLockGateController.luau client/Controllers/TheftAlertController.luau client/Controllers/BatController.luau client/Controllers/ShelfBoxController.luau"

sources() {
	(cd "$SRC" && find $FILES -name '*.luau' | sort) | awk -v root="$SRC" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}

OUTDIR="$(mktemp -d)"
trap 'rm -rf "$OUTDIR"' EXIT
total_checks=0
total_fails=0
for name in $SCENARIOS; do
	OUT="$OUTDIR/run.$name.luau"
	{
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		echo "SCENARIO = \"$name\""
		cat "$O/stubs.luau" "$O/ext29.luau" "$O/ext32.luau"
		cat "$O/../stub-anticheat.luau"
		sources
		cat "$O/setup.luau"
				tr -d '\r' < "$H/tests.luau"
	} > "$OUT"
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -E "^scénario .* : [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | grep -vE "PRINT|WARN" | tail -25
		echo "scénario $name : arrêté avant la fin (erreur ci-dessus)"
		total_fails=$((total_fails + 1))
		continue
	fi
	if [ "${name#*mut-}" != "$name" ]; then
		total_checks=$((total_checks + 1))
		if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; fi
		if printf '%s' "$line" | grep -q ", 0 échec(s)$"; then
			echo "  ÉCHEC mutant $name : resté vert"
			total_fails=$((total_fails + 1))
		else
			echo "  mutant $name : rouge comme attendu ($(printf '%s\n' "$out" | grep -E "ÉCHEC" | head -1 | sed -E 's/.*ÉCHEC[^A-Za-z0-9«]*/casse vue : /'))"
		fi
		continue
	fi
	if [ "${VERBOSE:-}" = "1" ]; then
		printf '%s\n' "$out"
	else
		printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR" || true
	fi
	c=$(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérification.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $name : $c contrôles, $f raté(s)"
	total_checks=$((total_checks + c))
	total_fails=$((total_fails + f))
done
echo "$LABEL : $total_checks vérification(s), $total_fails échec(s)"
exit $((total_fails > 0))

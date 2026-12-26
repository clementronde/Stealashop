#!/usr/bin/env bash
# Comme les bancs voisins (DEV = PROD, 11/12) : le faux Roblox d'a32 suppose les interrupteurs de main d'avant l'alignement ; le
# banc tourne sur une copie de src où le relevé tools/ironix/sortie-v1-candidate.changements.tsv est remis à main
# (sortie-lot1-banc/coupe.sh) ; chaque scénario pose ensuite lui-même l'interrupteur qu'il teste (tests.luau).
# Banc bouclierbase (L-981, Cantin 22/12) : bouclier de base. Vrais BaseShieldService, PvPService, WindowService, PlotService,
# CarryService, PvPController et Shared/RefusedHit sur le faux Roblox d'a32. Bouchons : profil (DataService d'a32 : copie au
# départ), temps de jeu (NightCycleService), tuto. Heure du serveur avancée à la main pour les heures et les jours.
#   on           interrupteur allumé, Studio ;
#   off          interrupteur coupé, profil avec un bouclier : rien n'est lu, refusé ni écrit ;
#   dev, prod    valeurs du dépôt telles quelles (BaseShield, BaseShieldDev), serveur du jeu DEV ou de la PROD ;
#   mut-<nom>    « on » avec une ligne du vrai code cassée : au moins un échec attendu.
#   vol, vol-revenge, vol-off   (tests.vol.luau, phase 2) prises et intrus avec les vrais LockTrapService, GlassThrowService,
#                RevengeService et ShopGlassExitController : vol déjà parti, maintien en cours, présentoir, sol, porte restée
#                ouverte, mini-jeu du verrou, sortie à pied, bouclier et verrou ensemble ; Revenge éteint, allumé ; bouclier coupé ;
#   vol-achat    achat reçu (vrai MonetizationService) pendant son propre braquage, avec les vraies portes ;
#   vol-mut-<nom>   « vol-revenge » avec une ligne du vrai code cassée.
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
SCENARIOS="${*:-on off dev prod mut-unefois mut-drapeau mut-tuto mut-debutant mut-rendu mut-ajout mut-porte mut-chute mut-heritier mut-retour mut-fin mut-refaite mut-minuteur mut-depart mut-palier mut-palierfin mut-palierexpire mut-palierheritier vol vol-revenge vol-achat vol-off vol-mut-prises vol-mut-reste vol-mut-sortie vol-mut-accroche}"
LABEL="banc bouclierbase (bouclier de base, L-981)"
[ -f "$O/setup.luau" ] || { echo "$LABEL : mise en place d'a32 introuvable ($O) : 0 vérification(s), 1 échec(s)"; exit 1; }
if ! grep -q "BaseShield = " "$SRC/shared/Config/Features.luau" 2>/dev/null; then
	echo "$LABEL : SAUTÉ, pas de Features.BaseShield : 0 vérification(s), 0 échec(s)"
	exit 0
fi
FILES="shared $(if [ -d "$SRC/client/Controllers/UI" ]; then echo client/Controllers/UI; fi) server/Services/TheftAlertService.luau server/Services/PvPService.luau server/Services/BaseShieldService.luau server/Services/PvP/ShopAttack.luau server/Services/PvP/RobRules.luau server/Services/SkillTreeService.luau server/Services/BatService.luau server/Services/StatsService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/WindowService.luau server/Services/CarryService.luau server/Services/ToolService.luau server/Services/GlassThrowService.luau server/Services/LockTrapService.luau server/Services/RevengeService.luau server/Services/MonetizationService.luau client/Controllers/ShopGlassExitController.luau client/Controllers/PvPController.luau client/Controllers/ShopLockGateController.luau client/Controllers/TheftAlertController.luau client/Controllers/BatController.luau client/Controllers/ShelfBoxController.luau"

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
		cat "$O/stubs.luau" "$O/ext29.luau" "$O/ext32.luau" | sed 's/WalkSpeed = 16 }/WalkSpeed = 16, JumpHeight = 7.2, JumpPower = 50 }/' # personnage complet : CarryWeightPhysics les lit
		cat "$O/../stub-anticheat.luau"
		sources
		cat "$O/setup.luau"
		case "$name" in vol*) T=tests.vol.luau ;; *) T=tests.luau ;; esac
		tr -d '\r' < "$H/$T"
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

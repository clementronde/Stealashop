#!/usr/bin/env bash
# Banc bandeau2212 (L-999, 22/12 ; Features.SecuredBanner et PurchasedCard) : bandeau d'un objet ramené d'un magasin PNJ et carte
# d'un pack d'argent acheté. Attentes écrites à la main d'après docs/claude/notes/2026-12-22_bandeau_objet_vole.md.
#   ecran    vrai UiFeelController, Escape/SecuredBanner, SecuredCard, RarityFx, Net : chronologie, fonds, Glow, textes, second vol,
#            réapparition, éléments absents ; objet volé à un joueur = l'ancienne carte ;
#   ecranoff SecuredBanner coupé ;
#   trace    l'écran image par image (toutes les propriétés, champ de vision, nombre de sons) : interrupteur coupé, et objet volé à
#            un joueur, IDENTIQUES à la version d'avant (commit BASE) ; sautée, dite, si ce commit n'est pas dans le dépôt ;
#   carte    vrai PurchasedCardController avec HudMask, Motion, NotifyController ;
#   serveur, serveuroff  vrais MonetizationService et DataService (harnais d'achats1312) : PurchasedCard allumé, coupé ;
#   origine  les deux envois d'ItemSecured (UnboxService, PvPService).
# 25/12 (L-1050 point 6) : la carte pour tous les achats Robux (Features.Screens2512) a son banc, ecrans2512 ; coupée ici : ce banc
# garde la règle de L-999, les packs d'argent seuls.
# 25/12 (L-1057) : Heist_Escape seul à l'arrivée (Features.MomentSounds) a son banc, momentsons2512 ; coupé ici.
# 25/12 (L-432) : FLASHING LIGHTS sur OFF, aucun flash à l'arrivée ni à la révélation (ecran.luau, fin).
# Mutants : mutants.sh (MUTANT=<nom>, posé sur une copie de src).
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
PARTS="${*:-ecran ecranoff trace carte serveur serveuroff origine}"
BASE="${BASE:-cb3909f3}"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc bandeau2212 (bandeau des objets volés, carte d'achat)"
B60="$NOTES/a62-banc/autres-bancs/a60-banc"; A75="$NOTES/a85-banc/autres-bancs/a75-banc"
P584="$NOTES/a584-banc"; B53="$NOTES/a150-banc/autres-bancs/a53-banc"; H266="$NOTES/a266-banc"
if [ ! -f "$B60/stubs.luau" ] || [ ! -f "$B53/stubs.luau" ]; then echo "$LABEL : faux Roblox introuvable ($NOTES) : 0 vérification(s), 1 échec(s)"; exit 1; fi
TMP="$(mktemp -d)"; trap 'rm -rf "${TMP:?}"' EXIT
total=0; failed=0
CLIENT="shared client/Controllers/UI client/Controllers/Escape client/Controllers/HudController.luau client/Controllers/GainController.luau client/Controllers/UiFeelController.luau client/Controllers/NotifyController.luau client/Controllers/PurchasedCardController.luau"
SERVER="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
sources() { # <src> <chemins>
	(cd "$1" && find $2 -name '*.luau' 2>/dev/null | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
copie() { # <nom> <SecuredBanner> <PurchasedCard> : src avec les interrupteurs posés (…Dev coupés) et le mutant ; pose COPY
	COPY="$TMP/src-$1"; [ -d "$COPY" ] && return 0
	cp -r "$ROOT/src" "$COPY"
	local F="$COPY/shared/Config/Features.luau"
	perl -pi -e "s/^(\\tSecuredBanner = )(true|false),/\${1}$2,/; s/^(\\tPurchasedCard = )(true|false),/\${1}$3,/; s/^(\\t(?:SecuredBanner|PurchasedCard)Dev = )true,/\${1}false,/; s/^(\\tRobuxShop = )false,/\${1}true,/; s/^(\\tServerOffersHidden(?:Dev)? = )true,/\${1}false,/; s/^(\\t(?:Screens2512|MomentSounds)(?:Dev)? = )true,/\${1}false,/" "$F"
	if ! grep -q "^	SecuredBanner = $2," "$F" || ! grep -q "^	PurchasedCard = $3," "$F"; then echo "  $1 : interrupteurs pas posés"; failed=$((failed + 1)); return 1; fi
	if [ -n "${MUTANT:-}" ] && ! perl "$ME/mutant.pl" "$MUTANT" "$COPY"; then echo "  $1 : mutant $MUTANT pas posé"; failed=$((failed + 1)); return 1; fi
	return 0
}
client() { # <src> <mode> <fichier> <5e argument de la trace, facultatif>
	echo "MODE = \"$2\""; [ -n "${4:-}" ] && echo "TRACE_FROM = \"$4\""
	cat "$B60/stubs.luau" "$B60/ext-motion.luau" "$B60/ext-a60.luau" "$A75/ext-a75.luau"; tr -d '\r' < "$ME/pre.luau"
	sources "$1" "$CLIENT"
	[ "$3" = ecran.luau ] && [ "$2" = on ] && echo "addDivine()"
	cat "$B60/setup.luau" "$B60/setup-a60.luau" "$A75/setup-a75.luau"; tr -d '\r' < "$ME/$3"
}
serveur() { # <src> <passe>
	printf -- '--!nocheck\nB_PASS = "%s"\n' "$2"; [ "${VERBOSE:-}" = 1 ] && echo "VERBOSE = true"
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
	ecran | carte) copie on true true || continue; client "$COPY" on "$part.luau" > "$TMP/$part.luau"; joue "$part" "$TMP/$part.luau" ;;
	ecranoff) copie off false false || continue; client "$COPY" off ecran.luau > "$TMP/$part.luau"; joue "$part" "$TMP/$part.luau" ;;
	serveur) copie on true true || continue; serveur "$COPY" on > "$TMP/$part.luau"; joue "$part" "$TMP/$part.luau" ;;
	serveuroff) copie off false false || continue; serveur "$COPY" off > "$TMP/$part.luau"; joue "$part" "$TMP/$part.luau" ;;
	origine)
		copie on true true || continue
		{
			echo "CUTS = {}"
			printf 'CUTS.unbox = [==========[\n'; awk '/local okIncome, income = pcall\(itemIncomeOf/ { on = 1 } on { print } on && /ItemSecured:Fire/ { exit }' "$COPY/server/Services/UnboxService.luau" | tr -d '\r'; printf ']==========]\n'
			printf 'CUTS.pvp = [==========[\n'; awk '/local stolen = thiefData.Items\[theft.Uid\]/ { on = 1 } on { print } on && /ItemSecured:Fire/ { exit }' "$COPY/server/Services/PvPService.luau" | tr -d '\r'; printf ']==========]\n'
			tr -d '\r' < "$ME/origine.luau"
		} > "$TMP/$part.luau"
		joue "$part" "$TMP/$part.luau" ;;
	trace)
		if ! git -C "$ROOT" cat-file -e "$BASE:src" 2>/dev/null; then echo "  trace : SAUTÉE, commit $BASE absent du dépôt"; continue; fi
		mkdir -p "$TMP/avant"; git -C "$ROOT" archive "$BASE" src | tar -x -C "$TMP/avant"
		copie on true true || continue; ON="$COPY"; copie off false false || continue; OFF="$COPY"
		client "$TMP/avant/src" trace ecran.luau > "$TMP/t0.luau"; client "$OFF" trace ecran.luau Store > "$TMP/t1.luau"; client "$ON" trace ecran.luau Player > "$TMP/t2.luau"; client "$ON" trace ecran.luau Store > "$TMP/t3.luau"
		for i in 0 1 2 3; do timeout 300 "$LUAU" "$(cygpath -w "$TMP/t$i.luau")" 2>&1 | grep "^TRACE" > "$TMP/t$i.txt"; done
		images=$(wc -l < "$TMP/t0.txt")
		for i in 1 2 3; do
			case $i in 1) nom="interrupteur coupé, identique à la base" ;; 2) nom="objet volé à un joueur, identique à la base" ;; 3) nom="témoin : bandeau, différent de la base" ;; esac
			total=$((total + 1)); same=0; cmp -s "$TMP/t0.txt" "$TMP/t$i.txt" && same=1
			if [ "$images" -ge 200 ] && { { [ $i -lt 3 ] && [ $same = 1 ]; } || { [ $i = 3 ] && [ $same = 0 ]; }; }; then [ "${VERBOSE:-}" = 1 ] && echo "  ok   $nom ($images images)"; else
				echo "  ÉCHEC $nom ($images images, première différence : $(diff "$TMP/t0.txt" "$TMP/t$i.txt" | grep -m1 -oE 'TRACE [^ ]+'))"; failed=$((failed + 1)); fi
		done
		echo "  trace : 3 comparaisons sur $images images" ;;
	*) echo "  partie inconnue : $part"; failed=$((failed + 1)) ;;
	esac
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

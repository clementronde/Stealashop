#!/usr/bin/env bash
# Banc rarete2212 (Cantin 22/12, L-995 point 4 ; Features.RarityDiscoverySpeed) : la première rareté rapportée d'une zone donne la
# Speed de la zone, une fois à vie. Vrais UnboxService, IndexService, StatsService, DataService… (harnais de stowsave-banc).
#   on   RarityDiscoverySpeed allumé : une fois par couple, provenances refusées, profil d'avant, inventaire plein, déconnexion juste
#        après, trail, éteint puis rallumé ;
#   dev  le même par …Dev (IsDev forcé) ;
#   off  les deux coupés : aucune Speed, aucun champ, aucun message.
#   bash run.sh [racine du dépôt]   PASSES="on dev off" ; VERBOSE=1 ; MUTATION=<nom> (mutants.sh)
# Entrée du lanceur :  "rarete2212:$REPO/tools/ironix/bancs/rarete2212-banc/run.sh:$REPO"
set -u
H="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"
LABEL="banc rarete2212 (Speed à la première rareté rapportée d'une zone)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"; command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do [ -d "$d" ] && NOTES="$d"; done
	export NOTES
fi
T="$(mktemp -d)"; trap 'rm -rf "${T:?}"' EXIT
rate() { echo "$LABEL : $1 : 0 vérification(s), 1 échec(s)"; exit 1; }
total=0; failed=0
for PASS in ${PASSES:-on dev off}; do
	rm -rf "$T/repo" "$T/banc"; mkdir -p "$T/repo" "$T/banc"
	cp -r "$ROOT/src" "$T/repo/src"
	F="$T/repo/src/shared/Config/Features.luau"
	case "$PASS" in on) X=true D=false ;; dev) X=false D=true ;; off) X=false D=false ;; *) rate "passe $PASS inconnue" ;; esac
	perl -pi -e "s/^(\\tRarityDiscoverySpeed) = \\w+,/\$1 = $X,/; s/^(\\tRarityDiscoverySpeedDev) = \\w+,/\$1 = $D,/" "$F"
	grep -q "^	RarityDiscoverySpeed = $X," "$F" && grep -q "^	RarityDiscoverySpeedDev = $D," "$F" || rate "interrupteurs pas posés ($PASS)"
	if [ "$PASS" = dev ]; then
		perl -pi -e 's/^(\s*)IsDev = IS_DEV,/$1IsDev = true,/' "$T/repo/src/shared/Config/ProductIds.luau"
		grep -q "IsDev = true," "$T/repo/src/shared/Config/ProductIds.luau" || rate "IsDev pas forcé"
	fi
	if [ -n "${MUTATION:-}" ]; then
		case "$MUTATION" in
			objet) f=shared/Config/Index.luau; a='return `{zone}:{rarity}`'; b='return `{zone}:{rarity}:{math.random()}`' ;;
			zone) f=shared/Config/Index.luau; a='math.min(item.Zone, storeZone)'; b='item.Zone' ;;
			montant) f=shared/Config/Index.luau; a='150, 15_000, 300_000'; b='150, 15_000, 1_600_000' ;;
			provenance) f=server/Services/UnboxService.luau; a='isEvent == false and type(zone)'; b='type(zone)' ;;
			camion) f=server/Services/UnboxService.luau; a='string.sub(storeId, 1, 6) == "Truck_"'; b='false' ;;
			cadeau) f=server/Services/IndexService.luau; a=$'\treturn discover(player, itemId, nil)\n'; b=$'\tpayRarityFind(player, itemId, 6)\n\treturn discover(player, itemId, nil)\n' ;;
			retroactif) f=server/Services/IndexService.luau; a='finds = Index.FindsFromIndex(indexOf(player, data))'; b='finds = {}' ;;
			chargement) f=server/Services/IndexService.luau; a=$'\t\tfindsOf(player, data) -- avant'; b=$'\t\t-- avant' ;;
			apres) f=server/Services/IndexService.luau; a=$'\tfinds[key] = true\n'; b='' ;;
			refus) f=server/Services/IndexService.luau; a=$'\t\tfinds[key] = nil\n'; b='' ;;
			trail) f=server/Services/IndexService.luau; a='Format.short(amount * factor)'; b='Format.short(amount)' ;;
			coupe) f=server/Services/IndexService.luau; a='return ok and on == true'; b='return true' ;;
			sauvegarde) f=server/Services/UnboxService.luau; a='callIndex("PayRarityFind", player, def.Id, storeZone)'; b='task.delay(5, callIndex, "PayRarityFind", player, def.Id, storeZone)' ;;
			*) rate "mutation inconnue $MUTATION" ;;
		esac
		A="$a" R="$b" perl -0pi -e 's/\r//g; my $n = () = /\Q$ENV{A}\E/g; die "motif trouvé $n fois\n" unless $n == 1; s/\Q$ENV{A}\E/$ENV{R}/' "$T/repo/src/$f" || rate "mutation $MUTATION non appliquée"
	fi
	# Le harnais de stowsave (passe on : sauvegarde immédiate), avec nos essais.
	cp "$ROOT/tools/ironix/bancs/stowsave-banc/run.sh" "$T/banc/run.sh"
	{ printf 'RD_PASS = "%s"\n' "$PASS"; tr -d '\r' < "$H/tests.luau"; } > "$T/banc/tests.luau"
	out=$(STOWSAVE_PASSES=on bash "$T/banc/run.sh" "$T/repo" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	c=${line%% *}; f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	if [ -z "$line" ] || [ "$c" = 0 ]; then printf '%s\n' "$out" | tail -25; echo "  $PASS : arrêté avant la fin"; failed=$((failed + 1)); continue; fi
	printf '%s\n' "$out" | grep -vE '^  on :|^banc stowsave' | sed "s/^\[on\]/[$PASS]/"
	echo "  $PASS : $c vérification(s), $f échec(s)"
	total=$((total + c)); failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)${MUTATION:+ (mutation : $MUTATION)}"
exit $((failed > 0 || total == 0))

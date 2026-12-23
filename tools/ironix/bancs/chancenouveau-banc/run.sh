#!/usr/bin/env bash
# Banc hors Studio chancenouveau (L-1021 ; Features.NewPlayerLuck / NewPlayerLuckDev, Config/NewPlayerLuck, NewPlayerLuckService,
# OpenLuck.P3Parts) : chance cachée des 5 premières minutes de jeu.
# Vrais NewPlayerLuckService, OpenLuck, LuckP3, ItemWeight, ItemOdds, ChanceDetails, ZoneLuckScale, Config ; VRAI début de startReveal
# (chance, accroches, tirage) et fonctions de tirage extraits de StoreHeistService ; vraies accroches du tuto (TutorialService), vrai
# temps de jeu (TelemetryService), vrai départ (DataService.runReleasing), vrai RESET (AdminService.onProfileReleasing).
# Attentes : littéraux calculés à part, à la main, depuis les tables de Config (poids des raretés, paliers, mutations).
#   on    les deux interrupteurs à true dans une copie ; off : les deux à false.
#   bash run.sh [racine du dépôt]   VERBOSE=1 ; mutants : mutants.sh (SRC_MUTANT = copie de src déjà changée)
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
ROOT="${1:-/c/StealAShop}"; ROOT="${ROOT%/src}"
SRC="${SRC_MUTANT:-$ROOT/src}"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc chancenouveau (chance cachée des nouveaux joueurs)"
if [ ! -f "$SRC/server/Services/NewPlayerLuckService.luau" ]; then echo "$LABEL : SAUTÉ, pas de NewPlayerLuckService : 0 vérification(s), 0 échec(s)"; exit 0; fi
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
total=0; failed=0
for v in ${VARIANTES:-on off}; do
	want=true; [ "$v" = off ] && want=false
	OUT="$TMP/$v.luau"
	{
		[ "${VERBOSE:-}" = 1 ] && echo "VERBOSE = true"
		[ -n "${TIRAGES:-}" ] && echo "TIRAGES = $TIRAGES"
		echo "VARIANTE = \"$v\""; echo 'SOURCES = {}'
		for file in $(cd "$SRC" && ls shared/Config/*.luau shared/{ItemWeight,ZoneBoxOdds,OpenLuck,LuckRecal,LuckP3,Lockpick,ItemOdds,Format,BoxZoneTag,ChanceDetails,ZoneBoxEverywhere,ZoneLuckScale}.luau server/Services/{StoreHeistService,NewPlayerLuckService,TutorialService,TelemetryService,DataService,AdminService}.luau); do
			printf 'SOURCES["%s"] = [==========[\n' "$file"
			if [ "$file" = shared/Config/Features.luau ]; then
				tr -d '\r' < "$SRC/$file" | sed -E "s/^(\t)(NewPlayerLuck|NewPlayerLuckDev) = (true|false),/\1\2 = $want,/"
			else
				tr -d '\r' < "$SRC/$file"
			fi
			printf '\n]==========]\n'
		done
		tr -d '\r' < "$ME/tests.luau"
	} > "$OUT"
	if [ "$(grep -cE "^	(NewPlayerLuck|NewPlayerLuckDev) = $want," "$OUT")" != 2 ]; then echo "  $v : interrupteurs pas posés dans la copie"; failed=$((failed + 1)); continue; fi
	out=$("$LUAU" "$(cygpath -w "$OUT")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$v] /"; echo "  $v : arrêté avant la fin (erreur ci-dessus)"; failed=$((failed + 1)); continue
	fi
	if [ "${VERBOSE:-}" = 1 ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC" | sed "s/^/[$v] /" | head -40; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/'); f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $v : $c vérification(s), $f échec(s)"
	total=$((total + c)); failed=$((failed + f))
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

#!/usr/bin/env bash
# Banc prime (idée 3 du 22/12, Features.ThiefBounty / ThiefBountyDev, allumé au DEV depuis le 23/12) : prime sur le voleur en série (BountyService,
# Config/Bounty). Deux parties, sur des copies de src où l'interrupteur est posé :
#   vol     vrais coups de batte et vrais vols entre joueurs (faux Roblox d'a32, comme pvp2112)
#   profil  vrais DataService, UnboxService, MonetizationService, Prize/Grant, vrai Config (faux Roblox d'a53, montage du banc
#           streakdef) : montants, jour, changement de serveur, bornes, mesure du gain de deux complices
# Passes : on, off (interrupteurs coupés), depot (valeurs du fichier dans la PROD : éteint, comme off), sanstemp (partie « profil » : allumé,
# Features.RewardIncomeNoTemp coupé).
#   bash run.sh [racine du dépôt]   PARTS="vol profil" ; PASSES="on off depot sanstemp" ; VERBOSE=1 ; PRIME_MUTANT=<nom> (mutants.sh)
if [ -z "${SORTIE_LOT1_COUPE:-}" ] && [ "${PARTS:-}" = "vol" ]; then L1="$(cd "$(dirname "$0")" && pwd)"; while [ ! -f "$L1/sortie-lot1-banc/coupe.sh" ] && [ "$L1" != "/" ]; do L1="$(dirname "$L1")"; done; [ -f "$L1/sortie-lot1-banc/coupe.sh" ] || L1="${NOTES_BANCS:-/c/Users/ironi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3}"; exec bash "$L1/sortie-lot1-banc/coupe.sh" "$0" "$@"; fi
set -u
ME="$(cd "$(dirname "$0")" && pwd)"
if [ -z "${NOTES:-}" ]; then
	BASE="${LOCALAPPDATA:-$HOME/AppData/Local}"
	command -v cygpath >/dev/null 2>&1 && BASE="$(cygpath -u "$BASE")"
	NOTES="$BASE/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3"
	for d in "$BASE"/Claude-Data/*/side-session-notes/local_8069c51a-7fa2-4234-b865-b99cadfc62e3; do
		[ -d "$d" ] && { NOTES="$d"; break; }
	done
fi
ROOT="${1:-/c/StealAShop}"
ROOT="${ROOT%/src}"
SRC="$ROOT/src"
LUAU="$HOME/.rokit/bin/luau.exe"
LABEL="banc prime (prime sur le voleur en série)"
total=0
failed=0
bilan() { echo "$LABEL${PARTS:+ [$PARTS]} : $total vérification(s), $failed échec(s)"; exit $((failed > 0)); }
if [ ! -f "$SRC/server/Services/BountyService.luau" ]; then echo "$LABEL : SAUTÉ, pas de BountyService : 0 vérification(s), 0 échec(s)"; exit 0; fi
# Sans PARTS : chaque partie dans son propre appel (« vol » passe par coupe.sh, comme pvp2112 ; « profil » lit src tel quel).
if [ -z "${PARTS:-}" ]; then
	for part in vol profil; do
		out="$(PARTS=$part bash "$0" "$ROOT" 2>&1)"
		line="$(printf '%s\n' "$out" | grep -E "^banc prime .*: [0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)"
		printf '%s\n' "$out" | grep -vF "${line:-aucune ligne}"
		if [ -z "$line" ]; then echo "  $part : arrêté avant la fin"; failed=$((failed + 1)); continue; fi
		total=$((total + $(printf '%s' "$line" | sed -E 's/.* : ([0-9]+) vérif.*/\1/')))
		failed=$((failed + $(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')))
	done
	bilan
fi
P584="$NOTES/a584-banc"
B53="$NOTES/a150-banc/autres-bancs/a53-banc"
H266="$NOTES/a266-banc"
A32="$NOTES/a37-banc/autres-bancs/a32-banc"
for f in "$B53/stubs.luau" "$H266/setup266.luau" "$P584/pre.luau" "$A32/setup.luau" "$LUAU"; do
	[ -e "$f" ] || { echo "$LABEL : introuvable : $f : 0 vérification(s), 1 échec(s)"; exit 1; }
done
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
run() { # run <étiquette> <fichier assemblé>
	local label="$1" out line c f
	out=$("$LUAU" "$(cygpath -w "$2")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$label] /"
		echo "  $label : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1))
		return
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|MESURE|attempt to" | sed "s/^/[$label] /" | head -40 || true; fi
	c=$(printf '%s' "$line" | sed -E 's/^([0-9]+) vérif.*/\1/')
	f=$(printf '%s' "$line" | sed -E 's/.*, ([0-9]+) échec.*/\1/')
	echo "  $label : $c vérification(s), $f échec(s)"
	total=$((total + c))
	failed=$((failed + f))
}
sources() { # sources <racine src> <liste de chemins sous src>
	(cd "$1" && find $2 -name '*.luau' | sort) | awk -v root="$1" '{ f = $0; p = root "/" f; rs = RS; RS = "^$"; c = ""; getline c < p; close(p); RS = rs; gsub(/\r/, "", c); printf "SOURCES[\"%s\"] = [==========[\n%s\n]==========]\n", f, c }'
}
# Remplace dans un fichier de la copie ; échoue si le motif n'y est pas exactement `n` fois.
subst() { # subst <fichier> <n> <motif perl> <remplacement>
	local file="$1" n="$2" got
	got=$(FROM="$3" perl -0ne 'my $f = $ENV{FROM}; my $c = () = /$f/mg; print $c' "$file")
	if [ "$got" != "$n" ]; then echo "  mutant ou réglage : motif « $3 » trouvé $got fois (attendu $n) dans $(basename "$file")"; return 1; fi
	FROM="$3" TO="$4" perl -0pi -e 'my ($f, $t) = ($ENV{FROM}, $ENV{TO}); s/$f/$t/mg' "$file"
}
prepare() { # prepare <copie> <passe>
	rm -rf "$1"; cp -r "$SRC" "$1"
	local F="$1/shared/Config/Features.luau" C="$1/shared/Config/Bounty.luau" S="$1/server/Services/BountyService.luau" V name
	if [ "$2" != "depot" ]; then
		V=true; [ "$2" = "off" ] && V=false
		for name in ThiefBounty ThiefBountyDev; do subst "$F" 1 "^\\t$name = (?:true|false)," "	$name = $V," || return 1; done
	fi
	if [ "$2" = "sanstemp" ]; then
		for name in RewardIncomeNoTemp RewardIncomeNoTempDev; do subst "$F" 1 "^\\t$name = (?:true|false)," "	$name = false," || return 1; done
	fi
	case "${PRIME_MUTANT:-}" in
		"") ;;
		seuil) subst "$C" 1 'MinThefts = 5' 'MinThefts = 4' ;;                                  # prime dès 4 vols
		repete) subst "$S" 1 'current\.Repeats \+= 1' 'current.Repeats += 0' ;;                 # même victime recomptée
		pas) subst "$S" 1 '\+ Config\.StepSeconds \* \(count - Config\.MinThefts\)' '' ;;       # ne monte plus
		borne) subst "$S" 1 ', Config\.MaxSeconds\)' ', math.huge)' ;;                          # montant sans plafond
		chasseursafe) subst "$S" 1 ' or not outside\(hunter\)' '' ;;                            # chasseur en zone safe
		voleursafe) subst "$S" 1 ' or not outside\(thief\)' '' ;;                               # voleur en zone safe
		debutant) subst "$S" 1 'if protected\(thief\) or ' 'if ' ;;                             # débutant frappé : payé
		debutantouvre) subst "$S" 1 ' or protected\(player\) then' ' then' ;;                   # débutant recherché
		bouclier) subst "$S" 1 'NightCycleService\.IsShielded\(player\) or ' '' ;;              # bouclier de 10 min oublié
		mains) subst "$S" 1 ' or not Config\.HitUsages\[usage\]' '' ;;                          # voleur aux mains vides
		deuxfois) subst "$S" 1 '^\tseries\[thief\] = nil[^\n]*' '' ;;                           # prime laissée après un coup
		couple) subst "$S" 1 'mine\.Pairs\[tostring\(thief\.UserId\)\] or ' '' ;;               # note du chasseur pas lue
		sens) subst "$S" 1 ' or theirs\.Pairs\[tostring\(hunter\.UserId\)\] then' ' then' ;;    # note du voleur pas lue
		notechasseur) subst "$S" 1 '^\tdata\.BountyDay = mine;' '' ;; # pas écrite chez le chasseur
		notevoleur) subst "$S" 1 '^\t\(DataService\.Get\(thief\) :: any\)\.BountyDay = theirs' '' ;;   # pas écrite chez le voleur
		jour) subst "$S" 1 ' and \(saved\.Day == day or saved\.Day == day \+ 1\)' '' ;;                                       # la note d'hier bloque encore
		plafond) subst "$S" 1 ' or full\(mine\) or full\(theirs\)' '' ;;                        # plus de borne par jour
		abime) subst "$S" 1 ' and type\(saved\.Pairs\) == "table"' '' ;;                        # champ abîmé pas réparé
		ordre) subst "$S" 1 'Priority = 244' 'Priority = 246' ;;                                # écoute après la série
		coupe) subst "$S" 1 'if not LiveFeatures\.On\("ThiefBounty"\) then' 'if false then' ;;      # interrupteur ignoré (passe « off »)
		avance) subst "$S" 1 ' or saved\.Day == day \+ 1' '' ;;                                 # note d'un serveur en avance oubliée
		preneur) subst "$S" 1 'if not hasHunter\(player\) then' 'if false then' ;;              # annonce que personne ne peut toucher
		refus) subst "$S" 1 'if data\.Cash == cash then' 'if false then' ;;                    # versement refusé : notes laissées
		refuspaye) subst "$S" 1 'if data\.Cash == cash then' 'if true then' ;;                 # erreur après l'argent : notes retirées
		temporaire) subst "$S" 1 ' \* MonetizationService\.GetRewardTemporary\(hunter\) / temporary' '' ;; # boost compté (passe « sanstemp »)
		annonce) subst "$S" 1 'elseif openPair\(player, thief\) ~= nil then' 'else' ;;          # montant promis à qui ne l'aura pas
		*) echo "  mutant inconnu : $PRIME_MUTANT"; return 1 ;;
	esac
}
FILES32="shared $(if [ -d "$SRC/client/Controllers/UI" ]; then echo client/Controllers/UI; fi) server/Services/TheftAlertService.luau server/Services/PvPService.luau server/Services/PvP/ShopAttack.luau server/Services/PvP/RobRules.luau server/Services/BatService.luau server/Services/StatsService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/WindowService.luau server/Services/CarryService.luau server/Services/ToolService.luau server/Services/StealStreakService.luau server/Services/BountyService.luau server/Services/GearService.luau server/Services/InvisibleService.luau server/Services/Prize/Grant.luau client/Controllers/TheftAlertController.luau client/Controllers/BatController.luau client/Controllers/ShelfBoxController.luau"
# Liste du banc streakdef, plus BountyService.
FILES53="$(sed -n 's/^FILES="\(.*\)"$/\1/p' "$ME/../streakdef-banc/run.sh" | tr -d '\r') server/Services/BountyService.luau"
for PASS in ${PASSES:-on off depot sanstemp}; do
	if [ "$PARTS" = "vol" ] && [ "$PASS" = "sanstemp" ]; then continue; fi
	COPY="$TMP/src-$PASS"
	if ! prepare "$COPY" "$PASS"; then failed=$((failed + 1)); continue; fi
	OUT="$TMP/prime.$PARTS.$PASS.luau"
	if [ "$PARTS" = "vol" ]; then
		{
			[ "${VERBOSE:-}" = "1" ] && echo "VERBOSE = true"
			echo "PRIME_PASS = \"$PASS\""
			cat "$A32/stubs.luau" "$A32/ext29.luau" "$A32/ext32.luau" "$A32/../stub-anticheat.luau"
			sources "$COPY" "$FILES32"
			cat "$A32/setup.luau"
			tr -d '\r' < "$ME/tests.vol.luau"
		} > "$OUT"
	else
		{
			printf -- '--!nocheck\nPRIME_PASS = "%s"\n' "$PASS"
			[ "${VERBOSE:-}" = "1" ] && echo "VERBOSE = true"
			cat "$P584/pre.luau"
			cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/'
			sources "$COPY" "$FILES53"
			cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"
			tr -d '\r' < "$ME/../robuxweek-banc/setup.luau"
			tr -d '\r' < "$ME/../streakdef-banc/setup.luau"
			tr -d '\r' < "$ME/tests.profil.luau"
		} > "$OUT"
		# OrderedDataStore en mémoire (DS_FAKE), comme streakdef
		sed -i '0,/^\t\tPlayers = Players,/s//\t\tPlayers = Players,\n\t\tDataStoreService = setmetatable({}, { __index = function(_, k) return DS_FAKE[k] end }),/' "$OUT"
	fi
	run "$PARTS-$PASS" "$OUT"
done
bilan

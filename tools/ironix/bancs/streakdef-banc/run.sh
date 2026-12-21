#!/usr/bin/env bash
# Banc streakdef (lot N7, Cantin 21/12) : série de vols (Features.StealStreak, StealStreakAura) et classement « TOP DEFENDER
# WEEK » (Features.WeeklyDefenseBoard). Vrais StealStreakService, StealStreakAuraController, WeeklyLeaderboardService,
# UnboxService, DataService, PvP/RobRules et Config sur le faux Roblox d'a53 (harnais du banc robuxweek) ; faux : BatService,
# GuardService, PvPService (événements tirés par le banc), CarryService (portage du harnais, plus l'objet au sol),
# OrderedDataStore en mémoire, panneaux et statues.
# Passes (copie de src par passe) :
#   on     les trois interrupteurs allumés ;
#   off    les trois coupés : aucun écouteur, aucun attribut, aucun champ, aucun store, aucune aura ;
#   livre  valeurs du fichier : la série et le classement comptent, l'aura reste éteinte.
# Attentes en littéraux. STREAKDEF_MUTANT=<nom> pose un défaut dans la copie (mutants.sh : chacun doit rougir).
#   bash run.sh [racine du dépôt]      PASSES="on off livre" ; VERBOSE=1 : sortie complète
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
LABEL="banc streakdef (série de vols, meilleur défenseur de la semaine)"
P584="$NOTES/a584-banc"
B53="$NOTES/a150-banc/autres-bancs/a53-banc"
H266="$NOTES/a266-banc"
for f in "$B53/stubs.luau" "$H266/setup266.luau" "$P584/pre.luau" "$LUAU"; do
	[ -e "$f" ] || { echo "$LABEL : introuvable : $f : 0 vérification(s), 1 échec(s)"; exit 1; }
done
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
total=0
failed=0
run() { # run <étiquette> <fichier assemblé>
	local label="$1" file="$2" out line c f
	out=$("$LUAU" "$(cygpath -w "$file")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$label] /"
		echo "  $label : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1))
		return
	fi
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to" | sed "s/^/[$label] /" | head -40 || true; fi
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
subst() { # subst <fichier> <n> <motif perl> <remplacement perl>
	local file="$1" n="$2" from="$3" to="$4" got
	got=$(FROM="$from" perl -0ne 'my $f = $ENV{FROM}; my $c = () = /$f/mg; print $c' "$file")
	if [ "$got" != "$n" ]; then echo "  mutant ou réglage : motif « $from » trouvé $got fois (attendu $n) dans $(basename "$file")"; return 1; fi
	FROM="$from" TO="$to" perl -0pi -e 'my ($f, $t) = ($ENV{FROM}, $ENV{TO}); s/$f/$t/mg' "$file"
}
prepare() { # prepare <copie> <passe>
	local COPY="$1" PASS="$2" F S W name V
	rm -rf "$COPY"
	cp -r "$SRC" "$COPY"
	F="$COPY/shared/Config/Features.luau"
	S="$COPY/server/Services/StealStreakService.luau"
	W="$COPY/server/Services/WeeklyLeaderboardService.luau"
	if [ "$PASS" != "livre" ]; then
		V=true; [ "$PASS" = "off" ] && V=false
		for name in StealStreak StealStreakDev StealStreakAura StealStreakAuraDev WeeklyDefenseBoard WeeklyDefenseBoardDev; do
			subst "$F" 1 "^\\t$name = (?:true|false)," "	$name = $V," || return 1
		done
	fi
	case "${STREAKDEF_MUTANT:-}" in
		"") ;;
		# un coup reçu ne casse plus la série
		coup) subst "$S" 1 'BatService\.OnHit\(function\(_hitter: Player, target: Player\)\r?\n\t\treset\(target\)' $'BatService.OnHit(function(_hitter: Player, target: Player)\n' || return 1 ;;
		# la capture ne casse plus la série
		capture) subst "$S" 1 'GuardService\.OnCatch\(function\(player: Player\)\r?\n\t\treset\(player\)' $'GuardService.OnCatch(function(player: Player)\n' || return 1 ;;
		# la mort ne casse plus la série
		mort) subst "$S" 1 'humanoid\.Died:Connect\(function\(\)\r?\n\t\t\t\treset\(player\)' $'humanoid.Died:Connect(function()\n' || return 1 ;;
		# un vol raté compte comme un vol
		rate) subst "$S" 1 'if result == "Stolen" then' 'if true then' || return 1 ;;
		# la Fortune Tower et la pluie comptent comme des vols
		tour) subst "$S" 1 'if storeId ~= nil and string' 'if false and storeId ~= nil and string' || return 1 ;;
		# deux amis : plus de limite par voleur
		amis) subst "$W" 1 'if defended\[pair\] ~= nil then' 'if false then' || return 1 ;;
		# un coup quelconque dans le couloir vaut une défense
		usage) subst "$W" 1 'if Weekly\.Defense\.HitUsages\[usage\] then' 'if true then' || return 1 ;;
		# pas de remise à zéro le lundi
		semaine) subst "$W" 1 '^\t\t\tboard\.Defense = 0\r?$' '' || return 1 ;;
		# un serveur privé compte
		prive) subst "$W" 1 'not DEFENSE_ON or privateServer\(\)' 'not DEFENSE_ON' || return 1 ;;
		# interrupteur du classement ignoré
		coupe) subst "$W" 1 'raw\.WeeklyDefenseBoard == true' 'true' || return 1 ;;
		*) echo "  mutant inconnu : $STREAKDEF_MUTANT"; return 1 ;;
	esac
	return 0
}

FILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/WeeklyLeaderboardService.luau server/Services/StealStreakService.luau server/Services/PvP/RobRules.luau client/Controllers/StealStreakAuraController.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
for PASS in ${PASSES:-on off livre}; do
	COPY="$TMP/src-$PASS"
	if ! prepare "$COPY" "$PASS"; then failed=$((failed + 1)); continue; fi
	OUT="$TMP/streakdef.$PASS.luau"
	{
		printf -- '--!nocheck\nSTREAKDEF_PASS = "%s"\n' "$PASS"
		if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
		cat "$P584/pre.luau"
		cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/'
		sources "$COPY" "$FILES"
		cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"
		tr -d '\r' < "$ME/../robuxweek-banc/setup.luau"
		tr -d '\r' < "$ME/setup.luau"
		tr -d '\r' < "$ME/tests.luau"
	} > "$OUT"
	# OrderedDataStore en mémoire dans les services du faux Roblox (DS_FAKE posé par setup.luau, lu à l'appel), comme giftvan
	sed -i '0,/^\t\tPlayers = Players,/s//\t\tPlayers = Players,\n\t\tDataStoreService = setmetatable({}, { __index = function(_, k) return DS_FAKE[k] end }),/' "$OUT"
	grep -q "DS_FAKE\[k\]" "$OUT" || { echo "  $PASS : injection de DataStoreService ratée : 0 vérification(s), 1 échec(s)"; failed=$((failed + 1)); continue; }
	run "$PASS" "$OUT"
done

echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

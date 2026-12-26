#!/usr/bin/env bash
# Banc revenge2212 (L-1002, Cantin 22/12 ; Features.Revenge / RevengeDev, StealWin / StealWinDev) : après un vol entre deux
# joueurs, la victime achète en Robux une copie exacte de l'objet. Deux parties, sur des copies de src où les Ids de banc et
# Ready sont posés (le dépôt garde Ids à 0, Ready et interrupteurs à false) :
#   achat  vrais RevengeService, MonetizationService (ProcessReceipt), DataService, DisplayService, Net, Config, sur le faux
#          Roblox d'a53 (comme cadeau) ; le vol y est rejoué comme le dépôt de PvPService le fait. Passes :
#            on     tout allumé : prix, copie exacte, livraisons, limite par paire, refus, vieux profils
#            off    interrupteurs coupés, produits créés : rien de proposé ni écrit ; copie déjà payée livrée
#            id0    interrupteurs allumés, Ready, Ids à 0 : rien de proposé ni écrit
#            depot  le dépôt tel quel : rien de proposé ni écrit
#            devseul, prodseul  Revenge = false, RevengeDev = true : vendu dans le jeu DEV avec ses Ids, rien en PROD
#   vol    vrais PvPService, CarryService, DisplayService (faux Roblox d'a32, comme carrynotlost) : AfterSteal appelé au dépôt
#          d'un vol à un joueur seulement, avant ItemSecured et la sauvegarde ; objet rendu, vol au bot, erreur : comme avant.
#   vrai   comme vol, avec le vrai RevengeService : le dépôt de PvPService jusqu'à la fenêtre, puis le don.
#   bash run.sh [racine du dépôt]   PARTS="achat vol vrai" ; PASSES="on off id0 depot devseul prodseul" ; VERBOSE=1 ; REVENGE_MUTANT=<nom> (mutants.sh)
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
LABEL="banc revenge2212 (copie d'un objet volé, Features.Revenge)"
P584="$NOTES/a584-banc"
B53="$NOTES/a150-banc/autres-bancs/a53-banc"
H266="$NOTES/a266-banc"
A32="$NOTES/a37-banc/autres-bancs/a32-banc"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
total=0
failed=0
run() { # run <étiquette> <fichier assemblé>
	local label="$1" file="$2" out line c f
	out=$("$LUAU" "$(cygpath -w "$file")" 2>&1)
	line=$(printf '%s\n' "$out" | grep -oE "[0-9]+ vérification\(s\), [0-9]+ échec\(s\)$" | tail -1)
	if [ "${VERBOSE:-}" = "1" ]; then printf '%s\n' "$out"; else printf '%s\n' "$out" | grep -E "ÉCHEC|ERREUR|attempt to" | sed "s/^/[$label] /" | head -40 || true; fi
	if [ -z "$line" ]; then
		printf '%s\n' "$out" | tail -25 | sed "s/^/[$label] /"
		echo "  $label : arrêté avant la fin (erreur ci-dessus)"
		failed=$((failed + 1))
		return
	fi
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
	local COPY="$1" PASS="$2" F M R P S V I name
	rm -rf "$COPY"
	cp -r "$SRC" "$COPY"
	F="$COPY/shared/Config/Features.luau"
	M="$COPY/shared/Config/Monetization.luau"
	R="$COPY/server/Services/RevengeService.luau"
	P="$COPY/server/Services/PvPService.luau"
	S="$COPY/server/Services/MonetizationService.luau"
	[ -f "$R" ] || { echo "  RevengeService absent (arbre d'avant L-1002)"; return 1; }
	for name in RobuxShop GrantEffectLast; do
		perl -pi -e "s/^(\\t)$name = (true|false),/\${1}$name = true,/" "$F"
		grep -qE "^	$name = true," "$F" || { echo "  interrupteur $name pas posé"; return 1; }
	done
	if [ "$PASS" != "depot" ]; then
		V=true; [ "$PASS" = "off" ] && V=false
		perl -pi -e "s/^(\\t)(Revenge|RevengeDev|StealWin|StealWinDev) = (true|false),/\${1}\${2} = $V,/" "$F"
		if [ "$(grep -cE "^	(Revenge|RevengeDev|StealWin|StealWinDev) = $V," "$F")" != "4" ]; then echo "  interrupteurs Revenge pas posés"; return 1; fi
		if [ "$PASS" = "devseul" ] || [ "$PASS" = "prodseul" ]; then
			perl -pi -e 's/^(\t)(Revenge|StealWin) = true,/${1}${2} = false,/' "$F"
			[ "$(grep -cE "^	(Revenge|StealWin) = false," "$F")" = "2" ] || { echo "  interrupteurs du DEV seul pas posés"; return 1; }
			V=Dev; [ "$PASS" = "prodseul" ] && V=Prod
			I="$COPY/shared/Config/ProductIds.luau"
			subst "$I" 1 '^local ENVIRONMENT: Environment = "Auto"' "local ENVIRONMENT: Environment = \"$V\"" || return 1
			subst "$I" 1 '^\tRevenge1 = \d+,' $'\tRevenge1 = 8819,' && subst "$I" 1 '^\tRevenge2 = \d+,' $'\tRevenge2 = 8849,' && subst "$I" 1 '^\tRevenge3 = \d+,' $'\tRevenge3 = 8899,' || return 1
		fi
		subst "$M" 1 '^local REVENGE_READY = (true|false)' 'local REVENGE_READY = true' || return 1
		# Chaque passe repart d'Ids à 0, comme si les produits n'étaient pas créés, puis pose les siens.
		subst "$M" 3 '\{ Id = \d+, Price = (19|49|99), Rarities = ' '{ Id = 0, Price = 0000, Rarities = ' || return 1
		perl -0pi -e 'my @p = (19, 49, 99); my $i = 0; s/Id = 0, Price = 0000/my $x = $p[$i++]; "Id = 0, Price = $x"/ge' "$M"
		if [ "$PASS" != "id0" ]; then
			perl -pi -e 's/Id = 0, Price = 19, Rarities/Id = 9919, Price = 19, Rarities/; s/Id = 0, Price = 49, Rarities/Id = 9949, Price = 49, Rarities/; s/Id = 0, Price = 99, Rarities/Id = 9999, Price = 99, Rarities/' "$M"
			[ "$(grep -cE 'Id = (9919|9949|9999), Price' "$M")" = "3" ] || { echo "  Ids de banc pas posés"; return 1; }
		fi
	fi
	case "${REVENGE_MUTANT:-}" in
		"") ;;
		prix) subst "$M" 1 'Rarities = \{ "Epic", "Legendary" \}' 'Rarities = { "Legendary" }' && subst "$M" 1 '"Common", "Uncommon", "Rare" \}' '"Common", "Uncommon", "Rare", "Epic" }' || return 1 ;;
		poids) subst "$R" 1 'Weight = kept\.Weight,' 'Weight = nil,' || return 1 ;;
		mutation) subst "$R" 1 'Mutation = Mutations\.Sanitize\(kept\.Mutation\)' 'Mutation = nil' || return 1 ;;
		dernier) subst "$R" 1 'if theft\.Asked ~= nil then\r?\n\t\t\treturn id, theft\r?\n\t\tend\r?\n\t\tif theft\.Seen ~= nil and' 'if' && subst "$R" 1 '\(best == nil or theft\.Seen > best\.Seen\)' '(best == nil or theft.At >= best.At)' || return 1 ;;
		fichegardee) subst "$R" 1 '\t\trevenge\.Thefts\[theftId\] = nil' $'\t\ttheft.Seen = theft.Seen' || return 1 ;;
		sanssauve) subst "$R" 1 'while saved == false and os\.clock\(\) < deadline do' 'saved = true; while false do' || return 1 ;;
		plein) subst "$R" 1 '\tlocal theftId, theft = pick\(data, offer\)\r?\n\tif theft == nil then' $'\tif not DisplayService.HasRoom(player) then\n\t\treturn "plein"\n\tend\n\tlocal theftId, theft = pick(data, offer)\n\tif theft == nil then' || return 1 ;;
		deuxfenetres) subst "$R" 1 'if askedOf\(player, DataService\.Get\(player\)\) ~= nil then' 'if false then' || return 1 ;;
		limite) subst "$R" 1 'if taken ~= nil then' 'if false then' || return 1 ;;
		sens) subst "$R" 1 'local theirs = boughtBy\(Players:GetPlayerByUserId\(otherId\), player\.UserId\)' 'local theirs = nil' && subst "$R" 1 'math\.min\(a, b\)\}_\{math\.max\(a, b\)' 'a}_{b' || return 1 ;;
		parti) subst "$R" 1 'reserve\(pairKey\(player\.UserId, theft\.Thief\), theftId, true\)' 'reserved = {}' || return 1 ;;
		jour) subst "$R" 1 'return os\.time\(\) // DAY' 'return 7' || return 1 ;;
		exclusif) subst "$R" 1 'if \(def :: any\)\.Exclusive == true or table\.find\(Monetization\.Crate\.Items, entry\.Id\) ~= nil then' 'if false then' || return 1 ;;
		autrui) subst "$R" 1 'local since = if mine and type\(theftId\) == "string" then mine\[theftId\] else nil' 'mine = mine or {}; local since = os.clock()' && subst "$R" 1 'local revenge = revengeOf\(DataService\.Get\(player\), false\)\r?\n\tlocal theft = if revenge then revenge\.Thefts\[theftId\] else nil\r?\n\tif not readable\(theft\) or not' $'local theft = nil; for _, p in Players:GetPlayers() do local r = revengeOf(DataService.Get(p), false); theft = theft or (r and r.Thefts[theftId]) end\n\tif not readable(theft) or not' || return 1 ;;
		tard) subst "$R" 1 'os\.clock\(\) - since > REVENGE\.OfferSeconds' 'false' || return 1 ;;
		id0) subst "$M" 1 'table\.find\(offer\.Rarities, rarity\) ~= nil then\r?\n\t\t\treturn if offer\.Id ~= 0 then offer else nil' $'table.find(offer.Rarities, rarity) ~= nil then\n\t\t\treturn offer' || return 1 ;;
		coupe) subst "$M" 1 'or not Monetization\.RevengeOn\(\) or not REVENGE_READY' 'or not REVENGE_READY' || return 1 ;;
		recucoupe) subst "$R" 1 '\tlocal theftId, theft = pick\(data, offer\)\r?\n\tif theft == nil then' $'\tlocal theftId, theft = pick(data, offer)\n\tif theft == nil or not Monetization.RevengeOn() then' || return 1 ;;
		borne) subst "$R" 1 'for index = 1, #fresh \+ 1 - REVENGE\.MaxThefts do' 'for index = 1, 0 do' || return 1 ;;
		vieux) subst "$R" 1 'if type\(revenge\) ~= "table" or type\(revenge\.Thefts\) ~= "table" or type\(revenge\.Pairs\) ~= "table" then' 'if revenge == nil then' || return 1 ;;
		oubli) subst "$R" 1 'if since == nil or os\.clock\(\) - since < \(if here then REVENGE\.OfferSeconds else REVENGE\.StaleSeconds\) then' 'if true then' || return 1 ;;
		tropvite) subst "$R" 1 'if since == nil or os\.clock\(\) - since < \(if here then REVENGE\.OfferSeconds else REVENGE\.StaleSeconds\) then' 'if false then' || return 1 ;;
		index) subst "$R" 1 '\tlocal now = today\(\)\r?\n\tfor other, bought in' $'\tdata.Lifetime.Steals += 1\n\tlocal now = today()\n\tfor other, bought in' || return 1 ;;
		rangement) subst "$R" 1 'if not ok then\r?\n\t\twarn\(`\[RevengeService\] rangement' $'if not ok then\n\t\terror(err)\n\tend\n\tif not ok then\n\t\twarn(`[RevengeService] rangement' || return 1 ;;
		limiterecu) subst "$R" 1 'if pairState\(player, theft\.Thief, theftId\) == "Limit" then' 'if theft.Asked == nil and pairState(player, theft.Thief, theftId) == "Limit" then' || return 1 ;;
		arretbrutal) subst "$R" 1 'theft\.Asked, theft\.Seen, theft\.Windows = asked, asked, windowsOf\(theft\) \+ 1' 'theft.Asked = asked' && subst "$R" 1 '\topened\[player\] = theftId' $'\topened[player] = theftId\n\ttheft.Seen, theft.Windows = asked, windowsOf(theft) + 1' || return 1 ;;
		fichesvues) subst "$R" 1 'now - theft\.Seen > SHOWN_DAYS \* DAY' 'now - theft.Seen > REVENGE.OfferSeconds' || return 1 ;;
		vuessansfin) subst "$R" 1 'now - theft\.Seen > SHOWN_DAYS \* DAY' 'false' || return 1 ;;
		vuesplafond) subst "$R" 1 'return shown < MAX_SHOWN' 'return true' || return 1 ;;
		sanssignal) subst "$R" 1 'local since = if here then mine\.at else loadedAt\[player\]' 'if here then return id, theft end; local since = loadedAt[player]' || return 1 ;;
		occupe) subst "$R" 1 'if pairState\(victim, thief\.UserId\) == "Limit" then' 'if pairState(victim, thief.UserId) ~= nil then' || return 1 ;;
		deuxpaiements) subst "$R" 1 'if left > 0 then' 'if false then' || return 1 ;;
		jourdemande) subst "$R" 1 '\tlocal now = today\(\)\r?\n\tfor other, bought in' $'\tlocal now = (theft.Seen or os.time()) // DAY\n\tfor other, bought in' && subst "$R" 1 'day = now, theftId = theftId, bought = bought' 'day = if bought then 0 else now, theftId = theftId, bought = bought' || return 1 ;;
		fenetres) subst "$R" 1 ' or windowsOf\(theft\) >= REVENGE\.MaxWindows then' ' then' || return 1 ;;
		perdu) subst "$R" 1 ' or entry\.theftId == owed then nil' ' then nil' || return 1 ;;
		marque) subst "$R" 1 '\t\tPaid = true,' $'\t\tPaid = nil,' || return 1 ;;
		devprod) subst "$M" 1 'features\.RevengeDev == true and ProductIds\.IsDev == true' 'features.RevengeDev == true' || return 1 ;;
		devabsent) subst "$M" 1 'features\.RevengeDev == true and ProductIds\.IsDev == true' 'false' || return 1 ;;
		sansdepot) subst "$P" 1 'if victim and afterSteal then' 'if false then' || return 1 ;;
		bot) subst "$P" 1 'if victim and afterSteal then' 'if afterSteal then' || return 1 ;;
		volcasse) subst "$P" 1 'local hooked, hookErr = pcall\(afterSteal :: any, thief, victim, thiefData\.Items\[theft\.Uid\]\)' 'local hooked, hookErr = true, ""; (afterSteal :: any)(thief, victim, thiefData.Items[theft.Uid])' || return 1 ;;
		*) echo "  mutant inconnu : $REVENGE_MUTANT"; return 1 ;;
	esac
	return 0
}
ACHAT_FILES="shared server/Services/QuestService.luau server/Services/WheelService.luau server/Services/Prize server/Services/RewardService.luau server/Services/InventoryService.luau server/Services/IndexService.luau server/Services/MonetizationService.luau server/Services/RevengeService.luau server/Services/DataService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/TrainingService.luau server/Services/UnboxService.luau server/Services/StatsService.luau server/Services/ToolService.luau server/Services/ShopService.luau server/Services/CosmeticService.luau client/Controllers/RewardsController.luau client/Controllers/QuestController.luau client/Controllers/WheelController.luau client/Controllers/UI client/Controllers/UnboxController.luau client/Controllers/InventoryController.luau client/Controllers/Unbox"
VOL_FILES="shared client/Controllers/UI server/Services/TheftAlertService.luau server/Services/PvPService.luau server/Services/BatService.luau server/Services/StatsService.luau server/Services/DisplayService.luau server/Services/PlotService.luau server/Services/WindowService.luau server/Services/CarryService.luau server/Services/PvP/RobRules.luau client/Controllers/TheftAlertController.luau client/Controllers/BatController.luau client/Controllers/ShelfBoxController.luau"
for PART in ${PARTS:-achat vol vrai}; do
	LIST="${PASSES:-on off id0 depot devseul prodseul}"
	[ "$PART" != "achat" ] && LIST="on"
	for PASS in $LIST; do
		COPY="$TMP/src-$PART-$PASS"
		if ! prepare "$COPY" "$PASS"; then failed=$((failed + 1)); continue; fi
		OUT="$TMP/revenge.$PART.$PASS.luau"
		if [ "$PART" != "achat" ]; then
			# Comme carrynotlost : catalogue v3 coupé (les objets Z1_ du banc a32 n'y sont pas).
			perl -pi -e 's/^(\t)(ItemsV3|ItemsPrehistoGreece) = true,/${1}${2} = false,/' "$COPY/shared/Config/Features.luau"
			{
				if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
				cat "$A32/stubs.luau" "$A32/ext29.luau" "$A32/ext32.luau" "$A32/../stub-anticheat.luau" | sed 's/WalkSpeed = 16 }/WalkSpeed = 16, JumpHeight = 7.2, JumpPower = 50 }/' # personnage complet : CarryWeightPhysics les lit
				sources "$COPY" "$VOL_FILES$([ "$PART" = "vrai" ] && echo " server/Services/RevengeService.luau")"
				cat "$A32/setup.luau"
				tr -d '\r' < "$ME/tests.$PART.luau"
			} > "$OUT"
			perl "$NOTES/a265-banc/etape.pl" "$OUT"
			run "$PART" "$OUT"
			continue
		fi
		{
			printf -- '--!nocheck\nREVENGE_PASS = "%s"\n' "$PASS"
			if [ "${VERBOSE:-}" = "1" ]; then echo "VERBOSE = true"; fi
			cat "$P584/pre.luau"
			cat "$B53/stubs.luau" "$B53/ext29.luau" "$B53/ext38.luau" "$B53/ext46.luau" "$B53/stub-anticheat.luau" "$B53/ext51.luau" "$B53/ext53.luau" | sed -E 's/^(\t\tContentProvider = ContentProvider,)\r?$/\1 PolicyService = SERVER_POLICY,/'
			sources "$COPY" "$ACHAT_FILES"
			cat "$B53/features.luau" "$B53/setup51.luau" "$B53/setup53.luau" "$H266/setup266.luau"
			echo 'moduleScript(SERVICES, "RevengeService", "server/Services/RevengeService.luau")'
			tr -d '\r' < "$ME/tests.achat.luau"
		} > "$OUT"
		run "achat $PASS" "$OUT"
	done
done
echo "$LABEL : $total vérification(s), $failed échec(s)"
exit $((failed > 0))

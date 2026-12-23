# Lu par run.sh (prepare) : pose le défaut CORRECTIFSARGENT_MUTANT dans la copie $COPY. Un motif absent = échec.
W="$COPY/server/Services/WeeklyLeaderboardService.luau"
Q="$COPY/server/Services/QuestService.luau"
R="$COPY/server/Services/RewardService.luau"
P="$COPY/server/Services/PawnShopService.luau"
G="$COPY/server/Services/GiftService.luau"
C="$COPY/client/Controllers/PawnShopController.luau"
case "$CORRECTIFSARGENT_MUTANT" in
	finale) subst "$W" 1 'keepFinal\(userId, old, board, steals\)' 'local _ = userId' ;;
	lecture) subst "$W" 1 'local FINAL_READ_SECONDS = 300' 'local FINAL_READ_SECONDS = 0' ;;
	abandon) subst "$W" 1 'local FINAL_WRITE_SECONDS = 240' 'local FINAL_WRITE_SECONDS = 9000' ;;
	depart) subst "$W" 1 '^\t\t\twriteFinal\(userId\) -- minuit' $'\t\t\t-- minuit' ;;
	cheval) subst "$W" 1 'return if type\(board\) == "table" and type\(board\.Week\) == "number" then board\.Week else week' 'return week' ;;
	retard) subst "$W" 1 'if board\.Week == week \+ 1 and moneyFixes\(\) then' 'if false then' ;;
	rien) subst "$W" 1 'board\.Rewarded\[stat\] = before -- rien de donné : elle attend' 'local _ = before -- rien' ;;
	doubledon) subst "$W" 1 'mark == nil or SilentFix\.Mark\(data\) ~= mark' 'false' ;;
	muet) subst "$W" 2 'notify\(player, message, "Warning"\)' 'print(message)' ;;
	quetes) subst "$Q" 1 'stored <= day \+ 1 and moneyFixes\(\)' 'false' ;;
	quetesborne) subst "$Q" 1 'stored <= day \+ 1 and moneyFixes\(\)' 'moneyFixes()' ;;
	temps) subst "$R" 1 'stored <= day \+ 1 and moneyFixes\(\)' 'false' ;;
	tempsborne) subst "$R" 1 'stored <= day \+ 1 and moneyFixes\(\)' 'moneyFixes()' ;;
	receleur) subst "$P" 1 'local changed = moneyFixes\(\) and' 'local changed = false and' ;;
	rafraichi) subst "$P" 1 'then content else false' 'then content else content' ;;
	claiming) subst "$G" 1 'local ok, err = \(pcall :: any\)\(claimNow, player\)' 'local ok, err = true, claimNow(player)' ;;
	boucle) subst "$G" 1 'local ok, err = \(pcall :: any\)\(deliver, player, first\)[^\n]*' 'local ok, err = true, deliver(player, first)' ;;
	arrivee) subst "$W" 1 '(OnProfileLoaded\(function\(player: Player\)\r?\n\t\tWeeklyLeaderboardService\.ValueOf\(player, "WeeklyIncome"\))' $'OnProfileLoaded(function(player: Player)\n\t\tWeeklyLeaderboardService.ValueOf(player, "WeeklyIncome")\n\t\tfinals[player.UserId] = nil' ;;
	marge) subst "$W" 1 'local FINAL_READ_SECONDS = 300' 'local FINAL_READ_SECONDS = 241' ;;
	egalite) subst "$W" 2 'return a\.UserId < b\.UserId' 'return false' ;;
	empreinte) subst "$W" 1 'local mark = if fixes and SilentFix ~= nil then SilentFix\.Mark\(data\) else nil' 'local mark = nil' ;;
	invalide) subst "$W" 1 'if tries\[key\] < GIVE_TRIES or #board\.Pending <= 1 then' 'if reason ~= "Invalid" and (tries[key] < GIVE_TRIES or #board.Pending <= 1) then' ;;
	essais) subst "$W" 1 'tries\[key\] < GIVE_TRIES or' 'true or' ;;
	renonce) subst "$W" 1 ' or #board\.Pending <= 1 then' ' then' ;;
	efface) subst "$W" 1 'table\.insert\(board\.Failed, ' 'table.insert({}, ' ;;
	accent) subst "$W" 1 'Reason = if ok then tostring\(reason\) else "Error"' 'Reason = string.sub(why, 1, 200)' ;;
	borne) subst "$W" 1 'while #board\.Failed >= FAILED_MAX do' 'while false do' ;;
	nom) subst "$W" 1 'give:\{key\}:\{player\.UserId\}' 'give:{key}' ;;
	uncadeau) subst "$G" 1 'local ok, err = \(pcall :: any\)\(giveOne, id\)' 'local ok, err = true, giveOne(id)' ;;
	numero) subst "$P" 1 'return offerId ~= mine\.Id or content ~= mine\.Content' 'return content ~= mine.Content' ;;
	contenu) subst "$P" 1 'return offerId ~= mine\.Id or content ~= mine\.Content' 'return offerId ~= mine.Id' ;;
	numeroneuf) subst "$P" 1 'if mine\.Id == 0 or mine\.Content ~= content then' 'if true then' ;;
	client) subst "$C" 1 'waiting\.count, waiting\.offerId\)' 'waiting.count, (offer :: any).offerId)' ;;
	coupe) for f in "$W" "$Q" "$R" "$P" "$G"; do subst "$f" 1 'return ok and on == true' 'return true' || return 1; done ;;
	*) echo "  mutant inconnu : $CORRECTIFSARGENT_MUTANT"; false ;;
esac

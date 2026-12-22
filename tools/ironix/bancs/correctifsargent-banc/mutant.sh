# Lu par run.sh (prepare) : pose le défaut CORRECTIFSARGENT_MUTANT dans la copie $COPY. Un motif absent = échec.
W="$COPY/server/Services/WeeklyLeaderboardService.luau"
Q="$COPY/server/Services/QuestService.luau"
R="$COPY/server/Services/RewardService.luau"
P="$COPY/server/Services/PawnShopService.luau"
G="$COPY/server/Services/GiftService.luau"
case "$CORRECTIFSARGENT_MUTANT" in
	finale) subst "$W" 1 'keepFinal\(userId, old, board, steals\)' 'local _ = userId' ;;
	lecture) subst "$W" 1 'local FINAL_READ_SECONDS = 300' 'local FINAL_READ_SECONDS = 0' ;;
	abandon) subst "$W" 1 'local FINAL_WRITE_SECONDS = 240' 'local FINAL_WRITE_SECONDS = 9000' ;;
	depart) subst "$W" 1 '^\t\t\twriteFinal\(userId\) -- minuit' $'\t\t\t-- minuit' ;;
	cheval) subst "$W" 1 'return if type\(board\) == "table" and type\(board\.Week\) == "number" then board\.Week else week' 'return week' ;;
	retard) subst "$W" 1 'if board\.Week == week \+ 1 and moneyFixes\(\) then' 'if false then' ;;
	rien) subst "$W" 1 'board\.Rewarded\[stat\] = before -- rien de donné : elle attend' 'local _ = before -- rien' ;;
	doubledon) subst "$W" 1 '^\t\t\twarn\(`\[WeeklyLeaderboardService\] récompense \{stat\}' $'\t\t\tboard.Rewarded[stat] = before\n\t\t\tif true then return false end\n\t\t\twarn(`[WeeklyLeaderboardService] récompense {stat}' ;;
	muet) subst "$W" 1 'notify\(player, string\.format\(ERROR_MESSAGE' 'print(string.format(ERROR_MESSAGE' ;;
	quetes) subst "$Q" 1 'stored <= day \+ 1 and moneyFixes\(\)' 'false' ;;
	quetesborne) subst "$Q" 1 'stored <= day \+ 1 and moneyFixes\(\)' 'moneyFixes()' ;;
	temps) subst "$R" 1 'stored <= day \+ 1 and moneyFixes\(\)' 'false' ;;
	tempsborne) subst "$R" 1 'stored <= day \+ 1 and moneyFixes\(\)' 'moneyFixes()' ;;
	receleur) subst "$P" 1 'local changed = moneyFixes\(\) and' 'local changed = false and' ;;
	rafraichi) subst "$P" 1 'then content else false' 'then content else content' ;;
	claiming) subst "$G" 1 'local ok, err = \(pcall :: any\)\(claimNow, player\)' 'local ok, err = true, claimNow(player)' ;;
	boucle) subst "$G" 1 'local ok, err = \(pcall :: any\)\(deliver, player, first\)[^\n]*' 'local ok, err = true, deliver(player, first)' ;;
	coupe) for f in "$W" "$Q" "$R" "$P" "$G"; do subst "$f" 1 'return ok and on == true' 'return true' || return 1; done ;;
	*) echo "  mutant inconnu : $CORRECTIFSARGENT_MUTANT"; false ;;
esac

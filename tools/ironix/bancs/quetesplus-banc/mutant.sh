# Lu par run.sh : pose le défaut QUETESPLUS_MUTANT dans la copie $COPY. Un motif absent = échec.
Q="$COPY/server/Services/QuestService.luau"
C="$COPY/shared/Config/Quests.luau"
case "$QUETESPLUS_MUTANT" in
	ami) subst "$Q" 1 ' or seenPayloads\[payload\] ~= player\.UserId' '' ;;
	vitesse) subst "$Q" 1 'speed >= zone\.SpeedRequired and ' '' ;;
	force) subst "$Q" 1 ' and zone\.WindowHP <= damage \* SOLO_HP \+ 1' '' ;;
	figee) subst "$Q" 1 'zone < finite\(entry\.Zone\)' 'zone < bestZone(player)' ;;
	argent) subst "$Q" 1 'live\("QuestsPlus"\) and moneyFixes\(\)' 'live("QuestsPlus")' ;;
	bloquee) subst "$Q" 1 '^\t\t\tswapStuck\(player\)' $'\t\t\tlocal _ = swapStuck' ;;
	avancee) subst "$Q" 1 'quest\.Others and entry\.Progress == 0' 'quest.Others' ;;
	souvent) subst "$Q" 2 'now\(\) \+ Quests\.SwapSeconds' 'now()' ;;
	repris) subst "$Q" 1 'if not caughtPayloads\[payload\] then' 'if true then' ;;
	plaques) subst "$Q" 1 ' and now\(\) - \(collectAt\[player\] or 0\) >= Quests\.CollectSeconds then' ' then' ;;
	zone) subst "$Q" 1 'best < quest\.MinZone' 'false' ;;
	magasins) subst "$Q" 1 'count < quest\.Stores' 'false' ;;
	seul) subst "$Q" 1 'othersFor\(player, quest\.OthersShop == true\) < quest\.Others' 'false' ;;
	compte) subst "$Q" 1 '\) < quest\.Others then' ') < 1 then' ;;
	protege) subst "$Q" 1 'ask\("PvPService", "IsBeginnerProtected", other\) ~= true' 'true' ;;
	bouclier) subst "$Q" 1 'ask\("NightCycleService", "IsShielded", other\) ~= true' 'true' ;;
	tuto) subst "$Q" 1 'ask\("TutorialService", "IsActive", other\) ~= true' 'true' ;;
	expose) subst "$Q" 1 '\(not shop or hasShown\(other\)\)' 'true' ;;
	bot) subst "$Q" 1 'return quest\.OthersShop == true and ask\("BotService", "GetBotPlot"\) ~= nil' 'return false' ;;
	eteinte) subst "$Q" 1 'quest\.Feature and not live\(quest\.Feature\)' 'false' ;;
	auto) subst "$Q" 1 ' or ask\("DisplayService", "HasAutoCollect", player\) == true' '' ;;
	genre) subst "$Q" 1 'not taken\[Quests\.GenreOf\[quest\.Event\]\] and ' '' ;;
	porteur) subst "$Q" 1 '^\t\tcarry\(list\)' $'\t\tlocal _ = carry' ;;
	porteurdouble) subst "$Q" 1 'if not used\[id\] then' 'if true then' ;;
	parjoueur) subst "$Q" 1 'seen\[name\] = true' 'seen[name] = nil' ;;
	magasincle) subst "$Q" 1 'add\(player, "NewStore", 1, storeId\)' 'add(player, "NewStore", 1)' ;;
	attrape) subst "$Q" 1 '^\t\t\tentry\.Progress = 0(?=\r?\n)' $'\t\t\tentry.Progress = entry.Progress' ;;
	defait) subst "$Q" 1 'quest\.Event == "CleanHeist" and entry\.Claimed == 0 and entry\.Progress < entry\.Goal' 'quest.Event == "CleanHeist" and entry.Claimed == 0' ;;
	camion) subst "$Q" 1 ' or isEvent ~= false then' ' then' ;;
	meilleure) subst "$Q" 1 'zone < finite\(entry\.Zone\)' 'false' ;;
	vitrine) subst "$Q" 1 'add\(breaker, "BreakBest", 1, nil, zone\)' 'add(breaker, "BreakBest", 1)' ;;
	ancien) subst "$Q" 1 'now\(\) - math\.min\(at, otherAt\) <= Quests\.TeamSeconds' 'true' ;;
	cassee) subst "$Q" 1 '^\twindowHits\[windowId\] = nil' $'\tlocal _ = nil' ;;
	tour) subst "$Q" 1 ' and CollectionService:HasTag\(model, "EventTruck"\)' '' ;;
	rarete) subst "$Q" 1 'rarity\.Order >= wanted\.Order' 'true' ;;
	source) subst "$Q" 1 '\(source == "Pad" or source == "Auto"\) and' 'true and' ;;
	bonustot) subst "$Q" 1 'if entry\.Claimed <= 0 then' 'if false then' ;;
	bonusdouble) subst "$Q" 1 '^\tplus\.Bonus = os\.time\(\)' $'\tplus.Bonus = 0' ;;
	bonusjour) subst "$Q" 1 'plus\.Bonus = finite\(plus\.Bonus\)' 'plus.Bonus = 0' ;;
	bonuserreur) subst "$Q" 1 'if untouched then 0 else os\.time\(\)' 'os.time()' ;;
	bonusperdu) subst "$Q" 1 'if untouched then 0 else os\.time\(\)' '0' ;;
	bonusretour) subst "$Q" 1 '^\t\t\tgiveBonus\(player\)' $'\t\t\tlocal _ = 0' ;;
	bonusancien) subst "$Q" 1 'quests\.Plus == nil or plusOf\(quests\)\.Bonus ~= 0' '(quests.Plus ~= nil and (quests.Plus.Bonus or 0) > 0)' ;;
	minuit) subst "$Q" 1 ' or plus\.Day ~= quests\.Day then' ' then' ;;
	attribut) subst "$Q" 1 'if quest then quest\.Id else nil\)' 'if entry then entry.Id else nil)' ;;
	coupe) subst "$Q" 1 'return live\("QuestsPlus"\) and moneyFixes\(\)' 'return true' ;;
	lot) subst "$C" 1 '^local BONUS_MINUTES = 10' 'local BONUS_MINUTES = 60' ;;
	*) echo "  mutant inconnu : $QUETESPLUS_MUTANT"; false ;;
esac

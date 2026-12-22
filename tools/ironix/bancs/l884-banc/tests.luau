--!nocheck
-- Banc l884 (L-884, Clément 13/12 ; Features.FreeGiftSteps) : vrais RewardsController (client) et GroupGiftService (serveur)
-- sur le harnais du banc freegift (a150-banc/autres-bancs/a53-banc et a166-banc des notes partagées), faux GroupService et
-- AvatarEditorService de stub.luau. Groupe du studio = 777 (Config/Admin.GroupId posé par run.sh), PlaceId = 4242.
-- Scénarios (run.sh) :
--   on        FreeGiftSteps allumé, page de Clément avec LikePopup : 1 LIKE (fenêtre, CHECKING ~2,5 s), 2 FAVORITE
--             (fenêtre de favori de Roblox sur la place), 3 JOIN (invitation au groupe) ; cadeau refusé hors du groupe même
--             après LIKE et FAVORITE, donné une seule fois au membre ;
--   nopopup   allumé, sans LikePopup ni FavoritePopup : LIKE coché au toucher, FAVORITE en erreur ou Failed → fait ;
--   off       coupé : LIKE coché au toucher (comme avant), FAVORITE sans effet, fenêtre cachée.
-- Dans les trois : textes de la case 1 HOUR (Flying Saucer, pas « Epic box ») et du Day 7 (« Dragon Egg », L-904, pas
-- « LUXURY BOX · EPIC+ ») écrits par le code par-dessus les textes d'exemple de Clément.
-- « Quelle régression passerait encore au vert ? » couvert ici : LIKE ou FAVORITE qui débloque le CLAIM ou le cadeau ;
-- « CHECKING » trop court, absent ou sans fin ; fenêtre fermée ou page quittée qui valide quand même l'étape ; FAVORITE sur
-- un autre id que la place, ou ouvert deux fois pendant l'attente ; refus du joueur compté comme favori ; JOIN qui n'ouvre
-- plus l'invitation ; coupé qui ouvre une fenêtre ou une invitation de favori ; cadeau donné deux fois.

local ON = SCENARIO ~= "off"
local POPUP = SCENARIO ~= "nopopup"

-- Services du cadeau (comme le banc freegift) : GroupGiftService réel, PlayerTitleService réduit à un faux.
SOURCES["stub/PlayerTitleService"] = [==[
local PlayerTitleService = {}
function PlayerTitleService.Republish() end
return PlayerTitleService
]==]
moduleScript(SERVICES, "PlayerTitleService", "stub/PlayerTitleService")
moduleScript(SERVICES, "GroupGiftService", "server/Services/GroupGiftService.luau")

advance(1000)
startServer()
days(10)
local Features = sharedModule("Config/Features")
local GIFT = Rewards.GroupGift
local CLAIM = GIFT.Claim

section("interrupteur et valeurs")
check((Features.FreeGiftSteps == true) == ON and Features.FreeGiftStepsDev ~= true, `FreeGiftSteps = {tostring(ON)}, Dev coupé dans ce banc`)
check(GIFT.Steps ~= nil and GIFT.Steps.CheckSeconds == 2.5, "CHECKING : 2,5 s (choix de Clément)")
check(GIFT.Steps ~= nil and GIFT.Steps.CheckingText == "CHECKING...", "texte CHECKING...")

local data = newProfile8()
data.Tutorial = { Step = 13, Done = true }
data.Lifetime = { Heists = 0, Steals = 0, Defenses = 0, PlaySeconds = 0 }
data.BestHeistZone = 1
local p = join("Visiteur", data, 4001)
advance(1.5)
buildUi(p)

-- Page de Clément (UI-013 / UI-015 v10-v11) et textes d'exemple du DEV v2369.
local window = UI.screen.Root.Window
local tabs = UI.screen.Root.Tabs
local giftTab = make("TextButton", { Name = "GiftTab", Text = "" }, tabs)
make("ImageLabel", { Name = "Selected", Visible = false }, giftTab)
make("Frame", { Name = "TabAlert", Visible = false }, giftTab)
local page = make("Frame", { Name = "GiftPage", Visible = false }, window)
make("TextLabel", { Name = "RewardLabel", Text = "" }, page)
make("TextLabel", { Name = "ClaimHint", Text = "" }, page)
local likeCard = make("Frame", { Name = "LikeCard" }, page)
make("ImageLabel", { Name = "HowToShot" }, likeCard)
local likeButton = make("TextButton", { Name = "LikeButton", Text = "LIKE" }, likeCard)
local likedLabel = make("TextLabel", { Name = "LikedLabel", Text = "LIKED!", Visible = false }, likeCard)
local likeCheck = make("ImageLabel", { Name = "Check", Visible = false }, likeCard)
local favCard = make("Frame", { Name = "FavoriteCard" }, page)
make("ImageLabel", { Name = "HowToShot" }, favCard)
local favButton = make("TextButton", { Name = "FavoriteButton", Text = "FAVORITE" }, favCard)
local favLabel = make("TextLabel", { Name = "FavoritedLabel", Text = "FAVORITED!", Visible = false }, favCard)
local favCheck = make("ImageLabel", { Name = "Check", Visible = false }, favCard)
local groupCard = make("Frame", { Name = "GroupCard" }, page)
make("ImageLabel", { Name = "HowToShot" }, groupCard)
local joinButton = make("TextButton", { Name = "JoinButton", Text = "JOIN" }, groupCard)
local joinedLabel = make("TextLabel", { Name = "JoinedLabel", Text = "JOINED!", Visible = false }, groupCard)
local claimButton = make("TextButton", { Name = "ClaimButton", Text = "CLAIM" }, page)
local shade = make("Frame", { Name = "DisabledShade", Visible = true }, claimButton)
local popup, confirm, checking, spinner, checkingLabel, cancel, PILL, CROSS
local favPopup
if POPUP then
	-- Posée visible exprès : le code la cache au branchement.
	popup = make("Frame", { Name = "LikePopup", Visible = true }, window)
	make("ImageLabel", { Name = "HowToShot", Image = "rbxassetid://884" }, popup) -- UI_HowTo_Like
	confirm = make("TextButton", { Name = "ConfirmButton", Text = "I LIKED IT" }, popup)
	checking = make("Frame", { Name = "Checking", Visible = false }, popup)
	spinner = make("ImageLabel", { Name = "Spinner", Rotation = 0 }, checking)
	checkingLabel = make("TextLabel", { Name = "CheckingLabel", Text = "" }, checking)
	cancel = make("TextButton", { Name = "CancelButton", Text = "X" }, popup)
	if SCENARIO == "nested" or SCENARIO == "nestoff" then
		-- LikePopup comme posée par Clément (Studio ouvert) : un TextButton actif Pill dans ConfirmButton et CrossArt dans
		-- CancelButton reçoivent le clic à la place de leur parent.
		PILL = make("TextButton", { Name = "Pill", Text = "" }, confirm)
		CROSS = make("TextButton", { Name = "CrossArt", Text = "" }, cancel)
	end
end
if SCENARIO == "favold" or SCENARIO == "favnew" then
	-- FavoritePopup (abandonnée, L-884 13/12 soir), posée visible exprès : le code la cache au branchement.
	favPopup = make("Frame", { Name = "FavoritePopup", Visible = true }, window)
	make("TextButton", { Name = "ConfirmButton", Text = "I FAVORITED IT" }, favPopup)
	local fc = make("Frame", { Name = "Checking", Visible = false }, favPopup)
	make("ImageLabel", { Name = "Spinner" }, fc)
	make("TextLabel", { Name = "CheckingLabel", Text = "" }, fc)
end
-- Cases du temps de jeu comme dans le DEV : 7 exemples Preview_<n> avec RewardDesc ; la 7e porte « 1 HOUR » / « Epic box ».
make("TextLabel", { Name = "RewardDesc", Text = "" }, UI.template)
for n = 1, 7 do
	local preview = UI.list:FindFirstChild(`Preview_{n}`)
	if preview == nil then
		preview = make("Frame", { Name = `Preview_{n}`, Visible = true }, UI.list)
		make("ImageLabel", { Name = "Icon", Image = `rbxassetid://{610 + n}` }, preview)
		make("TextLabel", { Name = "RewardName", Text = `Preview gift {n}` }, preview)
	end
	make("TextLabel", { Name = "RewardDesc", Text = if n == 7 then "Epic box" else "Zone box" }, preview)
end
UI.list.Preview_7.RewardName.Text = "1 HOUR"
UI.days[7].frame.RewardName.Text = "LUXURY BOX · EPIC+"

games.client.PlaceId = 4242 -- place publiée (les enveloppes du faux Roblox ne gardent que GetService)
startClient(p)
advance(1)

local function openGift()
	if not UI.screen.Enabled then
		click(UI.button)
		advance(0.3)
	end
	click(giftTab)
	advance(0.3)
end

section("textes de la case 1 HOUR et du Day 7 (code par-dessus les exemples de Clément)")
click(UI.button)
advance(0.5)
-- L-904 (Clément 14/12, choix final ; DailyDragonEgg allumé partout le 17/12, f0cd3ef2) : le Dragon Egg remplace Legendary Box.
check(UI.days[7].frame.RewardName.Text == "Dragon Egg", `Day 7 : « Dragon Egg » (lu : « {UI.days[7].frame.RewardName.Text} »)`)
local row60 = UI.list:FindFirstChild("Tier_60")
local desc60 = row60 and row60:FindFirstChild("RewardDesc")
check(desc60 ~= nil and desc60.Text == "Flying Saucer\n156M/s", `1 HOUR : « Flying Saucer / 156M/s » (lu : « {desc60 and desc60.Text} »)`)
check(row60 ~= nil and row60.RewardName.Text == "1 HOUR", "1 HOUR : titre de Clément gardé")

section("page Free Gift")
openGift()
check(page.Visible == true, "onglet Free Gift : page visible")
if popup then
	check(popup.Visible == false, "LikePopup cachée au branchement")
end

if SCENARIO == "on" then
	section("1 LIKE : notre fenêtre, CHECKING ~2,5 s")
	click(likeButton)
	advance(0.1)
	check(popup.Visible == true and confirm.Visible == true and checking.Visible == false, "LIKE : LikePopup ouverte sur « I LIKED IT »")
	check(#FAVORITE_CALLS == 0 and #JOIN_CALLS == 0, "LIKE : ni favori ni invitation de Roblox")
	check(likedLabel.Visible == false, "LIKE : pas encore fait")
	-- Fermée pendant CHECKING : l'étape n'est pas faite.
	click(confirm)
	advance(1)
	check(checking.Visible == true and confirm.Visible == false, "I LIKED IT : CHECKING affiché")
	click(cancel)
	advance(3)
	check(popup.Visible == false and likedLabel.Visible == false and likeButton.Visible == true, "fermée pendant CHECKING : LIKE pas fait")
	-- Page quittée pendant CHECKING : pas fait non plus.
	click(likeButton)
	advance(0.1)
	click(confirm)
	advance(1)
	click(UI.dailyTab)
	advance(3)
	openGift()
	check(popup.Visible == false and likedLabel.Visible == false, "page quittée pendant CHECKING : LIKE pas fait")
	-- Jusqu'au bout.
	click(likeButton)
	advance(0.1)
	click(confirm)
	advance(0.5)
	check(checkingLabel.Text == "CHECKING...", `CheckingLabel = « CHECKING... » ({checkingLabel.Text})`)
	local r1 = spinner.Rotation
	advance(0.5)
	check(spinner.Rotation ~= r1, `le logo tourne ({r1} → {spinner.Rotation})`)
	advance(1.2) -- 2,2 s après « I LIKED IT »
	check(popup.Visible == true and checking.Visible == true and likedLabel.Visible == false, "2,2 s : encore CHECKING")
	advance(0.6) -- 2,8 s
	check(popup.Visible == false, "2,8 s : fenêtre fermée")
	check(likedLabel.Visible == true and likeCheck.Visible == true and likeButton.Visible == false, "LIKE fait : LIKED! et coche")
	check(shade.Visible == true, "LIKE ne débloque pas CLAIM")

	section("2 FAVORITE : fenêtre de favori de Roblox sur la place")
	click(favButton)
	advance(0.2)
	local call = FAVORITE_CALLS[1]
	check(#FAVORITE_CALLS == 1 and call.id == 4242 and call.itemType == "Enum.AvatarItemType.Asset" and call.should == true, "PromptSetFavorite(PlaceId, Asset, true)")
	check(#JOIN_CALLS == 0 and popup.Visible == false, "FAVORITE : ni invitation au groupe ni LikePopup")
	click(favButton)
	advance(0.2)
	check(#FAVORITE_CALLS == 1, "pendant l'attente de la réponse : pas de 2e fenêtre")
	answerFavorite("Enum.AvatarPromptResult.PermissionDenied")
	advance(0.5)
	check(favLabel.Visible == false and favButton.Visible == true, "refusé par le joueur : pas fait, bouton gardé")
	click(favButton)
	advance(0.2)
	check(#FAVORITE_CALLS == 2, "refusé : FAVORITE se retouche")
	answerFavorite("Enum.AvatarPromptResult.Success")
	advance(0.5)
	check(favLabel.Visible == true and favCheck.Visible == true and favButton.Visible == false, "accepté : FAVORITED! et coche")
	check(shade.Visible == true, "FAVORITE ne débloque pas CLAIM")

	section("cadeau refusé hors du groupe, même après LIKE et FAVORITE")
	advance(1.1)
	click(claimButton)
	advance(1)
	check(#notifies(p, CLAIM.Messages.NotMember) == 1, "CLAIM hors du groupe : « join the group first »")
	check(dataOf(p).GroupGift ~= true and p:GetAttribute(CLAIM.ClaimedAttribute) ~= true, "hors du groupe : rien de donné")

	section("3 JOIN : invitation au groupe, puis cadeau une seule fois")
	GROUP_MEMBERS[4001] = true
	click(joinButton)
	advance(0.5)
	check(#JOIN_CALLS == 1 and JOIN_CALLS[1] == 777, "JOIN : PromptJoinAsync(groupe du studio)")
	check(#FAVORITE_CALLS == 2 and popup.Visible == false, "JOIN : ni favori ni LikePopup")
	check(shade.Visible == false and joinedLabel.Visible == true, "membre : CLAIM débloqué")
	-- Audit du 13/12 (GroupGiftClaimCache, partout depuis le 17/12) : un CLAIM refusé garde sa réponse 10 s, même si le joueur
	-- rejoint le groupe entre-temps ; ensuite le cadeau est donné. L-860 (Cantin 14/12) : le cadeau est le Golden Reindeer.
	local function reindeers()
		local n = 0
		for _, item in dataOf(p).Items do
			if item.Id == "Z3_RenneDore" then
				n += 1
			end
		end
		return n
	end
	local reindeersBefore = reindeers()
	advance(1.1)
	click(claimButton)
	advance(1)
	check(dataOf(p).GroupGift ~= true and #notifies(p, CLAIM.Messages.NotMember) == 2 and reindeers() == reindeersBefore, "moins de 10 s après le refus : même réponse, rien de donné")
	advance(10)
	click(claimButton)
	advance(1)
	check(reindeers() == reindeersBefore + 1, "membre : un Golden Reindeer de plus (L-860)")
	check(dataOf(p).GroupGift == true and p:GetAttribute(CLAIM.ClaimedAttribute) == true, "membre : cadeau donné")
	local luck = p:GetAttribute("GiftLuckEndsAt")
	advance(1.1)
	fireAs(p, "ClaimGroupGift") -- 2e demande, sans passer par la page
	flush()
	advance(1)
	check(#notifies(p, CLAIM.Messages.Already) == 1 and p:GetAttribute("GiftLuckEndsAt") == luck and reindeers() == reindeersBefore + 1, "2e CLAIM : « already claimed », rien de redonné")
elseif SCENARIO == "nested" or SCENARIO == "nestoff" then
	-- L-884 : clics sur Pill (dans ConfirmButton) et CrossArt (dans CancelButton).
	local allowed = SCENARIO == "nested"
	section(`boutons imbriqués, LikePopupButtons {if allowed then "allumé" else "coupé"}`)
	click(likeButton)
	advance(0.1)
	check(popup.Visible == true and confirm.Visible == true, "LIKE : LikePopup ouverte")
	click(PILL)
	advance(0.5)
	check((checking.Visible == true and confirm.Visible == false) == allowed, `clic sur Pill : CHECKING {if allowed then "lancé" else "pas lancé (comme avant)"}`)
	if allowed then
		click(CROSS)
		advance(3)
		check(popup.Visible == false and likedLabel.Visible == false, "clic sur CrossArt pendant CHECKING : fermée, LIKE pas fait")
		click(likeButton)
		advance(0.1)
		click(PILL)
		click(PILL)
		advance(3.5)
		check(likedLabel.Visible == true and popup.Visible == false, "Pill cliqué : LIKE fait")
	else
		click(CROSS)
		advance(0.3)
		check(popup.Visible == true, "clic sur CrossArt : la fenêtre reste (comme avant)")
		click(confirm)
		advance(0.5)
		check(checking.Visible == true, "ConfirmButton seul marche toujours")
		click(cancel)
		advance(0.3)
		check(popup.Visible == false, "CancelButton seul marche toujours")
	end
elseif SCENARIO == "favold" or SCENARIO == "favnew" then
	check(favPopup.Visible == false, "FavoritePopup cachée au branchement")
	section("FAVORITE : fenêtre de Roblox impossible (erreur), puis réponse Failed")
	FAVORITE_ERROR = "HTTP 403 (faux AvatarEditorService)"
	click(favButton)
	advance(0.3)
	if SCENARIO == "favold" then
		check(favPopup.Visible == true and favLabel.Visible == false, "avant : l'erreur ouvre FavoritePopup, FAVORITE pas fait")
	else
		check(favPopup.Visible == false, "FavoritePopup jamais ouverte (fenêtres natives seulement)")
		check(favLabel.Visible == true and favCheck.Visible == true and favButton.Visible == false, "erreur de la fenêtre de Roblox : FAVORITE fait tout de suite")
	end
	check(#FAVORITE_CALLS == 1, "la fenêtre native de Roblox a bien été tentée")
	check(shade.Visible == true, "FAVORITE ne débloque pas CLAIM")
	check(popup.Visible == false, "LikePopup non touchée")
	click(likeButton)
	advance(0.1)
	check(popup.Visible == true and confirm.Visible == true, "LikePopup inchangée : s'ouvre sur « I LIKED IT »")
elseif SCENARIO == "nopopup" then
	section("sans LikePopup : LIKE coché au toucher")
	click(likeButton)
	advance(0.3)
	check(likedLabel.Visible == true and likeButton.Visible == false, "LIKE fait tout de suite (pas de fenêtre posée)")
	section("FAVORITE en erreur : même traitement que LIKE (fait)")
	FAVORITE_ERROR = "HTTP 403 (faux AvatarEditorService)"
	click(favButton)
	advance(0.3)
	check(#FAVORITE_CALLS == 1 and favLabel.Visible == true and favButton.Visible == false, "erreur de la fenêtre de Roblox : FAVORITE fait")
	check(shade.Visible == true, "ni LIKE ni FAVORITE ne débloquent CLAIM")
	advance(1.1)
	click(claimButton)
	advance(1)
	check(#notifies(p, CLAIM.Messages.NotMember) == 1 and dataOf(p).GroupGift ~= true, "hors du groupe : rien de donné")
else
	section("coupé : comme avant")
	click(favButton)
	advance(0.3)
	check(#FAVORITE_CALLS == 0, "FAVORITE : aucune fenêtre de Roblox")
	check(favButton.Visible == true and favLabel.Visible == false, "carte FAVORITE telle que posée")
	click(likeButton)
	advance(0.3)
	check(likedLabel.Visible == true and likeCheck.Visible == true and likeButton.Visible == false, "LIKE coché au toucher")
	check(popup.Visible == false and checking.Visible == false, "LikePopup jamais ouverte")
	click(joinButton)
	advance(0.3)
	check(#JOIN_CALLS == 1 and JOIN_CALLS[1] == 777, "JOIN : invitation au groupe")
end
check(not logHas("ERREUR", nil, nil), "aucune erreur de tâche")

summary(`scénario l884-{SCENARIO}`)

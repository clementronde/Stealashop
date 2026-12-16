--!nocheck
-- Banc likesbot (Cantin 17/12, L-929 point 10 ; Features.ShopLikesBot / ShopLikesBotDev) : vrais ShopLikeService,
-- ShopLikeController, DataService (faux ProfileStore du harnais a53), PlotService et Net. PASS = "on" ou "off", posé par
-- run.sh. Symptôme (Clément, DEV, seul en jeu) : « liker les meilleurs objets toujours impossible » : autour de lui, sa
-- boutique, des parcelles libres et celle du bot, aucune invite ouverte. Règles écrites d'où se tirent les attendus (brief du
-- chef code, 17/12), jamais de la fonction testée :
--   allumé : la boutique du bot se like (invite ouverte), mêmes contrôles qu'une boutique de joueur (de près : 16 studs au
--   plus) ; un like par joueur tant que ce bot reste ; compte en mémoire seulement (aucun profil écrit), écrit dans LikeCount
--   (« 0 » à l'arrivée du bot, vidé à son départ) ; message « You liked Noob's shop! » ; ShopLiked(0) ; bot parti puis revenu :
--   tout repart de zéro ; parcelle libre : toujours rien ;
--   coupé : boutique du bot refusée, invite coupée, LikeCount jamais écrit (comme avant).

-- Complément du faux Roblox (absent du harnais a53) : Instance:FindFirstAncestor.
if Methods.FindFirstAncestor == nil then
	function Methods.FindFirstAncestor(self, name)
		local current = self.Parent
		while current ~= nil do
			if current.Name == name then
				return current
			end
			current = current.Parent
		end
		return nil
	end
end

-- Un socle BEST ITEM nu avec LikeCount (texte « ? ») sur chaque boutique ; l'invite se pose sur sa pièce.
local SOCLES = {}
for index = 1, 6 do
	local shop = SHOPS[index]
	local origin = shop.S.origin
	local socle = make("Model", { Name = "RarestDisplay" }, shop.model)
	local base = make("Part", { Name = "Base", Anchored = true, CFrame = origin * CFrame.new(0, 1, -46), Size = Vector3.new(6, 2, 6) }, socle)
	socle.PrimaryPart = base
	local gui = make("BillboardGui", { Name = "LikeGui" }, base)
	local label = make("TextLabel", { Name = "LikeCount", Text = "?" }, gui)
	SOCLES[index] = { base = base, label = label, at = origin * Vector3.new(0, 1, -46) }
end

moduleScript(SERVICES, "ShopLikeService", "server/Services/ShopLikeService.luau")
moduleScript(CONTROLLERS, "ShopLikeController", "client/Controllers/ShopLikeController.luau")
startServer()
local Plots = serverModule("PlotService")

local function profile()
	local data = newProfile8()
	data.Tutorial = { Step = 13, Done = true }
	return data
end
local function like(player, index, at)
	advance(0.6) -- LikeShop : 2 appels par seconde au plus (Net)
	moveTo(player, at)
	fireAs(player, "LikeShop", index)
	flush()
end
local function sentBot(player)
	return #remotes("ShopLiked", function(e)
		return e.to == player and e.args[1] == 0
	end)
end
local function promptOf(index)
	return SHOPS[index].model:FindFirstChild("ShopLikePrompt", true)
end
local function noProfileWrite(player)
	local data = dataOf(player)
	return data.ShopLikes == nil and data.LikedShops == nil
end

local ada = join("Ada", profile(), 9301)
advance(1.5)
local bob = join("Bob", profile(), 9302)
advance(1.5)
check(ada:GetAttribute("PlotIndex") == 1 and bob:GetAttribute("PlotIndex") == 2, "B0 Ada et Bob sur les boutiques 1 et 2")
local botPlot = Plots.ReserveForBot("Noob")
flush()
local botIndex = if botPlot then botPlot:GetAttribute("PlotIndex") else nil
check(botPlot ~= nil and type(botIndex) == "number" and botIndex >= 3 and botIndex <= 6 and botPlot:GetAttribute("OwnerUserId") == 0
	and botPlot:GetAttribute("BotName") == "Noob", `B0b le bot « Noob » prend une parcelle libre (trouvée {tostring(botIndex)}), OwnerUserId = 0`)
local free = if botIndex == 3 then 4 else 3 -- une parcelle libre, sans bot
local S = SOCLES[botIndex]
local near = S.at + Vector3.new(0, 0, -3)

-- Le client d'Ada (seule à regarder ses invites).
CLIENT_PLAYER = ada
Players.LocalPlayer = ada
clientModule("ShopLikeController").Start()
flush()

if PASS == "off" then
	section("C coupé : boutique du bot refusée, comme avant")
	check(S.label.Text == "?", `C1 LikeCount du bot jamais écrit (trouvé « {S.label.Text} »)`)
	local p = promptOf(botIndex)
	check(p ~= nil and p.Enabled == false, "C2 client : invite du bot posée mais coupée")
	like(ada, botIndex, near)
	check(S.label.Text == "?" and #notifies(ada, "You liked") == 0 and sentBot(ada) == 0, "C3 like de près : refusé, ni message ni ShopLiked")
	check(noProfileWrite(ada), "C4 aucun champ écrit chez Ada")
	like(ada, 2, SOCLES[2].at + Vector3.new(0, 0, -3))
	check(SOCLES[2].label.Text == "1" and #notifies(ada, "You liked Bob's shop!") == 1, "C5 boutique de Bob : like comme avant (1)")
	summary("scénario likesbot off")
	return
end

section("B1 le bot arrive")
check(S.label.Text == "0", `B1a LikeCount du bot = « 0 » (trouvé « {S.label.Text} »)`)
check(SOCLES[free].label.Text == "?", "B1b parcelle libre : LikeCount jamais écrit")

section("B2 client d'Ada : invites")
local pBot, pOwn, pBob, pFree = promptOf(botIndex), promptOf(1), promptOf(2), promptOf(free)
check(pBot ~= nil and pBot.Enabled == true, "B2a invite ouverte sur la boutique du bot")
check(pOwn ~= nil and pOwn.Enabled == false, "B2b coupée sur sa propre boutique")
check(pBob ~= nil and pBob.Enabled == true and pFree ~= nil and pFree.Enabled == false, "B2c ouverte chez Bob, coupée sur la parcelle libre")

section("B3 Ada like la boutique du bot")
advance(0.6)
moveTo(ada, near)
pBot.Triggered:Fire(ada)
flush()
check(S.label.Text == "1", `B3a LikeCount = « 1 » (trouvé « {S.label.Text} »)`)
check(#notifies(ada, "You liked Noob's shop!") == 1, "B3b message « You liked Noob's shop! »")
check(sentBot(ada) == 1 and pBot.Enabled == false, "B3c ShopLiked(0) reçu : invite du bot coupée")
check(pBob.Enabled == true, "B3d invite de Bob toujours ouverte")
check(noProfileWrite(ada), "B3e aucun profil écrit (ShopLikes, LikedShops d'Ada vides)")

section("B4 un like par joueur")
like(ada, botIndex, near)
check(S.label.Text == "1" and #notifies(ada, "You already liked this shop!") == 1, "B4a 2e like d'Ada : refusé, toujours 1")
like(bob, botIndex, S.at + Vector3.new(0, 0, -20))
check(S.label.Text == "1" and #notifies(bob, "You liked") == 0, "B4b Bob à 20 studs : refusé")
like(bob, botIndex, S.at + Vector3.new(15, 0, 0))
check(S.label.Text == "2" and #notifies(bob, "You liked Noob's shop!") == 1 and noProfileWrite(bob), "B4c Bob à 15 studs : accepté, 2, sans profil écrit")
check(dataOf(ada).ShopLikes == nil and dataOf(bob).ShopLikes == nil, "B4d les compteurs d'Ada et de Bob ne bougent pas")

section("B5 parcelle libre")
like(ada, free, SOCLES[free].at + Vector3.new(0, 0, -3))
check(SOCLES[free].label.Text == "?" and #notifies(ada, "You liked") == 1, "B5a parcelle libre : aucun like")

section("B6 le bot part puis revient")
Plots.ReleaseBot(botPlot)
flush()
check(S.label.Text == "", `B6a bot parti : LikeCount vidé (trouvé « {S.label.Text} »)`)
like(bob, botIndex, near)
check(S.label.Text == "" and #notifies(bob, "You liked") == 1, "B6b parcelle sans bot : like refusé")
local again = Plots.ReserveForBot("Noob")
flush()
check(again == botPlot and S.label.Text == "0", `B6c bot revenu : LikeCount « 0 » (trouvé « {S.label.Text} »)`)
check(pBot.Enabled == true, "B6d client : invite du bot rouverte")
like(ada, botIndex, near)
check(S.label.Text == "1" and #notifies(ada, "You liked Noob's shop!") == 2, "B6e Ada like de nouveau : 1")

section("B7 boutique de joueur inchangée")
like(ada, 2, SOCLES[2].at + Vector3.new(0, 0, -3))
check(SOCLES[2].label.Text == "1" and dataOf(bob).ShopLikes == 1 and #notifies(ada, "You liked Bob's shop!") == 1, "B7a Ada like Bob : 1, sauvegardé chez Bob")

summary("scénario likesbot on")

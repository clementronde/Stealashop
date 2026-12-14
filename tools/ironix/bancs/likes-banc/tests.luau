--!nocheck
-- Banc likes (Clément 14/12, Features.ShopLikes) : vrais ShopLikeService, ShopLikeController, DataService (faux ProfileStore du
-- harnais a53), PlotService et Net. PASS = "on" ou "off", posé par run.sh. Règles écrites d'où se tirent les attendus (brief du
-- chef code, 14/12 ; Config/ShopLikes), jamais de la fonction testée :
--   un like par joueur et par boutique (UserId du propriétaire), pour toujours ; pas le sien ; de près seulement (16 studs au
--   plus du point du like : LikePrompt du socle RarestDisplay, sinon sa pièce ; pas de socle : pas de like) ; compte chez le
--   propriétaire (ShopLikes), mémoire chez celui qui like (LikedShops["<UserId>"] = true), au plus 5 000 ; texte LikeCount ;
--   coupé : rien d'écrit, aucune invite.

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

-- Socles BEST ITEM ajoutés aux boutiques du harnais (avant le démarrage du serveur) :
--   1 : LikePrompt (Attachment à (4, 1, 0) de la pièce) et LikeCount ; 2 : LikeCount seul (invite sur la pièce) ;
--   3 : aucun socle ; 4 : socle nu ; 5 : aucun ; 6 : LikeCount seul.
local function addSocle(index, withPoint, withCount)
	local shop = SHOPS[index]
	local origin = shop.S.origin
	local socle = make("Model", { Name = "RarestDisplay" }, shop.model)
	local base = make("Part", { Name = "Base", Anchored = true, CFrame = origin * CFrame.new(0, 1, -46), Size = Vector3.new(6, 2, 6) }, socle)
	socle.PrimaryPart = base
	if withPoint then
		local point = make("Attachment", { Name = "LikePrompt" }, base)
		point.CFrame = CFrame.new(4, 1, 0)
	end
	local label = nil
	if withCount then
		local gui = make("BillboardGui", { Name = "LikeGui" }, base)
		label = make("TextLabel", { Name = "LikeCount", Text = "?" }, gui)
	end
	-- Point du like attendu, en coordonnées du monde (géométrie du harnais).
	local at = if withPoint then origin * Vector3.new(4, 2, -46) else origin * Vector3.new(0, 1, -46)
	return { base = base, label = label, at = at }
end
local S1 = addSocle(1, true, true)
local S2 = addSocle(2, false, true)
local S4 = addSocle(4, false, false)
local S6 = addSocle(6, false, true)

moduleScript(SERVICES, "ShopLikeService", "server/Services/ShopLikeService.luau")
moduleScript(CONTROLLERS, "ShopLikeController", "client/Controllers/ShopLikeController.luau")
startServer()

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
local function likedSent(player, ownerId)
	return #remotes("ShopLiked", function(e)
		return e.to == player and e.args[1] == ownerId
	end)
end
local function count(player)
	return dataOf(player).ShopLikes
end
-- Clés de LikedShops du joueur (jamais un UserId en clair : empreinte de 16 caractères hexadécimaux).
local function keysOf(liked)
	local keys = {}
	if type(liked) == "table" then
		for k, v in liked do
			if v == true then
				table.insert(keys, k)
			end
		end
	end
	return keys
end
local function likedKeys(player)
	return keysOf(dataOf(player).LikedShops)
end
local function likedCount(player)
	return #likedKeys(player)
end
-- Aucune clé en clair (UserId nu), toutes de 16 hexadécimaux, aucune ne contient l'UserId d'un joueur du banc.
local function plainFree(keys)
	for _, k in keys do
		if #k ~= 16 or string.match(k, "^%x+$") == nil or string.match(k, "^%d+$") ~= nil then
			return false
		end
		for _, id in { 9201, 9202, 9203, 9204, 9205, 9206 } do
			if k == tostring(id) then
				return false
			end
		end
	end
	return true
end
local function noPlainIds(player)
	return plainFree(likedKeys(player))
end
-- Un like donné à ce propriétaire est mémorisé : le serveur refuse le 2e (message « déjà liké »), sans compter deux fois.
local function likedBy(player, ownerId)
	return likedCount(player) >= 1 and noPlainIds(player)
end
local function promptOf(plotIndex)
	return SHOPS[plotIndex].model:FindFirstChild("ShopLikePrompt", true)
end

local ada = join("Ada", profile(), 9201)
advance(1.5)
local bob = join("Bob", profile(), 9202)
advance(1.5)
local cy = join("Cy", profile(), 9203)
advance(1.5)
check(ada:GetAttribute("PlotIndex") == 1 and bob:GetAttribute("PlotIndex") == 2 and cy:GetAttribute("PlotIndex") == 3, "L0 Ada, Bob, Cy sur les boutiques 1, 2, 3")
local near1 = S1.at + Vector3.new(0, 0, -3)

if PASS == "off" then
	section("C coupé : exactement comme avant")
	like(bob, 1, near1)
	check(count(ada) == nil and dataOf(bob).LikedShops == nil, "C1 like de près refusé : aucun champ écrit (ShopLikes, LikedShops)")
	check(S1.label.Text == "?" and S2.label.Text == "?", "C2 LikeCount jamais écrit")
	check(#remotes("ShopLiked") == 0 and #notifies(bob, "shop") == 0 and #notifies(ada, "shop") == 0, "C3 ni ShopLiked ni message")
	local dan = join("Dan", profile(), 9204)
	advance(1.5)
	CLIENT_PLAYER = dan
	Players.LocalPlayer = dan
	clientModule("ShopLikeController").Start()
	flush()
	check(promptOf(1) == nil and promptOf(2) == nil and promptOf(4) == nil, "C4 client : aucune invite « Like »")
	leave(ada)
	leave(bob)
	local savedAda, savedBob = SAVED["Player_9201"], SAVED["Player_9202"]
	check(savedAda ~= nil and savedAda.ShopLikes == nil and savedAda.LikedShops == nil, "C5 sauvegarde d'Ada sans ShopLikes ni LikedShops")
	check(savedBob ~= nil and savedBob.ShopLikes == nil and savedBob.LikedShops == nil, "C6 sauvegarde de Bob sans ShopLikes ni LikedShops")
	summary("scénario likes off")
	return
end

section("L1 compte affiché à l'arrivée de la boutique")
check(S1.label.Text == "0" and S2.label.Text == "0", `L1a LikeCount = « 0 » (trouvés « {S1.label.Text} », « {S2.label.Text} »)`)
check(count(ada) == nil and dataOf(ada).LikedShops == nil, "L1b chargement : rien d'écrit dans le profil")

section("L2 un like compte une fois")
like(bob, 1, near1)
check(count(ada) == 1, `L2a ShopLikes d'Ada = 1 (trouvé {tostring(count(ada))})`)
check(likedCount(bob) == 1 and noPlainIds(bob), "L2b LikedShops de Bob : 1 entrée, empreinte de 16 hexadécimaux, aucun UserId en clair")
check(S1.label.Text == "1", `L2c LikeCount = « 1 » (trouvé « {S1.label.Text} »)`)
check(#notifies(bob, "You liked Ada's shop!") == 1 and #notifies(ada, "Bob liked your shop!") == 1, "L2d message à Bob et à Ada")
check(likedSent(bob, 9201) == 1, "L2e ShopLiked(9201) envoyé à Bob")
like(bob, 1, near1)
check(count(ada) == 1 and S1.label.Text == "1", "L2f 2e like de Bob : refusé, toujours 1")
check(#notifies(bob, "You already liked this shop!") == 1, "L2g message « déjà liké »")

section("L3 sa propre boutique")
like(ada, 1, near1)
check(count(ada) == 1 and dataOf(ada).LikedShops == nil, "L3a Ada like sa boutique : refusé, rien d'écrit chez elle")
check(#notifies(ada, "You can't like your own shop.") == 1, "L3b message « pas la sienne »")

section("L4 de loin")
like(cy, 1, S1.at + Vector3.new(0, 0, -20))
check(count(ada) == 1 and dataOf(cy).LikedShops == nil, "L4a à 20 studs : refusé, rien d'écrit")
like(cy, 1, S1.at + Vector3.new(17, 0, 0))
check(count(ada) == 1 and dataOf(cy).LikedShops == nil, "L4b à 17 studs : refusé")
check(#notifies(cy, "shop") == 0, "L4c aucun message pour un like de loin")
like(cy, 1, S1.at + Vector3.new(15, 0, 0))
check(count(ada) == 2 and likedBy(cy, 9201) and S1.label.Text == "2", "L4d à 15 studs : accepté, 2")

section("L4b anti-triche")
local verifyBefore = #VERIFY_CALLS
VERIFY_VERDICT = false -- AntiCheatService.Verify : déplacement sanctionné
like(ada, 2, S2.at + Vector3.new(0, 0, 3))
VERIFY_VERDICT = true
check(#VERIFY_CALLS > verifyBefore and count(bob) == nil and likedCount(ada) == 0, "L4e Verify sanctionne (téléport juste avant) : refusé, rien d'écrit")

section("L5 socle sans LikePrompt, parcelle sans socle, parcelle libre, index faux")
like(ada, 2, S2.at + Vector3.new(0, 0, 3))
check(count(bob) == 1 and S2.label.Text == "1" and likedCount(ada) == 1 and noPlainIds(ada), "L5a boutique 2 : like près de la pièce du socle, 1")
like(ada, 3, SHOPS[3].S.spawn)
check(count(cy) == nil and likedCount(ada) == 1, "L5b boutique 3 sans socle : aucun like")
like(ada, 4, S4.at)
check(#notifies(ada, "You liked") == 1, "L5c boutique 4 libre : rien")
like(ada, 0, S4.at)
like(ada, 7, S4.at)
check(#notifies(ada, "You liked") == 1 and count(ada) == 2, "L5d index 0 et 7 : refusés (Net), rien ne change")

section("L6 client : invites")
local dan = join("Dan", profile(), 9204)
advance(1.5)
check(dan:GetAttribute("PlotIndex") == 4, "L6a Dan sur la boutique 4 (socle nu)")
CLIENT_PLAYER = dan
Players.LocalPlayer = dan
clientModule("ShopLikeController").Start()
flush()
local p1, p2, p4 = promptOf(1), promptOf(2), promptOf(4)
check(p1 ~= nil and p1.Parent ~= nil and p1.Parent.Name == "LikePrompt", "L6b boutique 1 : invite sur LikePrompt")
check(p2 ~= nil and p2.Parent == S2.base and p4 ~= nil and p4.Parent == S4.base, "L6c boutiques 2 et 4 : invite sur la pièce du socle")
check(promptOf(3) == nil, "L6d boutique 3 sans socle : aucune invite")
check(p1.Enabled == true and p2.Enabled == true and p4.Enabled == false, "L6e invite ouverte chez Ada et Bob, coupée sur sa propre boutique")
check(p1.ActionText == "Like" and p1.MaxActivationDistance == 10, "L6f « Like », 10 studs")
advance(0.6)
moveTo(dan, near1)
p1.Triggered:Fire(dan)
flush()
check(count(ada) == 3 and likedBy(dan, 9201), "L6g appui sur l'invite : LikeShop(1), Ada à 3")
check(p1.Enabled == false and p2.Enabled == true, "L6h ShopLiked reçu : invite de la boutique 1 coupée, celle de Bob ouverte")

section("L7 le compte survit à une sauvegarde puis un rechargement")
leave(ada)
check(S1.label.Text == "", "L7a boutique libérée : LikeCount vidé")
check(SAVED["Player_9201"] ~= nil and SAVED["Player_9201"].ShopLikes == 3, "L7b sauvegarde d'Ada : ShopLikes = 3")
leave(bob)
local savedBob = SAVED["Player_9202"]
check(savedBob ~= nil and savedBob.LikedShops ~= nil and #keysOf(savedBob.LikedShops) == 1 and plainFree(keysOf(savedBob.LikedShops)) and savedBob.LikedShops["9201"] == nil and savedBob.ShopLikes == 1, "L7c sauvegarde de Bob : LikedShops sans UserId en clair, ShopLikes = 1")
local ada2 = join("Ada", nil, 9201)
advance(1.5)
check(ada2:GetAttribute("PlotIndex") == 1 and count(ada2) == 3 and S1.label.Text == "3", `L7d Ada revient : 3 likes, LikeCount « 3 » (trouvé « {S1.label.Text} »)`)
local bob2 = join("Bob", nil, 9202)
advance(1.5)
check(likedSent(bob2, 9201) >= 1, "L7e Bob revient : ShopLiked(9201) renvoyé")
like(bob2, 1, near1)
check(count(ada2) == 3 and #notifies(bob2, "You already liked this shop!") == 1, "L7f Bob revenu : 2e like refusé, toujours 3")

section("L8 profils anciens, champs abîmés, mémoire pleine")
local eve = join("Eve", newProfile(6), 9205)
advance(1.5)
check(eve:GetAttribute("PlotIndex") == 5 and dataOf(eve) ~= nil and count(eve) == nil and dataOf(eve).LikedShops == nil, "L8a profil v6 : chargé, rien d'écrit")
local fayData = profile()
fayData.ShopLikes = "abc"
fayData.LikedShops = 5
local fay = join("Fay", fayData, 9206)
advance(1.5)
check(fay:GetAttribute("PlotIndex") == 6 and S6.label.Text == "0", `L8b ShopLikes abîmé : LikeCount « 0 » (trouvé « {S6.label.Text} »)`)
like(eve, 6, S6.at + Vector3.new(3, 0, 0))
check(count(fay) == 1 and S6.label.Text == "1" and likedBy(eve, 9206), "L8c Eve (profil v6) like Fay : 1")
like(fay, 1, near1)
check(likedBy(fay, 9201) and count(ada2) == 4, "L8d LikedShops abîmé chez Fay : remplacé, son like compte (Ada à 4)")
local full = {}
for n = 1, 5000 do
	full[tostring(n)] = true
end
dataOf(cy).LikedShops = full
like(cy, 6, S6.at + Vector3.new(3, 0, 0))
check(count(fay) == 1 and #notifies(cy, "You can't like more shops.") == 1, "L8e 5 000 boutiques déjà likées : refusé")
leave(eve)
local savedEve = SAVED["Player_9205"]
check(savedEve ~= nil and savedEve.LikedShops ~= nil and savedEve.LikedShops["9206"] == nil and #keysOf(savedEve.LikedShops) == 1 and plainFree(keysOf(savedEve.LikedShops)) and savedEve.ShopLikes == nil, "L8f sauvegarde d'Eve : sa mémoire, pas de compteur")

summary("scénario likes on")

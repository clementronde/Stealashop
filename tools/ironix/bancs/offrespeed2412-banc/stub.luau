---------------------------------------------------------------- ajouts offrespeed2412
-- Le jeu de la passe (GameId), Studio ou serveur publié, et les fenêtres d'achat de gamepass notées (rien n'est acheté).
PROMPTS = {} -- { player, id }
-- Boutique Robux : onglets demandés, prix de Roblox (id -> prix ; absent : pas de réponse), demandes, et TiersApi branchée ou non.
SHOP_TABS = {}
ROBLOX = {}
ROBLOX_DELAY = 0.2
ASKED = {}
SHOP_STARTED = true
SOURCES["stub/RobuxShopController"] = [==[
local S = {}
local read, asked = {}, {}
function S.OpenOn(tab)
	table.insert(SHOP_TABS, tab)
	game:GetService("Players").LocalPlayer.PlayerGui.UI_RobuxShop_v2.Enabled = true
	return true
end
local api = {
	price = function(id)
		if read[id] == nil and not asked[id] then
			asked[id] = true
			table.insert(ASKED, id)
			task.delay(ROBLOX_DELAY, function()
				read[id] = ROBLOX[id]
			end)
			return nil
		end
		return read[id]
	end,
}
function S.TiersApi()
	return if SHOP_STARTED then api else nil
end
return S
]==]
for side, old in table.clone(games) do
	games[side] = setmetatable({
		GameId = OS_GAME,
		GetService = function(_, name)
			if name == "MarketplaceService" then
				return {
					PromptGamePassPurchase = function(_, player, id)
						table.insert(PROMPTS, { player = player, id = id })
					end,
				}
			elseif name == "RunService" and (OS_PASS == "publie" or OS_PASS == "publiecoupe") then
				return setmetatable({ IsStudio = function() return false end }, { __index = old:GetService(name) })
			end
			return old:GetService(name)
		end,
	}, { __index = old })
end
-- Séance neuve du même joueur : modules du client oubliés, écrans et écoutes retirés.
function forgetClient()
	table.clear(caches.client)
	for _, remote in ReplicatedStorage.Remotes:GetChildren() do
		if remote:IsA("RemoteEvent") then
			table.clear(remote.OnClientEvent.handlers)
		end
	end
end

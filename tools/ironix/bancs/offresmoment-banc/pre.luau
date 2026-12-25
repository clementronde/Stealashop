-- Banc offresmoment : compléments du faux Roblox a60/a75 (collé après hautlibre/pre.luau : voit queue, caches, games, PROPS).
PROMPTS = {} -- fenêtres d'achat de Roblox demandées : { kind, id }
ROBLOX_PRICE = {} -- id de produit -> prix répondu par Roblox ; absent : pas de réponse
MARKET_DELAY = 0
for side, old in table.clone(games) do
	games[side] = {
		GetService = function(_, name)
			if name ~= "MarketplaceService" then
				return old:GetService(name)
			end
			return {
				PromptGamePassPurchase = function(_, _player, id) table.insert(PROMPTS, { kind = "Pass", id = id }) end,
				PromptProductPurchase = function(_, _player, id) table.insert(PROMPTS, { kind = "Product", id = id }) end,
				GetProductInfoAsync = function(_, id)
					taskLib.wait(MARKET_DELAY)
					if ROBLOX_PRICE[id] == nil then
						error("pas de réponse")
					end
					return { PriceInRobux = ROBLOX_PRICE[id] }
				end,
			}
		end,
	}
end
-- Courbe Quint (UiMotion), que ce faux Roblox n'a pas : jouée en Quart, le banc ne lit pas les mouvements.
local ease = EASE
function EASE(style, direction, u) return ease(if style == "Enum.EasingStyle.Quint" then "Enum.EasingStyle.Quart" else style, direction, u) end
-- Boutique Robux : ouvertures demandées { tab, key }, carte absente de l'écran (NO_CARD) ; le vrai contrôleur : partie « boutique ».
SHOP_OPENS = {}
SHOP_BUYS = {} -- packs achetés au clic (BuyOffer)
SPEED_PACKS = nil -- packs de Speed en vente ; nil : achats fermés
NO_CARD = false
SOURCES["stub/RobuxShopController"] = [==[
local S = { Models = {} }
local function open(tab, key)
	table.insert(SHOP_OPENS, { tab = tab, key = key })
	game:GetService("Players").LocalPlayer.PlayerGui.UI_RobuxShop_v2.Enabled = true
	return true
end
function S.Leave() game:GetService("Players").LocalPlayer.PlayerGui.UI_RobuxShop_v2.Enabled = false end
S.OpenOn = open
S.OpenOnOffer = open
function S.Models.tab(offer) return if NO_CARD then nil else offer.tab end
function S.CashPacks() return { { Key = "Cash10", Amount = 1e30, Price = 19 } } end
function S.TiersApi() return nil end
S.PriceFit = { refresh = function() end }
function S.SpeedPacks() return SPEED_PACKS end
function S.BuyOffer(key) table.insert(SHOP_BUYS, key) return true end
return S
]==]
SOURCES["stub/Empty"] = "return {}"
-- Séance neuve : tâches, modules du client et écoutes d'avant oubliés (sauf celles du faux Roblox : tweens).
local ownHandlers = table.clone(Heartbeat.handlers)
function newSession()
	table.clear(queue)
	table.clear(caches.client)
	table.clear(caches.server)
	table.clear(Heartbeat.handlers)
	table.move(ownHandlers, 1, #ownHandlers, 1, Heartbeat.handlers)
	local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
	if remotesFolder then
		remotesFolder:Destroy()
	end
end
-- Une ligne d'une source, changée pour la séance suivante ; rendue par restoreSources().
local originals = {}
function editSource(key, from, to)
	originals[key] = originals[key] or SOURCES[key]
	local first, last = string.find(SOURCES[key], from, 1, true)
	assert(first, `offresmoment : « {from} » introuvable dans {key}`)
	SOURCES[key] = string.sub(SOURCES[key], 1, first - 1) .. to .. string.sub(SOURCES[key], last + 1)
end
function restoreSources()
	for key, source in originals do
		SOURCES[key] = source
	end
	table.clear(originals)
end

--!strict
-- ShopLikeController (Clément 14/12, précisé par Cantin ; Features.ShopLikes / ShopLikesDev ; client) : sur le grand socle
-- « BEST ITEM » (RarestDisplay) de chaque boutique de joueur, une invite « Like » créée ici, côté client, sur LikePrompt
-- (Attachment ou BasePart du socle), sinon sur la pièce du socle (Config/ShopLikes.Anchor). L'appui envoie
-- LikeShop(PlotIndex) ; le serveur décide (ShopLikeService). L'invite est coupée sur sa propre boutique, sur une parcelle
-- libre ou celle du bot (OwnerUserId = 0), et sur une boutique déjà likée (ShopLiked du serveur, par UserId du propriétaire).
-- Rien n'est écrit dans le modèle de Clément en dehors de l'invite (enfant « ShopLikePrompt »). Interrupteur coupé (lu au
-- démarrage) : aucune invite.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ShopLikes = require(Shared:WaitForChild("Config"):WaitForChild("ShopLikes"))
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))
local Models = require(Shared:WaitForChild("Contract"):WaitForChild("Models"))

local OWNER_ATTRIBUTE = "OwnerUserId" -- PlotService
local INDEX_ATTRIBUTE = "PlotIndex" -- PlotService

local localPlayer = Players.LocalPlayer

local ShopLikeController = {}

local net: any = nil
local liked: { [number]: boolean } = {} -- UserId des propriétaires déjà likés (ShopLiked), pour la session
local prompts: { [Instance]: ProximityPrompt } = setmetatable({}, { __mode = "k" }) :: any
local watched: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any

local function refresh(plot: Instance)
	local prompt: ProximityPrompt? = prompts[plot]
	if prompt ~= nil and not prompt:IsDescendantOf(plot) then
		prompt = nil -- pièce sortie du streaming : l'invite est partie avec elle
	end
	if prompt == nil then
		local anchor = ShopLikes.Anchor(plot)
		if anchor == nil then
			return
		end
		local created = Instance.new("ProximityPrompt")
		created.Name = ShopLikes.PromptName
		created.ActionText = ShopLikes.PromptAction
		created.ObjectText = ShopLikes.PromptObject
		created.MaxActivationDistance = ShopLikes.PromptDistance
		created.HoldDuration = ShopLikes.PromptHold
		created.RequiresLineOfSight = false
		created.Triggered:Connect(function(who: Player)
			local index = plot:GetAttribute(INDEX_ATTRIBUTE)
			if who == localPlayer and type(index) == "number" then
				net.Client.LikeShop:Fire(index)
			end
		end)
		prompts[plot] = created -- avant le Parent : DescendantAdded (plus bas) ne doit pas en créer une 2e
		created.Parent = anchor
		prompt = created
	end
	local owner = plot:GetAttribute(OWNER_ATTRIBUTE)
	local open = type(owner) == "number" and owner ~= 0 and owner ~= localPlayer.UserId and not liked[owner];
	(prompt :: ProximityPrompt).Enabled = open
end

local function watch(plot: Instance)
	-- Le modèle rangé (ReplicatedStorage/Assets/Plots) n'a pas d'invite : seules ses copies posées dans Workspace.
	if watched[plot] or not plot:IsDescendantOf(workspace) then
		return
	end
	watched[plot] = true
	plot:GetAttributeChangedSignal(OWNER_ATTRIBUTE):Connect(function()
		refresh(plot)
	end)
	-- Socle arrivé plus tard (streaming) : l'invite se pose quand une pièce du socle arrive.
	plot.DescendantAdded:Connect(function(descendant: Instance)
		local prompt: ProximityPrompt? = prompts[plot]
		if prompt ~= nil and prompt:IsDescendantOf(plot) then
			return
		end
		if descendant.Name == ShopLikes.SocleName or descendant:FindFirstAncestor(ShopLikes.SocleName) ~= nil then
			refresh(plot)
		end
	end)
	refresh(plot)
end

function ShopLikeController.Start()
	if not LiveFeatures.On("ShopLikes") then
		return
	end
	net = require(Shared:WaitForChild("Net"):WaitForChild("Net") :: ModuleScript) :: any
	net.Client.ShopLiked:Connect(function(ownerId: number)
		if type(ownerId) ~= "number" then
			return
		end
		liked[ownerId] = true
		for plot in prompts do
			refresh(plot)
		end
	end)
	local tag = Models.Plot.Tag :: string
	CollectionService:GetInstanceAddedSignal(tag):Connect(watch)
	for _, plot in CollectionService:GetTagged(tag) do
		watch(plot)
	end
end

return ShopLikeController

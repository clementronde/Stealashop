--!strict
-- Shared/StoreSmash/Film (L-953 suite, Cantin 17/12 tard : « si on allume le film et la casse ensemble, il faut caler sur le
-- film ») : la chronologie du film d'ouverture V29 de Clément, lue sans aucune instance de scène, pour que la casse F27
-- (Shared/StoreSmash/Volume, bloc ADAPT (5)) grossisse l'objet au rythme du film au lieu de la courbe F27. Même calcul sur
-- le serveur (StoreSmashService, qui décide des impacts) et chez chaque client (StoreSmashController, objet du spectateur).
--
-- Rien n'est recopié du film : `Rendu.timeline(result).sample(t)` de son fichier (ShelfOpen/V29/Rendu, importé tel quel ;
-- « courbe exposée sans aucune instance pour le volume de contact et le minutage serveur ») donne le poids et l'échelle de
-- chaque instant. Le fichier est lu là où Script Sync le pose (miroir de src/client : StarterPlayerScripts/Client, vu du
-- serveur comme du client ; chez le client, d'abord sa copie de PlayerScripts).
--
-- Interrupteur : Features.UnboxV29 / UnboxV29Dev (celui du film, lu à chaque ouverture, comme CinemaV29Scene.Enabled).
-- Coupé, objet hors du film (hors tirage, sans modèle, sans cote : la v22b chez l'ouvreur) ou fichier introuvable : nil,
-- la courbe F27 comme avant.
--
-- L'Index de la zone (Pool) est la règle unique du film : CinemaV29Scene.Index la lit aussi. Il fixe la révélation
-- (0,38 s quand le gagnant est le premier de sa zone, sinon 1,49 s ou 2,64 s).
--
-- API :
--   Film.On() -> boolean
--   Film.Pool(models, winner) -> { entrée }?      objets de la zone du gagnant, triés par cote puis identifiant
--   Film.For(itemId, kg) -> ((scaleAt) -> Timeline?)?
--       Timeline = { reveal, mark, duration, at(t) -> (kg, échelle) } ; mark : instant où le film atteint le poids final

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = script.Parent.Parent.Config
local Items = require(Config.Items) :: any
local ItemOdds = require(script.Parent.Parent.ItemOdds) :: any

local Film = {}

export type Timeline = { reveal: number, mark: number, duration: number, at: (t: number) -> (number, number) }

function Film.On(): boolean
	local ok, on = pcall(function(): boolean
		local features = require(Config.Features) :: any
		if features.UnboxV29 == true then
			return true
		end
		if features.UnboxV29Dev ~= true then
			return false
		end
		local ids = Config:FindFirstChild("ProductIds")
		return ids ~= nil and ids:IsA("ModuleScript") and (require(ids :: any) :: any).IsDev == true
	end)
	return ok and on == true
end

local function inDraw(item: any): boolean
	return item.DrawWeight > 0 and not item.Exclusive and not item.OutOfDraw and not item.TutorialOnly
end

function Film.Pool(models: Instance, winner: any): { any }?
	local pool: { any } = {}
	local found = 0
	for _, item in Items.List do
		if item.Zone == winner.Zone and inDraw(item) then
			local odds = ItemOdds.OneIn(item.Id, nil)
			local model = models:FindFirstChild(item.Asset, true)
			if type(odds) == "number" and odds > 0 and odds < math.huge and model ~= nil and model:IsA("Model") then
				table.insert(pool, { Id = item.Id, DisplayName = item.DisplayName, Rarity = item.Rarity, Odds = odds, Model = model })
				if item.Id == winner.Id then
					found += 1
				end
			end
		end
	end
	if found ~= 1 then
		return nil
	end
	table.sort(pool, function(a: any, b: any): boolean
		if a.Odds == b.Odds then
			return a.Id < b.Id
		end
		return a.Odds < b.Odds
	end)
	return pool
end

-- Le fichier du film (jamais copié ici). Introuvable ou en erreur : nil.
local function child(root: Instance?, path: { string }): Instance?
	local node = root
	for _, name in path do
		if node == nil then
			return nil
		end
		node = node:FindFirstChild(name)
	end
	return node
end
local RENDU = { "Client", "Controllers", "ShelfOpen", "V29", "Rendu" }
local function rendu(): any
	local ok, result = pcall(function(): any
		local module: Instance? = nil
		if RunService:IsClient() then
			local player = game:GetService("Players").LocalPlayer
			module = child(if player then player:FindFirstChild("PlayerScripts") else nil, RENDU)
		end
		if module == nil then
			module = child(game:GetService("StarterPlayer"):FindFirstChild("StarterPlayerScripts"), RENDU)
		end
		if module == nil or not module:IsA("ModuleScript") then
			return nil
		end
		return require(module :: any) :: any
	end)
	return if ok and type(result) == "table" and type(result.timeline) == "function" then result else nil
end

function Film.For(itemId: string, kg: number): ((scaleAt: (number) -> number) -> Timeline?)?
	if not Film.On() then
		return nil
	end
	local item = Items.ById[itemId]
	if item == nil or not inDraw(item) or type(kg) ~= "number" or not (kg > 0 and kg < math.huge) then
		return nil
	end
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local models = if assets then assets:FindFirstChild("Items") else nil
	local pool = if models then Film.Pool(models, item) else nil
	local Rendu = rendu()
	if pool == nil or Rendu == nil then
		return nil
	end
	local odds = 1
	for _, entry in pool do
		if entry.Id == item.Id then
			odds = entry.Odds -- la cote ne change aucun instant du film (texte seulement)
		end
	end
	return function(scaleAt: (number) -> number): Timeline?
		local ok, line = pcall(Rendu.timeline, { ItemId = item.Id, Weight = kg, Zone = item.Zone, Index = pool, Odds = odds, ScaleAt = scaleAt })
		if not ok or type(line) ~= "table" then
			return nil
		end
		local duration: number, reveal: number = line.duration, line.reveal
		local function at(t: number): (number, number)
			local sample = line.sample(math.clamp(t, 0, duration))
			return sample.mass, sample.k
		end
		-- Premier instant où le film affiche le poids final (le poids n'y arrive qu'à la fin du dernier palier).
		local okMark, mark = pcall(function(): number
			local a, b = reveal, duration
			for _ = 1, 40 do
				local m = (a + b) * 0.5
				if (at(m)) >= kg then
					b = m
				else
					a = m
				end
			end
			return b
		end)
		if not okMark then
			return nil
		end
		return { reveal = reveal, mark = mark, duration = duration, at = at }
	end
end

return Film

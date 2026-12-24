--!strict
-- PvP/OwnGlass (L-1044, Clément 24/12 : « est-ce qu'on peut taper les joueurs quand on est dans notre magasin et qu'ils sont en
-- train de taper notre vitre ? »), sous Features.HitThroughOwnGlass / …Dev (lu à chaque coup : Config/LiveFeatures.Hot). Module
-- d'aide de PvPService, dans un sous-dossier de Services : le Loader ne le charge pas. Absent (faux arbre d'un banc) ou coupé :
-- la vitre bloque le coup, comme avant.
--
-- Pourquoi elle bloquait : chez le propriétaire, sa porte coulisse quand il approche (PlotDoorController), mais sur le serveur
-- ses vantaux restent fermés et solides ; le rayon du coup (BatService, RespectCanCollide) butait dessus.
--
-- Qui et quand : PvPService (BatService.GlassPass). Ici, seulement ce qui se laisse traverser dans la boutique `plot` :
--   - sa vitrine à casser, `Window` (la même que WindowService : vantaux et leurs cadres) ;
--   - ses murs invisibles (GlassThrow.BarrierContainers : PlotBarrier, Stage_j/Barriers), là où la ligne du coup passe par une
--     vitre `Pane_*` montrée (façade, côtés, fond, étage). Ces vitres-là n'ont pas de collision : c'est le mur invisible, plus
--     grand qu'elles, qui bloque.
-- Tout le reste arrête le coup : poteaux, colonnes, linteau, soubassements, sols, meubles, vitres des autres boutiques.
-- Lecture seule : aucune vitre n'est touchée, aucun dégât.
--
-- API (serveur, sans yield) :
--   OwnGlass.On() -> boolean
--   OwnGlass.Pass(plot) -> CatchReach.Pass

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local CatchReach = require(Shared.CatchReach)
local GlassThrow = require(Shared.Config.GlassThrow)
local LiveFeatures = require(Shared.LiveFeatures)
local ShopGlass = require(Shared.ShopGlass)

local WINDOW_NAME = "Window" -- contrat 10.4, comme WindowService

local OwnGlass = {}

function OwnGlass.On(): boolean
	return LiveFeatures.On("HitThroughOwnGlass")
end

-- La ligne de `from` à `to` passe-t-elle par la vitre `pane` (d'une face à l'autre, dans sa largeur et sa hauteur) ?
local function crosses(pane: BasePart, from: Vector3, to: Vector3): boolean
	local size = pane.Size
	local thin = if size.X <= size.Y and size.X <= size.Z then Vector3.xAxis elseif size.Y <= size.Z then Vector3.yAxis else Vector3.zAxis
	local a, b = pane.CFrame:PointToObjectSpace(from), pane.CFrame:PointToObjectSpace(to)
	local before, after = a:Dot(thin), b:Dot(thin)
	if before * after >= 0 then
		return false -- les deux du même côté
	end
	local p = a + (b - a) * (before / (before - after))
	return math.abs(p.X) <= size.X / 2 and math.abs(p.Y) <= size.Y / 2 and math.abs(p.Z) <= size.Z / 2
end

local function isBarrier(plot: Model, part: Instance): boolean
	local current: Instance? = part
	while current ~= nil and current ~= plot do
		if table.find(GlassThrow.BarrierContainers, current.Name) ~= nil then
			return part:IsDescendantOf(plot)
		end
		current = current.Parent
	end
	return false
end

-- Vitres montrées de la boutique, étage compris (les siennes ne sont pas taguées : Shared/ShopGlass).
local function panesOf(plot: Model): { BasePart }
	local panes = ShopGlass.Collect(plot, CollectionService:GetTagged(ShopGlass.Tag))
	local floor = ShopGlass.Floor(plot)
	if floor ~= nil then
		for _, pane in ShopGlass.FloorPanes(floor) do
			if ShopGlass.Shown(pane) then
				table.insert(panes, pane)
			end
		end
	end
	return panes
end

function OwnGlass.Pass(plot: Model): CatchReach.Pass
	local window = plot:FindFirstChild(WINDOW_NAME) or plot:FindFirstChild(WINDOW_NAME, true)
	return function(part: Instance, from: Vector3, to: Vector3): boolean
		if window ~= nil and (part == window or part:IsDescendantOf(window)) then
			return true
		end
		if not isBarrier(plot, part) then
			return false
		end
		for _, pane in panesOf(plot) do
			if crosses(pane, from, to) then
				return true
			end
		end
		return false
	end
end

return OwnGlass

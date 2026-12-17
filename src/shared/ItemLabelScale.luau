--!strict
-- Étiquette des objets proportionnelle à leur taille (Cantin, 17/12 tard ; Features.ItemLabelScale / ItemLabelScaleDev ;
-- valeurs dans Config/ItemLabelScale, branchement dans ItemLabelScaleController, côté client).
--
-- Règle : l'étiquette au-dessus d'un objet (BB_Item exposé ou tenu en main, BB_Carry porté ou tombé au sol, copie locale de
-- BB_HeldIncome en main) grandit comme le modèle grandit avec son poids : facteur = échelle du poids de l'objet / échelle du
-- poids de référence (10 kg), avec la fonction de taille du modèle (Mutations.Scale : courbe Config/Weight, son repli sur la
-- mutation de taille pour un objet d'avant le poids) et le plafond que le serveur applique au modèle : exposé, celui du
-- présentoir (Weight.DisplayMaxScale) ; porté, tombé, en main, celui du porté (Weight.CarryMaxScale). Exposé et réduit pour
-- tenir sur son présentoir (attribut FitScale de DisplayService) : × cette réduction (sa taille réelle). Jamais sous
-- MinFactor (×1, la taille d'aujourd'hui) ; au plus MaxFactor s'il est posé (aucun : Cantin).
-- Ne dépend que de valeurs répliquées identiques chez tous les clients (attributs Weight, MutationSize, FitScale posés par le
-- serveur sur le modèle, tag DisplayItem, valeurs du billboard de Clément) : chaque joueur voit la même taille d'étiquette.
--
-- Application (Apply) : seulement l'échelle de l'étiquette entière : la partie en studs de Size (les pixels de Clément gardés),
-- StudsOffset relevé pour que le bas de l'étiquette reste au même endroit au-dessus de l'objet (SizeOffset de Clément
-- compris : BB_Item et BB_Carry, posés par leur bas, ne bougent pas ; BB_HeldIncome, centré, monte de la moitié de ce qu'il
-- gagne), MaxDistance × le facteur (Config). Couleurs, polices, disposition interne : intouchées (textes TextScaled et
-- contours en ScaledSize suivent seuls).

local Config = script.Parent.Config
local LabelConfig = require(Config.ItemLabelScale)
local Mutations = require(Config.Mutations)
local Weight = require(Config.Weight)

export type Kind = "Display" | "Carry"
export type Base = { Size: UDim2, StudsOffset: Vector3, MaxDistance: number }

local ItemLabelScale = {}

local function finite(value: any): boolean
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

-- Facteur (×) de l'étiquette d'un objet de type `kind` qui pèse `weight` kg (attribut Weight ; absent : celui de sa mutation
-- de taille `sizeId`, attribut MutationSize), réduit de `fit` (attribut FitScale, exposé seulement ; absent : 1).
function ItemLabelScale.Factor(kind: Kind, weight: any, sizeId: any, fit: any): number
	local cap = if kind == "Display" then Weight.DisplayMaxScale else Weight.CarryMaxScale
	local mutation: any = if type(sizeId) == "string" then { Size = sizeId } else nil
	local okScale, scale = pcall(Mutations.Scale, mutation, if finite(weight) then weight else nil, cap)
	local okRef, reference = pcall(Mutations.Scale, nil, LabelConfig.ReferenceKg, cap)
	if not okScale or not okRef or not finite(scale) or not finite(reference) or reference <= 0 then
		return LabelConfig.MinFactor
	end
	local factor = scale / reference
	if kind == "Display" and finite(fit) and fit > 0 and fit < 1 then
		factor *= fit
	end
	local top = LabelConfig.MaxFactor
	if top ~= nil and factor > top then
		factor = top
	end
	return if factor > LabelConfig.MinFactor then factor else LabelConfig.MinFactor
end

-- Facteur de l'étiquette du modèle `model` (attributs répliqués), `display` : objet exposé (tag DisplayItem).
function ItemLabelScale.FactorOf(model: Instance, display: boolean): number
	return ItemLabelScale.Factor(
		if display then "Display" else "Carry",
		model:GetAttribute(Weight.Attribute),
		model:GetAttribute("MutationSize"),
		if display then model:GetAttribute(Weight.FitScaleAttribute) else nil
	)
end

-- Valeurs de `gui` à ×1 (celles que le serveur ou le code de l'étiquette a posées), à garder avant la première mise à l'échelle.
function ItemLabelScale.BaseOf(gui: BillboardGui): Base
	return { Size = gui.Size, StudsOffset = gui.StudsOffset, MaxDistance = gui.MaxDistance }
end

-- Met `gui` à `factor` fois ses valeurs `base` (×1 : `base` telle quelle).
function ItemLabelScale.Apply(gui: BillboardGui, base: Base, factor: number)
	local f = if finite(factor) and factor > 0 then factor else 1
	local size = base.Size
	local height = size.Y.Scale
	gui.Size = UDim2.new(size.X.Scale * f, size.X.Offset, height * f, size.Y.Offset)
	-- bas de l'étiquette (StudsOffset + Size × (SizeOffset − 0,5) en hauteur) gardé à la même place
	local lift = (f - 1) * height * (0.5 - gui.SizeOffset.Y)
	gui.StudsOffset = base.StudsOffset + Vector3.new(0, lift, 0)
	if LabelConfig.ScaleMaxDistance then
		gui.MaxDistance = base.MaxDistance * f
	end
end

return ItemLabelScale

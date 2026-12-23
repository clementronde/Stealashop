--!strict
-- CovetedFxController (client, L-1007 ; Features.CovetedItems) : texte et feu de Clément sur un objet convoité (visuel choisi le
-- 23/12 : le feu sort du chiffre, l'objet reste visible ; docs/claude/notes/2026-12-23_valide_matin/stolen_x3_x5_x10.md).
-- Suit les modèles exposés (tag DisplayItem), portés ou tenus en main (CarriedItem) ; attributs StolenCount et StolenTier
-- posés par le serveur (Config/Coveted), absents quand l'interrupteur est coupé.
--   Texte : TextLabel StolenLabel dans l'étiquette du modèle (BB_Item, BB_Carry), montré dès le palier 1, caché en dessous, avec
--     tout ce qui est rangé à côté de lui dans le Folder « Convoite ». Avec son enfant StolenFront : « x{N} » dans les deux
--     (« STOLEN » est dessiné à part). Sans StolenFront (ancien texte) : « STOLEN x{N} ».
--     Couleurs : attributs du modèle FX_Coveted_<palier> : TexteHaut, TexteMilieu, TexteBas (UIGradient « Degrade » de
--     StolenFront), TexteContour (son UIStroke), Grandeur (UIScale du texte). Un attribut absent : rien n'est touché.
--   Feu : palier 1 à 3, une copie de ReplicatedStorage/Assets/FX/FX_Coveted_<palier> (Model). Les Attachment enfants de sa pièce
--     Root (particules, lumières, Beam dedans) vont sur l'objet. Trois places :
--       SurEtiquette = true : au point de l'étiquette (son Adornee), Hauteur studs plus haut (× l'agrandissement de l'étiquette,
--         ItemLabelScaleController : sinon le feu d'un objet lourd resterait sous son chiffre), toujours droit ; il suit ce
--         point (flottement, tour à l'encaissement, objet penché en main). Sa position dans Root ne compte pas ;
--       CoteObjet (studs, le signe donne le côté) et HauteurObjet (0 = bas de l'objet, 1 = haut) : à côté de l'objet ;
--       sans attribut : Root au centre de la boîte de l'objet.
--     Attribut ReferenceSize du modèle (studs), facultatif : l'effet est agrandi du plus grand côté de l'objet / ReferenceSize.
--     Au plus Coveted.MaxFires feux à la fois, les plus proches de la caméra ; les autres gardent le texte seul. Même règle de
--     distance que les halos des objets exposés (Config/DisplayHalo) ; rien avec VISUAL EFFECTS sur OFF, ni quand
--     l'étiquette est éteinte (objet en main sous antivol, HeldIncomeController).
-- Élément ou modèle pas livré : rien de montré, aucun visuel de remplacement.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
local Coveted = require(Config:WaitForChild("Coveted"))
local DisplayHalo = require(Config:WaitForChild("DisplayHalo"))
local LabelConfig = require(Config:WaitForChild("ItemLabelScale"))
local Settings = require(Config:WaitForChild("Settings"))

local TAGS = { "DisplayItem", "CarriedItem" } -- DisplayService ; CarryService et HeldItemService
local LABEL_FOLDER = "Convoite"
local STOLEN_LABEL = "StolenLabel"
local STOLEN_FRONT = "StolenFront"
local STOLEN_TEXT = "x%d" -- Clément 23/12 : « STOLEN » est dessiné à part
local OLD_STOLEN_TEXT = "STOLEN x%d" -- StolenLabel sans StolenFront (Clément 22/12)
local GRADIENT = "Degrade"
local ON_LABEL = "SurEtiquette"

type Follow = { copy: Attachment, height: number, turn: CFrame }
type Watch = {
	connections: { RBXScriptConnection },
	copies: { Attachment },
	follows: { Follow }, -- copies posées sur l'étiquette
	following: RBXScriptConnection?, -- le point de l'étiquette a bougé
	tier: number,
	lit: boolean,
}
type Candidate = { model: Model, entry: Watch, anchor: BasePart, fx: Model, rank: number }

local CovetedFxController = {}

local watched: { [Model]: Watch } = {}

local function clear(entry: Watch)
	if entry.following then
		entry.following:Disconnect()
		entry.following = nil
	end
	for _, copy in entry.copies do
		copy:Destroy()
	end
	table.clear(entry.copies)
	table.clear(entry.follows)
	entry.lit = false
end

local function anchorOf(model: Model): BasePart?
	return model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
end

local function assetsFolder(name: string): Instance?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	return if assets then assets:FindFirstChild(name) else nil
end

local function effectOf(tier: number): Model?
	local folder = assetsFolder("FX")
	local fx = if folder then folder:FindFirstChild(Coveted.FxPrefix .. tostring(tier)) else nil
	return if fx and fx:IsA("Model") then fx else nil
end

local function labelOf(model: Model): BillboardGui?
	for _, name in LabelConfig.Labels do
		local gui = model:FindFirstChild(name, true)
		if gui and gui:IsA("BillboardGui") then
			return gui
		end
	end
	return nil
end

local function pointOf(gui: BillboardGui?): Attachment?
	local point = if gui then gui.Adornee else nil
	return if point and point:IsA("Attachment") then point else nil
end

-- Agrandissement en cours de l'étiquette, par rapport au modèle de Clément (1 : sa taille).
local function labelFactor(gui: BillboardGui): number
	local folder = assetsFolder("UI")
	local template = if folder then folder:FindFirstChild(gui.Name) else nil
	local height = if template and template:IsA("BillboardGui") then template.Size.Y.Scale else 0
	return if height > 0 then gui.Size.Y.Scale / height else 1
end

local function placeOnLabel(model: Model, entry: Watch)
	if #entry.follows == 0 then
		return
	end
	local gui = labelOf(model)
	local point = pointOf(gui)
	if gui == nil or point == nil then
		return
	end
	local base = point.WorldPosition + Vector3.new(0, gui.StudsOffset.Y, 0)
	local factor = labelFactor(gui)
	for _, follow in entry.follows do
		follow.copy.WorldCFrame = CFrame.new(base + Vector3.new(0, follow.height * factor, 0)) * follow.turn
	end
end

local function numberOf(inst: Instance, name: string): number?
	local value = inst:GetAttribute(name)
	return if type(value) == "number" then value else nil
end

local function addEffect(model: Model, anchor: BasePart, entry: Watch, fx: Model)
	local box, size = model:GetBoundingBox()
	local copy = fx:Clone()
	local reference = fx:GetAttribute("ReferenceSize")
	if type(reference) == "number" and reference > 0 then
		copy:ScaleTo(copy:GetScale() * math.max(size.X, size.Y, size.Z) / reference)
	end
	local root = copy:FindFirstChild("Root")
	local center = anchor.CFrame:ToObjectSpace(box)
	local point = pointOf(labelOf(model))
	if root then
		for _, child in root:GetChildren() do
			if not child:IsA("Attachment") then
				continue
			end
			if child:GetAttribute(ON_LABEL) == true then
				local holder = if point then point.Parent else nil
				if holder == nil then
					continue -- pas d'étiquette : pas de chiffre, donc pas de feu
				end
				table.insert(entry.follows, { copy = child, height = numberOf(child, "Hauteur") or 0, turn = child.CFrame.Rotation })
				child.Parent = holder
			else
				local side, up = numberOf(child, "CoteObjet"), numberOf(child, "HauteurObjet")
				local at = child.CFrame.Position
				local x = if side then (size.X / 2 + math.abs(side)) * (if side < 0 then -1 else 1) else at.X
				local y = if up then (up - 0.5) * size.Y else at.Y
				child.CFrame = center * CFrame.new(x, y, at.Z) * child.CFrame.Rotation
				child.Parent = anchor
			end
			table.insert(entry.copies, child)
		end
	end
	copy:Destroy()
	if point and #entry.follows > 0 then
		placeOnLabel(model, entry)
		-- ItemIdleController n'écrit le point que quand sa pièce tourne sans lui (Spin_, Wave_, encaissement) ; en simple
		-- flottement, la pièce emporte déjà le point et le feu.
		entry.following = point:GetPropertyChangedSignal("CFrame"):Connect(function()
			placeOnLabel(model, entry)
		end)
	end
end

-- Feux des Coveted.MaxFires objets les plus proches de la caméra, retirés au loin (les écarts évitent un clignotement à la
-- limite de distance et entre deux objets aussi proches).
local function review()
	local camera = Workspace.CurrentCamera
	local allowed = camera ~= nil and not Settings.VfxReduced(Players.LocalPlayer)
	local limit = DisplayHalo.EffectsDistance
	local candidates: { Candidate } = {}
	for model, entry in watched do
		if entry.tier < 1 then
			continue
		end
		local anchor = if allowed then anchorOf(model) else nil
		local fx = if anchor then effectOf(entry.tier) else nil
		local gui = if fx then labelOf(model) else nil
		if anchor and fx and (gui == nil or gui.Enabled) then
			local distance = (anchor.Position - camera.CFrame.Position).Magnitude
			if limit <= 0 or distance <= (if entry.lit then limit + DisplayHalo.EffectsMargin else limit) then
				local rank = if entry.lit then distance - Coveted.FireSwapMargin else distance
				table.insert(candidates, { model = model, entry = entry, anchor = anchor, fx = fx, rank = rank })
				continue
			end
		end
		clear(entry)
	end
	table.sort(candidates, function(a: Candidate, b: Candidate): boolean
		return a.rank < b.rank
	end)
	for index = Coveted.MaxFires + 1, #candidates do
		clear(candidates[index].entry)
	end
	for index = 1, math.min(Coveted.MaxFires, #candidates) do
		local candidate = candidates[index]
		if candidate.entry.lit then
			placeOnLabel(candidate.model, candidate.entry) -- objet penché en main, étiquette agrandie depuis
		else
			candidate.entry.lit = true
			addEffect(candidate.model, candidate.anchor, candidate.entry, candidate.fx)
		end
	end
end

-- Couleurs du palier, portées par son modèle FX_Coveted.
local function paint(label: TextLabel, front: TextLabel, tier: number)
	local fx = effectOf(tier)
	if fx == nil then
		return
	end
	local top, middle, bottom = fx:GetAttribute("TexteHaut"), fx:GetAttribute("TexteMilieu"), fx:GetAttribute("TexteBas")
	local gradient = front:FindFirstChild(GRADIENT)
	if gradient and gradient:IsA("UIGradient") and typeof(top) == "Color3" and typeof(middle) == "Color3" and typeof(bottom) == "Color3" then
		gradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, top),
			ColorSequenceKeypoint.new(0.5, middle),
			ColorSequenceKeypoint.new(1, bottom),
		})
	end
	local outline = fx:GetAttribute("TexteContour")
	local stroke = front:FindFirstChildOfClass("UIStroke")
	if stroke and typeof(outline) == "Color3" then
		stroke.Color = outline
	end
	local grandeur = numberOf(fx, "Grandeur")
	local scale = label:FindFirstChildWhichIsA("UIScale", true)
	if scale and grandeur and grandeur > 0 then
		scale.Scale = grandeur
	end
end

local function writeText(model: Model, tier: number)
	local label = model:FindFirstChild(STOLEN_LABEL, true)
	if label == nil or not label:IsA("TextLabel") then
		return
	end
	local shown = tier >= 1
	if shown then
		local count = numberOf(model, Coveted.CountAttribute) or 0
		local front = label:FindFirstChild(STOLEN_FRONT)
		if front and front:IsA("TextLabel") then
			label.Text = string.format(STOLEN_TEXT, count)
			front.Text = label.Text
			paint(label, front, tier)
		else
			label.Text = string.format(OLD_STOLEN_TEXT, count)
		end
	end
	label.Visible = shown
	local folder = label.Parent
	if folder and folder:IsA("Folder") and folder.Name == LABEL_FOLDER then
		for _, child in folder:GetChildren() do
			if child:IsA("GuiObject") then
				child.Visible = shown -- « STOLEN », dessiné à part : un Folder n'a pas de Visible
			end
		end
	end
end

local function refresh(model: Model, entry: Watch)
	clear(entry)
	local tier = model:GetAttribute(Coveted.TierAttribute)
	entry.tier = if type(tier) == "number" then tier else 0
	writeText(model, entry.tier)
	if entry.tier >= 1 then
		review()
	end
end

local function unwatch(inst: Instance)
	local entry = watched[inst :: Model]
	if entry == nil then
		return
	end
	watched[inst :: Model] = nil
	for _, connection in entry.connections do
		connection:Disconnect()
	end
	clear(entry)
end

local function watch(inst: Instance)
	if not inst:IsA("Model") or watched[inst] ~= nil then
		return
	end
	local entry: Watch = { connections = {}, copies = {}, follows = {}, following = nil, tier = 0, lit = false }
	watched[inst] = entry
	for _, name in { Coveted.CountAttribute, Coveted.TierAttribute } do
		table.insert(
			entry.connections,
			inst:GetAttributeChangedSignal(name):Connect(function()
				refresh(inst, entry)
			end)
		)
	end
	refresh(inst, entry)
end

function CovetedFxController.Start()
	for _, tag in TAGS do
		CollectionService:GetInstanceAddedSignal(tag):Connect(watch)
		CollectionService:GetInstanceRemovedSignal(tag):Connect(unwatch)
		for _, model in CollectionService:GetTagged(tag) do
			watch(model)
		end
	end
	while true do
		task.wait(DisplayHalo.EffectsInterval)
		review()
	end
end

return CovetedFxController

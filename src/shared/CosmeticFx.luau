--!strict
-- CosmeticFx (06/12, Cantin, audit L-566) : construction des effets d'aura et de trail sur un personnage, sortie telle
-- quelle de CosmeticService pour servir aux deux côtés :
--   - Features.ClientCosmetics / ClientCosmeticsDev coupé : CosmeticService (serveur) les construit, comme avant ;
--   - allumé : CosmeticFxController (client) les construit chez chaque joueur ; le serveur n'en construit plus aucun.
-- Le rendu est le même des deux côtés (mêmes objets, noms, attributs et tags) : voir l'en-tête de CosmeticService pour
-- le détail (aura V0 CosmeticAura, trail V0 CosmeticTrail, Attachments copiés des modèles FX_ de Clément avec CosmeticFx,
-- CosmeticId, tag CosmeticAura et FullRate, pièces WeldTo taggées CosmeticPiece et soudées par une Weld CosmeticWeld,
-- effets au sol gardés au-dessus des pieds). Objets natifs seulement, aucun script dans le personnage. Rien ici ne lit
-- ni n'écrit d'argent, de stats, de multiplicateur ou de remote : la décision (ce qui est équipé) vient de l'appelant.
--
-- API :
--   CosmeticFx.Enabled() -> boolean                 Features.ClientCosmetics, ou ClientCosmeticsDev dans le jeu DEV
--   CosmeticFx.SetLabel(label)                      préfixe des lignes de sortie (Studio) : « CosmeticService » par défaut
--   CosmeticFx.RootOf(character) -> BasePart?       HumanoidRootPart du personnage
--   CosmeticFx.IsAlive(character) -> boolean        pas de Humanoid, ou Health > 0
--   CosmeticFx.ApplyKind(character, root, kind, def?)
--       retire l'effet de `kind` ("Aura" ou "Trail") du personnage, puis pose celui de `def` (modèle FX_ de Clément s'il
--       est livré, sinon l'effet V0) ; def nil = retiré seulement.
--   CosmeticFx.Clear(character, kind?)              retire l'effet de `kind`, ou des deux sans `kind`
--   CosmeticFx.Collect(character, kind) -> { Instance }   ce que Clear(character, kind) retirerait (client : contrôle)

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Cosmetics = require(script.Parent.Config.Cosmetics)
local Find = require(script.Parent.Contract.Find)

type Cosmetic = Cosmetics.Cosmetic
type Kind = Cosmetics.CosmeticKind

local SWITCH = "ClientCosmetics" -- Config/Features (et ClientCosmeticsDev)

-- Effets dans le personnage. AURA_TAG et FULL_RATE_ATTRIBUTE : mêmes noms dans CosmeticController.
local AURA_PART = "CosmeticAura"
local AURA_TAG = "CosmeticAura" -- tag de code, pas un tag de la map
local FULL_RATE_ATTRIBUTE = "FullRate"
local TRAIL_NAME = "CosmeticTrail"
local TRAIL_TOP = "CosmeticTrailTop"
local TRAIL_BOTTOM = "CosmeticTrailBottom"
local COSMETIC_ID_ATTRIBUTE = "CosmeticId" -- Id de Config/Cosmetics, sur la pièce d'aura et le Trail
-- Sur chaque Attachment copié d'un modèle FX_ de Clément : "Aura" ou "Trail". Même nom dans CosmeticController.
local FX_ATTRIBUTE = "CosmeticFx"
local ROOT_PART = "HumanoidRootPart"
-- Vague 63 (a210, L-206) : pièces du modèle FX_ à cloner et souder (attribut de Clément), leur tag et leur Weld.
-- PIECE_TAG et PIECE_WELD : mêmes noms dans CosmeticController.
local WELD_TO_ATTRIBUTE = "WeldTo"
local PIECE_TAG = "CosmeticPiece" -- tag de code, pas un tag de la map
local PIECE_WELD = "CosmeticWeld"
-- Dossier des assets de Clément (9.2), où l'on cherche ses textures.
local ASSETS_FOLDER = "Assets"

-- V0 proposé, absent du doc : volume de l'aura autour d'un perso R15 d'environ 5 studs (10.1),
-- centré un peu sous le HumanoidRootPart (les pieds sont 3 studs plus bas, la tête 2 plus haut).
local AURA_SIZE = Vector3.new(3.5, 5.5, 3.5)
local AURA_OFFSET = CFrame.new(0, -0.5, 0)
-- V0 proposé, absent du doc : texture des particules tant que celle de Clément manque (fichier
-- livré avec Roblox, comme pour le halo de CarryService).
local V0_PARTICLE_TEXTURE = "rbxasset://textures/particles/sparkles_main.dds"

type AuraSpec = {
	Rate: number, -- particules par seconde (débit plein)
	Size: number, -- taille de départ d'une particule (studs)
	Rise: number, -- montée des particules (studs/s²)
	Light: number, -- Brightness de la lumière
	Range: number, -- portée de la lumière (studs)
	Sparks: number, -- étincelles par seconde ; 0 = aucune
}

-- V0 proposé, absent du doc : « plus spectaculaire à chaque palier » (5.10), par Order (1 à 6).
-- Un palier ajouté à Config prend le dernier réglage.
local AURA_SPECS: { AuraSpec } = {
	{ Rate = 8, Size = 0.35, Rise = 1.5, Light = 0.8, Range = 6, Sparks = 0 }, -- Spark
	{ Rate = 12, Size = 0.45, Rise = 2, Light = 1.2, Range = 8, Sparks = 0 }, -- Flame
	{ Rate = 16, Size = 0.5, Rise = 2.5, Light = 1.6, Range = 10, Sparks = 5 }, -- Lightning
	{ Rate = 20, Size = 0.55, Rise = 3, Light = 2, Range = 12, Sparks = 8 }, -- Plasma
	{ Rate = 26, Size = 0.6, Rise = 3.5, Light = 2.5, Range = 14, Sparks = 12 }, -- Galaxy
	{ Rate = 32, Size = 0.7, Rise = 4, Light = 3, Range = 16, Sparks = 18 }, -- Royal
}

type TrailSpec = {
	Height: number, -- écart entre les deux Attachments (studs)
	Lifetime: number, -- durée de vie du ruban (s)
	Glow: number, -- LightEmission
}

-- V0 proposé, absent du doc : ruban plus haut, plus long et plus lumineux à chaque palier, par
-- Order (1 à 5). Un palier ajouté à Config prend le dernier réglage.
local TRAIL_SPECS: { TrailSpec } = {
	{ Height = 1.6, Lifetime = 0.3, Glow = 0.2 }, -- Dust
	{ Height = 1.9, Lifetime = 0.4, Glow = 0.4 }, -- Wind
	{ Height = 2.2, Lifetime = 0.5, Glow = 0.6 }, -- Turbo
	{ Height = 2.5, Lifetime = 0.6, Glow = 0.8 }, -- Comet
	{ Height = 2.8, Lifetime = 0.75, Glow = 1 }, -- Hyperspace
}
-- V0 : milieu du ruban, dans le repère du HumanoidRootPart (le perso regarde −Z, son dos est en +Z).
local TRAIL_CENTER = Vector3.new(0, -0.2, 0.6)

local IS_STUDIO = RunService:IsStudio()

local CosmeticFx = {}

local label = "CosmeticService"
local reported: { [string]: boolean } = {}

-- Une ligne de sortie par sujet, en Studio seulement.
local function reportOnce(key: string, message: string)
	if IS_STUDIO and not reported[key] then
		reported[key] = true
		print(`[{label}] {message}`)
	end
end

function CosmeticFx.SetLabel(name: string)
	label = name
end

function CosmeticFx.Enabled(): boolean
	-- Shared/LiveFeatures chargé ici seulement (un banc sans lui : coupé, comme avant).
	local ok, on = pcall(function(): any
		local live = require(script.Parent.LiveFeatures) :: any
		return live.On(SWITCH)
	end)
	return ok and on == true
end

-- Texture du premier Decal de Clément nommé `name` (ReplicatedStorage/Assets, sous-dossiers
-- compris), ou nil s'il n'est pas livré. On cherche un Decal, pas le premier objet de ce nom : les
-- modèles d'effet de Clément portent les mêmes noms (Assets/FX/Auras, Assets/FX/Trails, L-042).
local function clementTexture(name: string): string?
	local assets = ReplicatedStorage:FindFirstChild(ASSETS_FOLDER)
	for _, found in if assets then Find.all(assets, name) else {} do
		if found:IsA("Decal") and (found :: Decal).Texture ~= "" then
			return (found :: Decal).Texture
		end
	end
	reportOnce(name, `texture {name} pas encore livrée dans ReplicatedStorage/Assets (MOD-045) : effet V0`)
	-- F-048 (Features.FallbackSignal) : une ligne par texture absente, en DEV ; module absent (bancs) : rien.
	local signal = script.Parent:FindFirstChild("FallbackSignal")
	if signal then
		pcall(function()
			(require(signal :: any) :: any).Report(`CosmeticTexture:{name}`, "texture absente (Decal) : effet V0 du code", `ReplicatedStorage.{ASSETS_FOLDER}.{name}`)
		end)
	end
	return nil
end

local function rootOf(character: Model): BasePart?
	local root = character:FindFirstChild(ROOT_PART)
	return if root and root:IsA("BasePart") then root else nil
end
CosmeticFx.RootOf = rootOf

function CosmeticFx.IsAlive(character: Model): boolean
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	return humanoid == nil or humanoid.Health > 0
end

-- Ce que clearFx retire : copies des modèles FX_ de Clément de ce type, sur toutes les pièces du personnage.
local function fxOf(character: Model, kind: Kind, out: { Instance })
	-- Pièces soudées (vague 63) : clones posés à la racine du personnage, leurs Attachments partent avec eux.
	for _, inst in character:GetChildren() do
		if (inst:IsA("BasePart") or inst:IsA("Model")) and inst:GetAttribute(FX_ATTRIBUTE) == kind then
			table.insert(out, inst)
		end
	end
	for _, inst in character:GetDescendants() do
		if inst:IsA("Attachment") and inst:GetAttribute(FX_ATTRIBUTE) == kind then
			table.insert(out, inst)
		end
	end
end

-- Copies des modèles FX_ de Clément de ce type, sur toutes les pièces du personnage.
local function clearFx(character: Model, kind: Kind)
	-- Pièces soudées (vague 63) : clones posés à la racine du personnage, leurs Attachments partent avec eux.
	for _, inst in character:GetChildren() do
		if (inst:IsA("BasePart") or inst:IsA("Model")) and inst:GetAttribute(FX_ATTRIBUTE) == kind then
			inst:Destroy()
		end
	end
	for _, inst in character:GetDescendants() do
		if inst:IsA("Attachment") and inst:GetAttribute(FX_ATTRIBUTE) == kind then
			inst:Destroy()
		end
	end
end

local function clearAura(character: Model)
	for _, child in character:GetChildren() do
		if child.Name == AURA_PART and child:IsA("BasePart") then
			child:Destroy()
		end
	end
	clearFx(character, "Aura")
end

local function clearTrail(character: Model)
	local root = rootOf(character)
	if root then
		for _, child in root:GetChildren() do
			local name = child.Name
			if name == TRAIL_NAME or name == TRAIL_TOP or name == TRAIL_BOTTOM then
				child:Destroy()
			end
		end
	end
	clearFx(character, "Trail")
end

function CosmeticFx.Clear(character: Model, kind: Kind?)
	if kind ~= "Trail" then
		clearAura(character)
	end
	if kind ~= "Aura" then
		clearTrail(character)
	end
end

function CosmeticFx.Collect(character: Model, kind: Kind): { Instance }
	local out: { Instance } = {}
	if kind == "Aura" then
		for _, child in character:GetChildren() do
			if child.Name == AURA_PART and child:IsA("BasePart") then
				table.insert(out, child)
			end
		end
	else
		local root = rootOf(character)
		if root then
			for _, child in root:GetChildren() do
				local name = child.Name
				if name == TRAIL_NAME or name == TRAIL_TOP or name == TRAIL_BOTTOM then
					table.insert(out, child)
				end
			end
		end
	end
	fxOf(character, kind, out)
	return out
end

-- Modèle d'effet complet de Clément (FX_Aura_<Nom> / FX_Trail_<Nom>, même nom que le champ
-- Texture), ou nil s'il n'est pas livré. Le Decal homonyme est ignoré.
local fxModels: { [string]: Model } = {} -- modèles déjà trouvés (Assets est grand : une recherche par nom)
local function clementFxModel(name: string): Model?
	local cached = fxModels[name]
	if cached and cached.Parent ~= nil then
		return cached
	end
	local assets = ReplicatedStorage:FindFirstChild(ASSETS_FOLDER)
	local candidates: { Instance } = if assets then Find.all(assets, name) else {}
	for _, found in candidates do
		if found:IsA("Model") then
			fxModels[name] = found :: Model
			return found :: Model
		end
	end
	reportOnce(`model:{name}`, `modèle {name} pas livré dans ReplicatedStorage/Assets (L-097) : effet par texture`)
	return nil
end

type Placed = { copy: Attachment, target: BasePart }

-- Effets au sol (Aura_Sol…) : Clément les place sur le mannequin R15 standard (bassin à 3 studs du sol) ;
-- un avatar plus petit les enterrait (retour de Cantin du 2026-11-11 : le sceau de l'aura Royal sous le
-- sol). Un Attachment du HumanoidRootPart à moins de GROUND_HEIGHT studs du sol du modèle garde sa
-- hauteur au-dessus des pieds du personnage (sol R15 : HipHeight + moitié du HumanoidRootPart).
local GROUND_HEIGHT = 0.5 -- V0 proposé, absent du doc
local R15_HIP_HEIGHT = 2 -- HipHeight du mannequin R15 standard, pour un modèle sans pieds

-- Distance du centre du HumanoidRootPart `source` du modèle à son sol (bas des pieds, sinon R15 standard).
local function rootToFloor(model: Model, source: BasePart): number
	local floor: number? = nil
	for _, name in { "LeftFoot", "RightFoot" } do
		local foot = model:FindFirstChild(name)
		if foot and foot:IsA("BasePart") then
			local bottom = foot.Position.Y - foot.Size.Y / 2
			floor = if floor then math.min(floor, bottom) else bottom
		end
	end
	return if floor then source.Position.Y - floor else source.Size.Y / 2 + R15_HIP_HEIGHT
end

-- Vague 63 (a210, L-206) : valeur de l'attribut WeldTo de Clément (nom d'une pièce R15), ou nil.
local function weldToOf(inst: Instance): string?
	local value = inst:GetAttribute(WELD_TO_ATTRIBUTE)
	return if type(value) == "string" and value ~= "" then value else nil
end

-- Pièces et Models du modèle qui portent WeldTo, les plus hauts seulement (ce qu'ils contiennent vient avec eux).
local function weldedSources(model: Model): { Instance }
	local out: { Instance } = {}
	for _, inst in model:GetDescendants() do
		if (inst:IsA("BasePart") or inst:IsA("Model")) and weldToOf(inst) ~= nil then
			local inner = false
			local parent = inst.Parent
			while parent ~= nil and parent ~= model do
				if weldToOf(parent) ~= nil then
					inner = true
					break
				end
				parent = parent.Parent
			end
			if not inner then
				table.insert(out, inst)
			end
		end
	end
	return out
end

-- Pièce par laquelle un clone est soudé : la pièce elle-même, sinon le PrimaryPart du Model, sinon sa première pièce.
local function primaryOf(piece: Instance): BasePart?
	if piece:IsA("BasePart") then
		return piece :: BasePart
	end
	local primary = (piece :: Model).PrimaryPart
	if primary ~= nil then
		return primary
	end
	local first = piece:FindFirstChildWhichIsA("BasePart", true)
	return if first ~= nil then first :: BasePart else nil
end

-- Bas d'une pièce ou d'un Model, en y monde (orientation de la pièce ignorée : flaque et cercles sont à plat).
local function bottomOf(piece: Instance): number
	if piece:IsA("BasePart") then
		local part = piece :: BasePart
		return part.Position.Y - part.Size.Y / 2
	end
	local box: CFrame, size: Vector3 = (piece :: Model):GetBoundingBox()
	return box.Position.Y - size.Y / 2
end

-- Beams et Trails sous `root` reliés aux copies (un lien interne à une copie l'est déjà par Clone). Un lien vers un
-- Attachment qui n'est ni copié ni une copie (pièce absente du personnage) : effet retiré.
local function relinkEffects(root: Instance, copies: { [Instance]: Attachment }, isCopy: { [Instance]: boolean })
	local function relink(attachment: Attachment?): (Attachment?, boolean)
		if attachment == nil then
			return nil, true
		end
		local copy = copies[attachment]
		if copy then
			return copy, true
		end
		return attachment, isCopy[attachment] == true
	end
	for _, inst in root:GetDescendants() do
		if inst:IsA("Beam") or inst:IsA("Trail") then
			local effect = inst :: any
			local a0, ok0 = relink(effect.Attachment0)
			local a1, ok1 = relink(effect.Attachment1)
			if ok0 and ok1 then
				effect.Attachment0 = a0
				effect.Attachment1 = a1
			else
				inst:Destroy()
			end
		end
	end
end

-- Copie sur `character` les Attachments de chaque pièce du modèle `model` (pièce de même nom), puis clone et soude
-- ses pièces WeldTo (vague 63). false si rien n'est posé (aucune pièce commune avec le personnage).
local function attachFx(def: Cosmetic, character: Model, model: Model): boolean
	local copies: { [Instance]: Attachment } = {} -- [Attachment du modèle] = copie
	local isCopy: { [Instance]: boolean } = {}
	local placed: { Placed } = {}
	-- Sol du modèle et sol du personnage, vus du HumanoidRootPart (effets au sol, plus bas).
	local modelDrop: number? = nil
	local characterDrop: number? = nil
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local hip: any = if humanoid then humanoid.HipHeight else nil
	local modelRoot = model:FindFirstChild(ROOT_PART)
	local characterRoot = rootOf(character)
	if type(hip) == "number" and modelRoot ~= nil and modelRoot:IsA("BasePart") and characterRoot ~= nil then
		modelDrop = rootToFloor(model, modelRoot :: BasePart)
		characterDrop = hip + characterRoot.Size.Y / 2
	end
	for _, source in model:GetChildren() do
		if not source:IsA("BasePart") or weldToOf(source) ~= nil then
			continue
		end
		local target = character:FindFirstChild(source.Name)
		if target == nil or not target:IsA("BasePart") then
			reportOnce(`part:{model.Name}:{source.Name}`, `{model.Name} : pas de pièce {source.Name} dans le personnage, ses effets sont ignorés`)
			continue
		end
		local onRoot = source.Name == ROOT_PART
		for _, child in source:GetChildren() do
			if child:IsA("Attachment") then
				local copy = child:Clone() :: Attachment
				if onRoot and modelDrop and characterDrop then
					local height = child.Position.Y + modelDrop
					if height <= GROUND_HEIGHT then
						copy.Position = Vector3.new(child.Position.X, height - characterDrop, child.Position.Z)
					end
				end
				copy:SetAttribute(FX_ATTRIBUTE, def.Kind)
				copy:SetAttribute(COSMETIC_ID_ATTRIBUTE, def.Id)
				copies[child] = copy
				isCopy[copy] = true
				table.insert(placed, { copy = copy, target = target :: BasePart })
			end
		end
	end

	-- Pièces soudées (vague 63, L-206) : clonées, décrochées, soudées à la pièce WeldTo du personnage.
	local pieces: { Instance } = {}
	for _, source in weldedSources(model) do
		local anchorName = weldToOf(source) :: string
		local modelAnchor = model:FindFirstChild(anchorName)
		local target = character:FindFirstChild(anchorName)
		local sourcePrimary = primaryOf(source)
		if modelAnchor == nil or not modelAnchor:IsA("BasePart") or target == nil or not target:IsA("BasePart") or sourcePrimary == nil then
			reportOnce(`weld:{model.Name}:{source.Name}`, `{model.Name} : {source.Name} (WeldTo {anchorName}) sans pièce {anchorName} dans le modèle ou le personnage, ou sans pièce : ignoré`)
			continue
		end
		local anchorCFrame = (modelAnchor :: BasePart).CFrame
		local targetPart = target :: BasePart
		-- Pièce au sol soudée au HumanoidRootPart : même hauteur au-dessus des pieds que sur le mannequin.
		local lift = CFrame.identity
		if anchorName == ROOT_PART and modelDrop and characterDrop then
			local floor = anchorCFrame.Position.Y - modelDrop
			if bottomOf(source) - floor <= GROUND_HEIGHT then
				lift = CFrame.new(0, modelDrop - characterDrop, 0)
			end
		end
		local clone = source:Clone()
		local primary = primaryOf(clone) :: BasePart
		-- Attachments de la pièce du modèle → leurs copies (même ordre d'arbre), pour relier les Beams plus bas.
		local sourceList = source:GetDescendants()
		local cloneList = clone:GetDescendants()
		for index, inst in sourceList do
			local copy: Instance? = cloneList[index]
			if inst:IsA("Attachment") and copy and copy:IsA("Attachment") and copy.Name == inst.Name then
				copies[inst] = copy :: Attachment
			end
		end
		-- Place d'arrivée (la Weld la tient ensuite) : pas d'image à l'endroit du modèle de Clément.
		local function placeOf(where: CFrame): CFrame
			return targetPart.CFrame * lift * anchorCFrame:ToObjectSpace(where)
		end
		if clone:IsA("Model") then
			(clone :: Model):PivotTo(placeOf((source :: Model):GetPivot()))
		else
			primary.CFrame = placeOf(sourcePrimary.CFrame)
		end
		table.insert(cloneList, clone)
		for _, inst in cloneList do
			if inst:IsA("BasePart") then
				local part = inst :: BasePart
				part.Anchored = false
				part.CanCollide = false
				part.CanQuery = false
				part.CanTouch = false -- ne déclenche aucun contact (tapis de caisse…)
				part.Massless = true
				part:SetAttribute(FX_ATTRIBUTE, def.Kind)
				if part ~= primary then
					local glue = Instance.new("WeldConstraint")
					glue.Part0 = primary
					glue.Part1 = part
					glue.Parent = part
				end
				if def.Kind == "Aura" then
					CollectionService:AddTag(part, AURA_TAG)
				end
			elseif inst:IsA("Attachment") then
				inst:SetAttribute(FX_ATTRIBUTE, def.Kind)
				isCopy[inst] = true
				if def.Kind == "Aura" then
					CollectionService:AddTag(inst, AURA_TAG)
				end
			elseif inst:IsA("ParticleEmitter") and def.Kind == "Aura" then
				inst:SetAttribute(FULL_RATE_ATTRIBUTE, (inst :: ParticleEmitter).Rate)
			end
		end
		local weld = Instance.new("Weld")
		weld.Name = PIECE_WELD
		weld.Part0 = targetPart
		weld.Part1 = primary
		weld.C0 = lift * anchorCFrame:ToObjectSpace(sourcePrimary.CFrame)
		weld.Parent = primary
		clone:SetAttribute(FX_ATTRIBUTE, def.Kind)
		clone:SetAttribute(COSMETIC_ID_ATTRIBUTE, def.Id)
		CollectionService:AddTag(clone, PIECE_TAG)
		table.insert(pieces, clone)
	end
	if #placed == 0 and #pieces == 0 then
		return false
	end

	for _, entry in placed do
		relinkEffects(entry.copy, copies, isCopy)
		if def.Kind == "Aura" then
			for _, inst in entry.copy:GetDescendants() do
				if inst:IsA("ParticleEmitter") then
					inst:SetAttribute(FULL_RATE_ATTRIBUTE, (inst :: ParticleEmitter).Rate)
				end
			end
			CollectionService:AddTag(entry.copy, AURA_TAG)
		end
	end
	for _, piece in pieces do
		relinkEffects(piece, copies, isCopy)
	end
	for _, entry in placed do
		entry.copy.Parent = entry.target
	end
	for _, piece in pieces do
		piece.Parent = character
	end
	return true
end

-- Pose l'effet complet de Clément si son modèle est livré ; false sinon (l'appelant pose l'effet V0).
local function tryClementFx(def: Cosmetic, character: Model): boolean
	local model = clementFxModel(def.Texture)
	return model ~= nil and attachFx(def, character, model)
end

local function newEmitter(name: string, texture: string, rate: number): ParticleEmitter
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = name
	emitter.Texture = texture
	emitter.Rate = rate
	emitter.LightEmission = 1
	emitter.LightInfluence = 0
	emitter.Shape = Enum.ParticleEmitterShape.Box
	emitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
	emitter.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
	emitter.Rotation = NumberRange.new(0, 360)
	emitter.RotSpeed = NumberRange.new(-60, 60)
	emitter:SetAttribute(FULL_RATE_ATTRIBUTE, rate)
	return emitter
end

-- Pièce d'aura de `def`, soudée à `root`, pas encore parentée.
local function buildAura(def: Cosmetic, root: BasePart): BasePart
	local spec = AURA_SPECS[math.clamp(def.Order, 1, #AURA_SPECS)]
	local texture = clementTexture(def.Texture) or V0_PARTICLE_TEXTURE

	local part = Instance.new("Part")
	part.Name = AURA_PART
	part.Size = AURA_SIZE
	part.CFrame = root.CFrame * AURA_OFFSET
	part.Transparency = 1
	part.Anchored = false
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false -- ne déclenche aucun contact (tapis de caisse…)
	part.CastShadow = false
	part.Massless = true
	part:SetAttribute(COSMETIC_ID_ATTRIBUTE, def.Id)

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = root
	weld.Part1 = part
	weld.Parent = part

	local light = Instance.new("PointLight")
	light.Name = "AuraLight"
	light.Color = def.Color
	light.Brightness = spec.Light
	light.Range = spec.Range
	light.Shadows = false
	light.Parent = part

	local particles = newEmitter("AuraParticles", texture, spec.Rate)
	particles.Color = ColorSequence.new(def.Color)
	particles.Lifetime = NumberRange.new(0.8, 1.4)
	particles.Speed = NumberRange.new(0.2, 0.6)
	particles.Acceleration = Vector3.new(0, spec.Rise, 0)
	particles.Size = NumberSequence.new(spec.Size, 0)
	particles.Transparency = NumberSequence.new(0.15, 1)
	particles.LockedToPart = true -- l'aura suit le perso au lieu de traîner derrière lui
	particles.Parent = part

	if spec.Sparks > 0 then
		local sparks = newEmitter("AuraSparks", texture, spec.Sparks)
		sparks.Color = ColorSequence.new(Color3.new(1, 1, 1), def.Color)
		sparks.Lifetime = NumberRange.new(0.3, 0.6)
		sparks.Speed = NumberRange.new(2, 4)
		sparks.Size = NumberSequence.new(spec.Size * 0.6, 0)
		sparks.Transparency = NumberSequence.new(0, 1)
		sparks.Parent = part
	end

	CollectionService:AddTag(part, AURA_TAG)
	return part
end

-- Trail de `def` entre deux Attachments de `root`.
local function buildTrail(def: Cosmetic, root: BasePart)
	local spec = TRAIL_SPECS[math.clamp(def.Order, 1, #TRAIL_SPECS)]
	local texture = clementTexture(def.Texture)
	local half = Vector3.new(0, spec.Height / 2, 0)

	local top = Instance.new("Attachment")
	top.Name = TRAIL_TOP
	top.Position = TRAIL_CENTER + half
	local bottom = Instance.new("Attachment")
	bottom.Name = TRAIL_BOTTOM
	bottom.Position = TRAIL_CENTER - half

	local trail = Instance.new("Trail")
	trail.Name = TRAIL_NAME
	trail.Attachment0 = top
	trail.Attachment1 = bottom
	trail.Color = ColorSequence.new(def.Color)
	trail.Transparency = NumberSequence.new(0.2, 1)
	trail.WidthScale = NumberSequence.new(1, 0.3)
	trail.Lifetime = spec.Lifetime
	trail.LightEmission = spec.Glow
	trail.LightInfluence = 0
	trail.FaceCamera = false
	if texture then
		trail.Texture = texture
	end
	trail:SetAttribute(COSMETIC_ID_ATTRIBUTE, def.Id)

	top.Parent = root
	bottom.Parent = root
	trail.Parent = root
end

-- (Re)crée sur le personnage l'effet de `kind` : celui d'avant retiré, puis celui de `def` posé (rien sans `def`).
function CosmeticFx.ApplyKind(character: Model, root: BasePart, kind: Kind, def: Cosmetic?)
	if kind == "Aura" then
		clearAura(character)
		if def and not tryClementFx(def, character) then
			buildAura(def, root).Parent = character
		end
	else
		clearTrail(character)
		if def and not tryClementFx(def, character) then
			buildTrail(def, root)
		end
	end
end

return CosmeticFx

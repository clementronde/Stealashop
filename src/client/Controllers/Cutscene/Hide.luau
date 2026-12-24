--!strict
-- Cutscene/Hide (client ; L-982) : cache, chez ce joueur seulement, ce qui n'est pas dans la scène : les vrais personnages, les
-- vigiles, les passants, le camion, la porte que la caméra traverse. Rien n'est envoyé au serveur, rien n'est déplacé. Mêmes règles
-- que HideOthersController : une propriété par classe, sa valeur d'avant notée ; si un autre code la change pendant la scène, elle
-- est recachée et c'est sa valeur à lui qui sera remise. Les pièces passent par UI/LocalHide, l'arbitre commun. Ce qui arrive dans un
-- dossier suivi pendant la scène (nouveau vigile, objet pris en main) est caché aussi.
--
-- API :
--   Hide.new() -> Cover
--   Cover.Add(root, only?)     `root` et tout ce qu'il contient ; only(instance) = false : pas celui-là
--   Cover.Show(root)           rend ce qui a été caché par Add(root)
--   Cover.Restore()            rend tout

local LocalHide = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("LocalHide"))

type Saved = { Instance: Instance, Property: string, Before: any, Hidden: any, Watch: RBXScriptConnection? }
type Root = { Parts: { BasePart }, Saved: { Saved }, Links: { RBXScriptConnection } }
export type Cover = {
	Add: (root: Instance, only: ((Instance) -> boolean)?) -> (),
	Show: (root: Instance) -> (),
	Restore: () -> (),
}

local KEY = "Cutscene"
local ENABLED = { "Fire", "Smoke", "Sparkles", "Highlight", "BillboardGui", "SurfaceGui" }
local SEQUENCE = { "ParticleEmitter", "Beam", "Trail" }
local CLEAR = NumberSequence.new(1)

local Hide = {}

local function ruleOf(instance: Instance): (string?, any)
	if instance:IsA("Decal") then -- Texture compris
		return "Transparency", 1
	elseif instance:IsA("Humanoid") then
		return "DisplayDistanceType", Enum.HumanoidDisplayDistanceType.None
	elseif instance:IsA("Light") then
		return "Brightness", 0
	end
	for _, class in SEQUENCE do
		if instance:IsA(class) then
			return "Transparency", CLEAR
		end
	end
	for _, class in ENABLED do
		if instance:IsA(class) then
			return "Enabled", false
		end
	end
	return nil, nil
end

-- La valeur cachée, telle quelle (une NumberSequence se compare par ses points).
local function isHidden(value: any, hidden: any): boolean
	if typeof(value) == "NumberSequence" then
		for _, point in value.Keypoints do
			if point.Value ~= 1 then
				return false
			end
		end
		return true
	end
	return value == hidden
end

function Hide.new(): Cover
	local roots: { [Instance]: Root } = {}
	local writing = false

	local function write(instance: Instance, property: string, value: any)
		writing = true
		pcall(function()
			(instance :: any)[property] = value
		end)
		writing = false
	end

	local function cover(root: Root, instance: Instance)
		if instance:IsA("BasePart") then
			table.insert(root.Parts, instance)
			LocalHide.Hide(KEY, instance)
			return
		end
		local property, hidden = ruleOf(instance)
		if property == nil then
			return
		end
		local saved: Saved = { Instance = instance, Property = property, Before = (instance :: any)[property], Hidden = hidden, Watch = nil }
		table.insert(root.Saved, saved)
		write(instance, property, hidden)
		saved.Watch = instance:GetPropertyChangedSignal(property):Connect(function()
			local value = (instance :: any)[property]
			if not writing and not isHidden(value, hidden) then
				saved.Before = value
				write(instance, property, hidden)
			end
		end)
	end

	local Cover = {}

	function Cover.Add(from: Instance, only: ((Instance) -> boolean)?)
		if roots[from] ~= nil then
			return
		end
		local root: Root = { Parts = {}, Saved = {}, Links = {} }
		roots[from] = root
		local function add(instance: Instance)
			if only == nil or only(instance) then
				cover(root, instance)
			end
		end
		add(from)
		for _, instance in from:GetDescendants() do
			add(instance)
		end
		table.insert(root.Links, from.DescendantAdded:Connect(add))
	end

	function Cover.Show(from: Instance)
		local root = roots[from]
		if root == nil then
			return
		end
		roots[from] = nil
		for _, link in root.Links do
			link:Disconnect()
		end
		for _, part in root.Parts do
			LocalHide.Show(KEY, part)
		end
		for _, saved in root.Saved do
			if saved.Watch then
				saved.Watch:Disconnect()
			end
			write(saved.Instance, saved.Property, saved.Before)
		end
	end

	function Cover.Restore()
		for from in table.clone(roots) do
			Cover.Show(from)
		end
	end

	return Cover
end

return Hide

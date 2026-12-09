--!nocheck
-- Banc rideau (Cantin, 09/12) : StoreLockController et le rideau transparent (zones 2 et 3 : Part Transparency = 1).
-- Rideau sans pièce visible : la copie locale reçoit un habillage de rideau métallique (corps, lattes, barre basse,
-- 40 pièces au plus) ; rideau visible : copie inchangée ; modèle d'origine jamais modifié ; interrupteur coupé : comme avant.
-- Features est figé : on lit à travers un relais dont FEATURE_OVERRIDE (global du banc) prime.
FEATURE_OVERRIDE = {}
SOURCES["shared/Config/Features.luau"] = string.gsub(SOURCES["shared/Config/Features.luau"], "return frozen%s*$", "return setmetatable({}, { __index = function(_, k) local o = FEATURE_OVERRIDE[k] if o ~= nil then return o end return frozen[k] end })")
local Features = FEATURE_OVERRIDE

local function newStore(id, transparency, size)
	local store = model({ Name = "Store_" .. id }, map())
	store:SetAttribute("StoreId", id)
	store:SetAttribute("Zone", 2)
	store:SetAttribute("ShutterClosedPivot", CFrame.new(0, 2, 0))
	local shutter = part({ Name = "Shutter", Position = Vector3.new(0, 20, 0), Size = size, Transparency = transparency }, store)
	store:AddTag("NPCStore")
	snapshot(store)
	return store, shutter
end

local function closeStore(id)
	LocalPlayer:SetAttribute("ClosedStores", id)
	advance(2)
	local folder = Workspace:FindFirstChild("LocalShutters")
	return if folder then folder:FindFirstChild(id .. "_LocalShutter") else nil
end

local function release()
	LocalPlayer:SetAttribute("ClosedStores", "")
	advance(2)
end

local function visibleParts(object)
	local n, total = 0, 0
	for _, d in { object, table.unpack(object:GetDescendants()) } do
		if d:IsA("BasePart") then
			total += 1
			if d.Transparency < 0.5 then
				n += 1
			end
		end
	end
	return n, total
end

scenario("storelockshutter")
startClientPhase()
startController("StoreLockController")
local SIZE = Vector3.new(77, 22.85, 0.5)

-- 1. interrupteur allumé, rideau transparent
Features.ShutterFallbackLook = true
Features.ShutterFallbackLookDev = true
local store, shutter = newStore("Z2_A", 1, SIZE)
local clone = closeStore("Z2_A")
check(clone ~= nil, "rideau transparent : copie locale posée")
if clone then
	local visible, total = visibleParts(clone)
	check(visible == total and total > 1, `rideau transparent : copie entièrement visible avec habillage ({visible}/{total} pièces)`)
	check(total <= 40, `habillage : {total} pièces, 40 au plus`)
	local body = if clone:IsA("Model") then clone.PrimaryPart else nil
	check(body ~= nil and body.Size == SIZE, "habillage : le corps garde la taille de la Part Shutter")
	check(body ~= nil and body.Material == Enum.Material.DiamondPlate and body.Transparency == 0, "habillage : plaque d acier, Transparency 0")
	local solid = true
	for _, d in clone:GetDescendants() do
		if d:IsA("BasePart") and not d.CanCollide then
			solid = false
		end
	end
	check(solid, "copie baissée : solide, comme avant")
	check(math.abs(clone:GetPivot().Position.Y - 2) < 0.01, "copie baissée : au pivot ShutterClosedPivot")
end
check(shutter.Transparency == 1 and shutter.Size == SIZE and #store:GetChildren() == 1, "modèle d'origine : Transparency, taille et enfants inchangés")
release()
local folder = Workspace:FindFirstChild("LocalShutters")
check(folder ~= nil and #folder:GetChildren() == 0, "rouvert : copie retirée")
check(shutter.Transparency == 1 and #store:GetChildren() == 1, "après remontée : modèle d'origine toujours inchangé")

-- 2. rideau visible (comme zone 1) : copie inchangée
local store1, shutter1 = newStore("Z1_A", 0, Vector3.new(10, 8, 0.5))
local clone1 = closeStore("Z1_A")
check(clone1 ~= nil and clone1:IsA("BasePart") and #clone1:GetChildren() == 0, "rideau visible : copie inchangée (une Part, aucun habillage)")
check(clone1 ~= nil and clone1.Size == Vector3.new(10, 8, 0.5) and clone1.Transparency == 0, "rideau visible : taille et Transparency d'origine")
release()

-- 3. interrupteur coupé : comme avant (copie transparente)
Features.ShutterFallbackLook = false
Features.ShutterFallbackLookDev = false
local store3 = newStore("Z3_A", 1, SIZE)
local clone3 = closeStore("Z3_A")
check(clone3 ~= nil and clone3:IsA("BasePart") and clone3.Transparency == 1 and #clone3:GetChildren() == 0, "interrupteur coupé : copie telle quelle, transparente")
release()
noErrors("storelockshutter")
summary("storelockshutter")

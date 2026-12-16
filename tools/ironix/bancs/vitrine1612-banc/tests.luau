--!nocheck
-- Banc vitrine1612 (Cantin 16/12, lot K) : NpcGlassController, vitrine refaite d'un magasin PNJ, invisible et traversable
-- pour le joueur resté dedans, sur son seul client. MODE = "allume" ou "coupe" (posé par run.sh avant le faux Roblox).

local ON = MODE == "allume"
Methods.GetServerTimeNow = function()
	return 1000
end
Methods.GetBoundingBox = function(self)
	local lo, hi
	for _, d in Methods.GetDescendants(self) do
		if isA(d, "BasePart") then
			local p, s = d.CFrame.Position, d.Size / 2
			local a, b = p - s, p + s
			lo = if lo then Vector3.new(math.min(lo.X, a.X), math.min(lo.Y, a.Y), math.min(lo.Z, a.Z)) else a
			hi = if hi then Vector3.new(math.max(hi.X, b.X), math.max(hi.Y, b.Y), math.max(hi.Z, b.Z)) else b
		end
	end
	return CFrame.new((lo + hi) / 2), hi - lo
end
local HEARTBEAT = newSignal()
games.client:GetService("RunService").Heartbeat = HEARTBEAT
SOURCES["stub/ProductIdsDev"] = "return { IsDev = true }"

local shared = make("Folder", { Name = "Shared" }, ReplicatedStorage)
local config = make("Folder", { Name = "Config" }, shared)
for _, n in { "Features", "DeepFreeze", "Balance", "Shatter" } do
	moduleScript(config, n, "shared/Config/" .. n .. ".luau")
end
moduleScript(config, "ProductIds", "stub/ProductIdsDev")
moduleScript(shared, "ShopGlassExit", "shared/ShopGlassExit.luau")
moduleScript(shared, "NpcWindowRegen", "shared/NpcWindowRegen.luau")
local contract = make("Folder", { Name = "Contract" }, shared)
moduleScript(contract, "Find", "shared/Contract/Find.luau")
moduleScript(contract, "UI", "shared/Contract/UI.luau")

local function section(t) print("-- " .. t) end
local bob = make("Player", { Name = "Bob", UserId = 2 }, Players)
local alice = make("Player", { Name = "Alice", UserId = 1 }, Players)
Players.LocalPlayer = bob
local function body(player, x, y, z)
	local ch = make("Model", { Name = player.Name }, Workspace)
	player.Character = ch
	return make("Part", { Name = "HumanoidRootPart", Size = Vector3.new(2, 2, 1), CFrame = CFrame.new(x, y, z), CanCollide = false }, ch)
end
local root = body(bob, 0, 3, -60)
local aliceRoot = body(alice, 0, 3, -30)

-- Magasin PNJ : Bounds au centre, vitrine en z = -40 (epaisseur sur Z), rue vers -Z.
local store = make("Model", { Name = "STORE_Z1" }, Workspace)
make("Part", { Name = "Bounds", CFrame = CFrame.new(0, 18, 0), Size = Vector3.new(64, 36, 80), CanCollide = false }, store)
local window = make("Model", { Name = "Window" }, store)
local glassA = make("Part", { Name = "GlassA", CFrame = CFrame.new(-3, 5, -40), Size = Vector3.new(6, 10, 0.4), CanCollide = true, Transparency = 0.3 }, window)
local glassB = make("Part", { Name = "GlassB", CFrame = CFrame.new(3, 5, -40), Size = Vector3.new(6, 10, 0.4), CanCollide = true, Transparency = 0.3 }, window)
local crack = make("Decal", { Name = "Crack", Transparency = 0.5 }, glassA)
window:SetAttribute("Broken", false)
CollectionService:AddTag(store, "NPCStore")

local ctrlModule = moduleScript(make("Folder", { Name = "Controllers" }, StarterPlayer), "NpcGlassController", "client/Controllers/NpcGlassController.luau")
local Controller = requireModule(ctrlModule, "client")
Controller.Start()

local function at(x, y, z)
	root.CFrame = CFrame.new(x, y, z)
	HEARTBEAT:Fire(0.2)
end
local function normal()
	return glassA.Transparency == 0.3 and glassB.Transparency == 0.3 and crack.Transparency == 0.5
end
local function hidden()
	return glassA.Transparency == 1 and glassB.Transparency == 1 and crack.Transparency == 1
end
local function solid()
	return glassA.CanCollide and glassB.CanCollide
end
local function open()
	return not glassA.CanCollide and not glassB.CanCollide
end

section("1. dehors : visible et solide")
at(0, 3, -60)
check(normal() and solid(), "dehors loin : vitrine visible et solide")
at(0, 3, -40.7)
check(normal() and solid(), "dehors contre la vitre : visible et solide (on n'entre pas)")

section("2. dedans : traversable, invisible seulement interrupteur allume")
at(0, 3, -30)
check(open(), "dedans : traversable (comme avant)")
check(hidden() == ON and (ON or normal()), ON and "dedans, allume : vitrine invisible (parts et decal)" or "dedans, coupe : vitrine visible comme avant")
at(0, 3, -39.5)
check(open() and hidden() == ON, "en train de passer : meme etat")
at(0, 3, -41.5)
check(open() and hidden() == ON, "1,5 stud dehors (sortie en cours) : meme etat")

section("3. sorti : redevient normale")
at(0, 3, -43.5)
check(normal() and solid(), "3,5 studs dehors : visible et solide, transparence d'origine rendue")
at(0, 3, -41.5)
check(normal() and solid(), "revenu contre la vitre : visible et solide")

section("4. vitrine cassee puis refaite avec moi dedans (cas du lot)")
at(0, 3, -30)
window:SetAttribute("Broken", true)
glassA.CanCollide, glassB.CanCollide = false, false
glassA.Transparency, glassB.Transparency, crack.Transparency = 1, 1, 1 -- cassee : le serveur la cache
HEARTBEAT:Fire(0.2)
at(0, 3, -50)
check(glassA.Transparency == 1 and open(), "cassee, sortie : rien restaure par le client (c'est le serveur)")
at(0, 3, -30)
window:SetAttribute("Broken", false)
glassA.CanCollide, glassB.CanCollide = true, true
glassA.Transparency, glassB.Transparency, crack.Transparency = 0.3, 0.3, 0.5 -- refaite par le serveur, moi dedans
HEARTBEAT:Fire(0.2)
check(open() and hidden() == ON, ON and "refaite avec moi dedans : invisible et traversable" or "refaite avec moi dedans, coupe : traversable, visible")
at(0, 3, -45)
check(normal() and solid(), "puis sorti : visible et solide")

section("5. les autres joueurs et le serveur ne sont pas touches")
at(0, 3, -60)
aliceRoot.CFrame = CFrame.new(0, 3, -30)
HEARTBEAT:Fire(0.2)
check(normal() and solid(), "Alice dedans, moi dehors : rien chez moi (seul MON personnage compte)")
local src = SOURCES["client/Controllers/NpcGlassController.luau"]
-- Cantin 16/12 : un seul attribut écrit, HiddenInsideLocal, posé sur ce client seulement (barre de PV cachée par WindowController).
local others = select(2, string.gsub(src, ":SetAttribute%(", "")) - select(2, string.gsub(src, ":SetAttribute%(HIDDEN_LOCAL_ATTRIBUTE,", ""))
check(string.find(src, "FireServer", 1, true) == nil and others == 0 and string.find(src, 'HIDDEN_LOCAL_ATTRIBUTE = "HiddenInsideLocal"', 1, true) ~= nil, "le controleur n'envoie rien et n'ecrit que l'attribut local HiddenInsideLocal")
check(window:GetAttribute("Broken") == false and window:GetAttribute("WindowRegenAt") == nil, "attributs de la vitrine inchanges")

print(string.format("%d vérification(s), %d échec(s)", CHECKS, FAILS))
if FAILS > 0 then
	print("Sortie des modules :")
	dumpLog()
end

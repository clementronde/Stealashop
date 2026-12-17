--!nocheck
-- Banc l858sign (L-858, Clément 13/12 ; Features.PlotSignRemoved / …Dev) : la plaque NameSign des boutiques des joueurs est retirée.
-- Faux Roblox du banc a11 ; vrais PlotService, Find, LiveFeatures, Features, DeepFreeze ; Models, DataService, AntiCheatService et Net en
-- bouchons. PASSE = "allume" (arbre tel quel, jeu DEV) ou "coupe" (copie de src, PlotSignRemoved et …Dev à false).
-- Trois parcelles : 1 plaque avec OwnerName (« SENTINEL »), 2 sans plaque, 3 plaque sans OwnerName. ReserveForBot les prend dans
-- l'ordre 3, 2, 1 et appelle updateSign. Attentes en dur pour chaque passe.

local ON = PASSE == "allume"
local function expect(cond, label)
	check(cond, (if ON then "[allumé] " else "[coupé] ") .. label)
end
local function section(t)
	print("-- " .. t)
end

-- Le faux Roblox d'a11 n'a ni Vector3.FromNormalId ni CFrame:VectorToWorldSpace (utilisés par la plaque créée, passe coupée).
Font = { fromEnum = function(e) return e end }
Vector3.FromNormalId = function(face)
	local name = tostring(face)
	local x = if string.find(name, "Right") then 1 elseif string.find(name, "Left") then -1 else 0
	local y = if string.find(name, "Top") then 1 elseif string.find(name, "Bottom") then -1 else 0
	local z = if string.find(name, "Back") then 1 elseif string.find(name, "Front") then -1 else 0
	return Vector3.new(x, y, z)
end
do
	local vmt = getmetatable(Vector3.new(0, 0, 0))
	local vbase = vmt.__index
	vmt.__index = function(v, k)
		if k == "Dot" then
			return function(a, b)
				return a.X * b.X + a.Y * b.Y + a.Z * b.Z
			end
		end
		return vbase(v, k)
	end
	local mt = getmetatable(CFrame.new(0, 0, 0))
	local base = mt.__index
	mt.__index = function(c, k)
		if k == "VectorToWorldSpace" then
			return function(self, v)
				return self.Rotation * v
			end
		end
		return base(c, k)
	end
end

SOURCES["stub/ProductIdsDev"] = "return { IsDev = true }"
SOURCES["stub/Models"] = "return { Plot = { Tag = \"PlayerPlot\" } }"
SOURCES["stub/AntiCheatService"] = "return { Allow = function() end }"
SOURCES["stub/DataService"] = "return { OnProfileLoaded = function() end, IsLoaded = function() return false end }"
SOURCES["stub/Net"] = "return { Server = {}, Client = {} }"

local shared = make("Folder", { Name = "Shared" }, ReplicatedStorage)
local config = make("Folder", { Name = "Config" }, shared)
moduleScript(config, "Features", "shared/Config/Features.luau")
moduleScript(config, "DeepFreeze", "shared/Config/DeepFreeze.luau")
moduleScript(config, "ProductIds", "stub/ProductIdsDev")
if SOURCES["shared/Config/LiveFeatures.luau"] then
	moduleScript(config, "LiveFeatures", "shared/Config/LiveFeatures.luau")
end
moduleScript(shared, "LiveFeatures", "shared/LiveFeatures.luau")
local contract = make("Folder", { Name = "Contract" }, shared)
moduleScript(contract, "Find", "shared/Contract/Find.luau")
moduleScript(contract, "Models", "stub/Models")
local netFolder = make("Folder", { Name = "Net" }, shared)
moduleScript(netFolder, "Net", "stub/Net")
local services = make("Folder", { Name = "Services" }, make("Folder", { Name = "Server" }, ServerScriptService))
moduleScript(services, "AntiCheatService", "stub/AntiCheatService")
moduleScript(services, "DataService", "stub/DataService")
local plotModule = moduleScript(services, "PlotService", "server/Services/PlotService.luau")

section("0. passe")
local Features = requireModule(config.Features, "server")
expect(Features.PlotSignRemoved == ON, "PROD : PlotSignRemoved = " .. tostring(ON) .. " (dépôt : true depuis l'alignement du 17/12 tard ; la passe coupe le remet à false avec …Dev ; avant : false)")
expect(Features.PlotSignRemovedDev == ON, "PlotSignRemovedDev = " .. tostring(ON))

section("1. parcelles")
local function newPlot(index, name)
	local plot = make("Model", { Name = name, WorldPivot = CFrame.new(index * 100, 0, 0) }, Workspace)
	plot:SetAttribute("PlotIndex", index)
	make("Part", { Name = "Bounds", CFrame = CFrame.new(index * 100, 18, 0), Size = Vector3.new(64, 36, 80), CanCollide = false }, plot)
	CollectionService:AddTag(plot, "PlayerPlot")
	return plot
end
local p1, p2, p3 = newPlot(1, "PLOT_Shop_01"), newPlot(2, "PLOT_Shop_02"), newPlot(3, "PLOT_Shop_03")
local sign1 = make("Part", { Name = "NameSign", Size = Vector3.new(8, 2, 0.5), CFrame = CFrame.new(100, 5, -40) }, make("Model", { Name = "PlotDoor" }, p1))
local label1 = make("TextLabel", { Name = "OwnerName", Text = "SENTINEL" }, sign1)
local sign3 = make("Part", { Name = "NameSign", Size = Vector3.new(8, 2, 0.5), CFrame = CFrame.new(300, 5, -40) }, make("Model", { Name = "PlotDoor" }, p3))

local function count(plot)
	return #Methods.GetDescendants(plot)
end
local before = { count(p1), count(p2), count(p3) }

local PlotService = requireModule(plotModule, "server")
clearLog()
PlotService.Init()
expect(#PlotService.GetPlots() == 3, "les 3 parcelles sont connues")
expect(logCount("WARN", "pas de NameSign") == (if ON then 0 else 1), "avertissement « pas de NameSign » : " .. (if ON then "aucun" else "un (parcelle 2)"))
expect(logCount("WARN", "aucune pièce") == 0, "aucun avertissement « aucune pièce »")

section("2. un bot prend les parcelles 3, 2, 1")
local got3 = PlotService.ReserveForBot("Alice")
local got2 = PlotService.ReserveForBot("Bob")
local got1 = PlotService.ReserveForBot("Cleo")
expect(got3 == p3 and got2 == p2 and got1 == p1, "ordre d'attribution inchangé : 3, 2, 1")
expect(label1.Text == (if ON then "SENTINEL" else "Cleo's Shop"), "parcelle 1 : OwnerName " .. (if ON then "pas réécrit" else "écrit « Cleo's Shop »"))
local gui3 = sign3:FindFirstChildWhichIsA("SurfaceGui")
expect((gui3 == nil) == ON, "parcelle 3 : SurfaceGui OwnerSign " .. (if ON then "pas créé" else "créé"))
if not ON then
	expect(gui3 ~= nil and gui3.Enabled == true and gui3:FindFirstChild("OwnerName").Text == "Alice's Shop", "coupé : plaque écrite « Alice's Shop », comme avant")
end
expect(count(p2) == before[2], "parcelle 2 (sans plaque) : rien de créé")
expect(count(p1) == before[1] and count(p3) == before[3] + (if ON then 0 else 2), "parcelles 1 et 3 : " .. (if ON then "aucune instance ajoutée" else "SurfaceGui + TextLabel ajoutés (3)"))
expect(p1:GetAttribute("BotName") == "Cleo" and p2:GetAttribute("BotName") == "Bob", "attributs de parcelle inchangés (BotName)")

section("3. libération")
PlotService.ReleaseBot(p3)
PlotService.ReleaseBot(p2)
PlotService.ReleaseBot(p1)
expect(label1.Text == (if ON then "SENTINEL" else ""), "parcelle 1 libérée : " .. (if ON then "OwnerName toujours intact" else "OwnerName vidé"))
expect(p3:GetAttribute("BotName") == nil, "BotName retiré")
expect(PlotService.IsBotPlot(p3) == false, "parcelle 3 libre")
expect(logCount("WARN", "attempt") == 0, "aucune erreur Luau dans les logs")

print(string.format("%d vérification(s), %d échec(s)", CHECKS, FAILS))
if FAILS > 0 then
	print("Sortie des modules :")
	dumpLog()
end

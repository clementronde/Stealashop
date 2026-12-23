--!nocheck
---------------------------------------------------------------- robuxbulles, partie « bulles » (L-861)
-- Vrai BubbleController ; le serveur est simulé par les écoutes du faux Net (BubbleSpawn(id, N, durée, prix)).
local ON = VARIANTE == "on"
do -- GuiService absent du faux Roblox d'a39 : ajouté pour ce contrôleur
	local base = games.client
	local guiService = { ReducedMotionEnabled = false }
	games.client = {
		GetService = function(_self, name)
			if name == "GuiService" then
				return guiService
			end
			return base:GetService(name)
		end,
		IsLoaded = function()
			return true
		end,
		Loaded = base.Loaded,
	}
end
-- Modèle de Clément relevé dans Studio (13/12) : Button > MultiplierLabel, PricePill (RobuxIcon, PriceLabel), Shine.
local ui = folder(ASSETS, "UI")
local function paidModel()
	local gui = make("BillboardGui", { Name = "BB_TrainBubblePaid" }, ui)
	local button = make("TextButton", { Name = "Button", Text = "" }, gui)
	make("Frame", { Name = "Shine" }, button)
	make("TextLabel", { Name = "MultiplierLabel", Text = "x10" }, button)
	local pill = make("Frame", { Name = "PricePill" }, button)
	make("ImageLabel", { Name = "RobuxIcon" }, pill)
	make("TextLabel", { Name = "PriceLabel", Text = "99" }, pill)
	return gui
end
local MODEL = paidModel()
startClient()
moduleScript(CONTROLLERS, "BubbleController", "client/Controllers/BubbleController.luau")
local Bubble = clientModule("BubbleController")
Bubble.Start()
flush()
check(type(NET_HANDLERS.BubbleSpawn) == "function", "BubbleController écoute BubbleSpawn")

local function find(id)
	for _, gui in PLAYER_GUI:GetChildren() do
		if gui:IsA("BillboardGui") and gui.Name == "BB_TrainBubblePaid" then
			if gui:GetAttribute("BancId") == nil then
				gui:SetAttribute("BancId", id)
			end
			if gui:GetAttribute("BancId") == id then
				return gui
			end
		end
	end
	return nil
end
local function visibleText(gui, text)
	for _, d in gui:GetDescendants() do
		if d:IsA("TextLabel") and string.find(d.Text, text, 1, true) then
			local node, seen = d, true
			while node and node ~= gui do
				if node.Visible == false then
					seen = false
				end
				node = node.Parent
			end
			if seen then
				return true
			end
		end
	end
	return false
end

section("U1 bulle payante, modèle de Clément")
NET_HANDLERS.BubbleSpawn("B1", 10, 6, 29)
flush()
advance(0.3)
local g1 = find("B1")
check(g1 ~= nil, "bulle payante posée (copie de BB_TrainBubblePaid)")
local pill = g1 and g1:FindFirstChild("PricePill", true)
local label = g1 and g1:FindFirstChild("PriceLabel", true)
local mult = g1 and g1:FindFirstChild("MultiplierLabel", true)
check(mult ~= nil and mult.Text == "×10", `« ×10 » gardé ({mult and mult.Text})`)
if ON then
	check(pill ~= nil and pill.Visible == false, "cadre du prix (pastille et icône Robux) caché")
	check(not visibleText(g1, "29"), "aucun nombre de Robux visible")
else
	check(label ~= nil and label.Text == "29" and pill.Visible ~= false, `coupé : prix « 29 » comme avant ({label and label.Text})`)
end
check(MODEL:FindFirstChild("PricePill", true).Visible ~= false and MODEL:FindFirstChild("PriceLabel", true).Text == "99", "modèle de Clément intact")
local fires = #NET_FIRES
g1:FindFirstChild("Button", true).Activated:Fire()
flush()
local last = NET_FIRES[#NET_FIRES]
check(#NET_FIRES == fires + 1 and last.name == "ClaimBubble" and last.args[1] == "B1", "clic : ClaimBubble au serveur (il ouvre la fenêtre d'achat), comme avant")
check(#MARKET.prompts == 0, "aucune fenêtre ouverte par le client")

section("U2 bulle payante, repli doré (modèle absent)")
MODEL.Parent = nil
NET_HANDLERS.BubbleSpawn("B2", 20, 6, 49)
flush()
advance(0.3)
local g2 = nil
for _, gui in PLAYER_GUI:GetChildren() do
	if gui:IsA("BillboardGui") and gui:GetAttribute("BancId") == nil then
		g2 = gui
	end
end
check(g2 ~= nil, "repli posé")
local tag = g2 and g2:FindFirstChild("PriceLabel", true)
local mult2 = g2 and g2:FindFirstChild("MultiplierLabel", true)
check(mult2 ~= nil and mult2.Text == "×20", "« ×20 » gardé")
if ON then
	check(tag == nil and not visibleText(g2, "49"), "aucun prix sur le repli")
else
	check(tag ~= nil and tag.Text == "49", `coupé : prix « 49 » comme avant ({tag and tag.Text})`)
end

section("U3 bulle gratuite inchangée")
NET_HANDLERS.BubbleSpawn("B3", 3, 6, nil)
flush()
local free = nil
for _, gui in PLAYER_GUI:GetChildren() do
	if gui:IsA("BillboardGui") and gui.Name == "BB_TrainBubble" then
		free = gui
	end
end
check(free ~= nil and free:FindFirstChild("PriceLabel", true) == nil, "bulle gratuite : aucun prix, comme avant")

section("U4 manette (Cantin 23/12) : R2 prend la plus grosse bulle gratuite, jamais une payante")
do
	local fires4 = #NET_FIRES
	NET_HANDLERS.BubbleSpawn("B4", 5, 6, nil)
	NET_HANDLERS.BubbleSpawn("B5", 4, 6, nil)
	flush()
	check(#NET_FIRES == fires4, "rien de pris sans appui")
	check(Bubble.PopBest() == true and #NET_FIRES == fires4 + 1 and NET_FIRES[#NET_FIRES].name == "ClaimBubble" and NET_FIRES[#NET_FIRES].args[1] == "B4", "PopBest : ClaimBubble de la ×5, avant la ×4 et la ×3")
	check(Bubble.PopBest() == true and NET_FIRES[#NET_FIRES].args[1] == "B5", "puis la ×4")
	check(Bubble.PopBest() == true and NET_FIRES[#NET_FIRES].args[1] == "B3", "puis la ×3")
	local before = #NET_FIRES
	check(Bubble.PopBest() == false and #NET_FIRES == before, "seules les payantes restent (×10, ×20) : rien d'envoyé, aucune fenêtre d'achat")
end

summary(`robuxbulles bulles {VARIANTE}`)

-- Banc admin1612, partie B (lot D du 16/12) : vrais Admin/PanelV5, Admin/PanelV6b, PollController et EventThemeController sur le
-- faux arbre d'UI du banc adminv5 (son tests.client.luau, lu jusqu'à « -- 0. Interrupteur », est au-dessus de ces lignes : node,
-- ctx, SENT, FEATURES, PRODUCT, FAKES, PATHS, req, services, fakeTask…). Interrupteur : FEATURES.AdminFixes1612Dev (jeu DEV).
-- Attentes en littéraux.
local function fixes(on: boolean)
	FEATURES.AdminFixes1612 = false
	FEATURES.AdminFixes1612Dev = on
	PRODUCT.IsDev = true
end

-- Compléments du faux Roblox (ajouts purs).
function Node:IsDescendantOf(other)
	local current = rawget(self, "Parent")
	while current do
		if current == other then
			return true
		end
		current = rawget(current, "Parent")
	end
	return false
end
function Node:GetPropertyChangedSignal()
	return { Connect = function() return { Disconnect = function() end } end }
end
function Node:FindFirstChildOfClass(class)
	for _, k in self.kids do
		if k.ClassName == class then
			return k
		end
	end
	return nil
end
TAGS = {}
services.CollectionService = {
	GetTagged = function(_, tag)
		return TAGS[tag] or {}
	end,
}
JSON_NEXT = nil
services.HttpService = {
	JSONDecode = function()
		return JSON_NEXT
	end,
}
services.RunService = { IsStudio = function() return false end }
SPAWNS = 0
local realSpawn = fakeTask.spawn
local function quietSpawn() -- minuteurs (boucles de task.wait) : notés, pas lancés
	fakeTask.spawn = function()
		SPAWNS += 1
	end
end
local function loudSpawn()
	fakeTask.spawn = realSpawn
end
fakeTask.delay = function(_, fn)
	fn()
end
POLL_FIRES = {}
POLL_HANDLERS = {}
FAKES.Net = {
	Client = {
		AdminPoll = { Fire = function(_, ...) table.insert(POLL_FIRES, { ... }) end },
		PollState = { Connect = function(_, fn) table.insert(POLL_HANDLERS, fn) end },
		PollVote = { Fire = function() end },
	},
}
node("ModuleScript", "Net", node("Folder", "Net", SharedF))
PATHS.PanelV6b = "src/client/Controllers/Admin/PanelV6b.luau"
PATHS.PollController = "src/client/Controllers/PollController.luau"
PATHS.EventThemeController = "src/client/Controllers/EventThemeController.luau"
local Find = req(ContractF.Find)
QUERIES = {}
ctx.query = function(tab, a)
	table.insert(QUERIES, tostring(tab) .. "|" .. tostring(a))
end
ctx.f2r = true

-- 1. ABUSE : lignes vidées après LAUNCH (L-929 point 1) ------------------------------------------------------------------------------
do
	local section = node("Frame", "AdminAbuseSection", body)
	local list = node("Frame", "BoostList", section)
	local template = node("TextButton", "Template", list)
	node("TextLabel", "EntryName", template)
	node("TextBox", "RowFactorBox", template)
	node("TextBox", "RowMinutesBox", template)
	local copies = {}
	for _, id in { "Luck", "Cash", "Speed" } do
		local copy = template:Clone()
		copy:SetAttribute("EntryId", id)
		copy.Parent = list
		table.insert(copies, copy)
	end
	local boosts = { template = template, copies = copies }
	local function fill()
		copies[1].RowFactorBox.Text, copies[1].RowMinutesBox.Text = "2", "6"
		copies[2].RowFactorBox.Text, copies[2].RowMinutesBox.Text = "", "10" -- éteinte : sa durée reste
		copies[3].RowFactorBox.Text, copies[3].RowMinutesBox.Text = "3", ""
	end
	fixes(true)
	fill()
	table.clear(SENT)
	PanelV5.Launch(ctx, boosts, true)
	check("L1 allumé : les mêmes commandes partent", #SENT == 2 and SENT[1].text == "Luck" and SENT[1].value == 2 and SENT[2].text == "Speed" and SENT[2].value == 3)
	check("L2 allumé : les lignes lancées reviennent vides (× et durée)", copies[1].RowFactorBox.Text == "" and copies[1].RowMinutesBox.Text == "" and copies[3].RowFactorBox.Text == "")
	check("L3 allumé : une ligne pas lancée garde sa durée", copies[2].RowMinutesBox.Text == "10")
	table.clear(SENT)
	PanelV5.Launch(ctx, boosts, true)
	check("L4 allumé : un second LAUNCH ne relance rien", #SENT == 0 and STATUS == "Fill a line first (type a multiplier).", STATUS)
	fixes(false)
	fill()
	table.clear(SENT)
	PanelV5.Launch(ctx, boosts, true)
	check("L5 coupé : lignes gardées remplies (comme avant)", #SENT == 2 and copies[1].RowFactorBox.Text == "2" and copies[3].RowFactorBox.Text == "3")
	section.Parent = nil
end

-- 2. EVENTS : STOP du camion, du fourgon, de la Fortune Vault (L-935 point 13) -----------------------------------------------------------
do
	local list = node("Frame", "EventList", body)
	local copies = {}
	for _, id in { "Truck", "Van", "Fortune", "FortuneOpen", "LuckRush" } do
		local copy = node("TextButton", "Entry_" .. id, list)
		copy:SetAttribute("EntryId", id)
		node("TextLabel", "StateLabel", copy)
		node("TextLabel", "ActionLabel", copy)
		copies[id] = copy
	end
	local events = { copies = { copies.Truck, copies.Van, copies.Fortune, copies.FortuneOpen, copies.LuckRush } }
	local function states(id)
		return copies[id].StateLabel.Text .. "|" .. copies[id].ActionLabel.Text
	end
	local truck = node("Model", "EventTruck", Workspace)
	TAGS.EventTruck = { truck }
	TAGS.FortuneVault = { node("Model", "FortuneVault", node("Folder", "_Ailleurs")) } -- hors du Workspace : pas en jeu
	fixes(true)
	PanelV5.BindEvents(ctx, events, {})
	check("E1 allumé : camion en jeu → RUNNING · STOP", states("Truck") == "RUNNING|STOP", states("Truck"))
	check("E2 allumé : fourgon pas en route → ONE SHOT · GO", states("Van") == "ONE SHOT|GO", states("Van"))
	check("E3 allumé : vitrine hors du Workspace → ONE SHOT · GO", states("Fortune") == "ONE SHOT|GO", states("Fortune"))
	check("E4 FortuneOpen n'a pas de STOP", states("FortuneOpen") == "ONE SHOT|GO", states("FortuneOpen"))
	check("E5 événement live éteint : OFF · ON (inchangé)", states("LuckRush") == "OFF|ON", states("LuckRush"))
	Workspace:SetAttribute("ArmoredVanState", "Road")
	TAGS.FortuneVault[1].Parent = Workspace
	PanelV5.BindEvents(ctx, events, {})
	check("E6 fourgon en route, vitrine en jeu : STOP", states("Van") == "RUNNING|STOP" and states("Fortune") == "RUNNING|STOP", states("Van") .. " " .. states("Fortune"))
	Workspace:SetAttribute("ArmoredVanState", "Soon")
	PanelV5.BindEvents(ctx, events, {})
	check("E7 fourgon annoncé (Soon) : pas encore de STOP", states("Van") == "ONE SHOT|GO", states("Van"))
	table.clear(SENT)
	PanelV5.EventClick(ctx, "Truck", false)
	PanelV5.EventClick(ctx, "Fortune", true)
	PanelV5.EventClick(ctx, "Van", false)
	check("E8 allumé : un appui sur le camion en jeu l'arrête (StopTruck, ce serveur)", SENT[1] and SENT[1].id == "StartEvent" and SENT[1].text == "StopTruck")
	check("E9 allumé : STOP sur ce serveur même avec ALL SERVERS choisi", SENT[2] and SENT[2].id == "StartEvent" and SENT[2].text == "StopFortune")
	check("E10 fourgon pas en route : lancé comme avant", SENT[3] and SENT[3].id == "StartEvent" and SENT[3].text == "Van")
	fixes(false)
	PanelV5.BindEvents(ctx, events, {})
	check("E11 coupé : camion en jeu → ONE SHOT · GO (comme avant)", states("Truck") == "ONE SHOT|GO", states("Truck"))
	table.clear(SENT)
	PanelV5.EventClick(ctx, "Truck", false)
	check("E12 coupé : un appui relance le camion (comme avant)", SENT[1] and SENT[1].text == "Truck")
	list.Parent = nil
	truck.Parent = nil
	TAGS.EventTruck, TAGS.FortuneVault = nil, nil
	Workspace:SetAttribute("ArmoredVanState", nil)
end

-- 3. POLLS : sondage terminé visible, état relu après LAUNCH (L-935 point 19) ------------------------------------------------------------
do
	quietSpawn()
	local PanelV6b = req(node("ModuleScript", "PanelV6b"))
	local section = node("Frame", "PollsSection", body)
	node("TextBox", "PollQuestionBox", section)
	for i = 1, 4 do
		node("TextBox", "AnswerBox" .. i, section)
	end
	node("TextButton", "Template", node("Frame", "PollDurationList", section))
	node("TextButton", "LaunchPollButton", section)
	local live = node("Frame", "PollLive", section)
	live.Visible = false
	node("Frame", "Template", node("ScrollingFrame", "PollResultList", live))
	node("TextLabel", "PollStatus", node("Frame", "PollStatusBar", live))
	local stop = node("TextButton", "EndPollButton", live)
	local tools = {
		section = function(c, name)
			return Find.path(c.gui, name)
		end,
		render = function(template, entries, fill)
			if template == nil then
				return
			end
			for _, child in template.Parent:GetChildren() do
				if child ~= template and child:GetAttribute("V6Copy") == true then
					child.Parent = nil
				end
			end
			for _, entry in entries do
				local copy = template:Clone()
				copy:SetAttribute("V6Copy", true)
				fill(copy, entry)
				copy.Parent = template.Parent
			end
		end,
		setText = function(root, name, text)
			local found = Find.path(root, name)
			if found then
				found.Text = text
			end
		end,
		mark = function() end,
		onTab = function() end,
	}
	PanelV6b.BindPoll(ctx, tools)
	local status = Find.path(section, "PollStatus")
	local ended = { Id = "job-1", Question = "Q", Answers = { "A", "B" }, Counts = { 1, 2 }, Total = 3, EndsAt = 1000000 - 2, Ended = true }
	local running = { Id = "job-2", Question = "Q", Answers = { "A", "B" }, Counts = { 0, 1 }, Total = 1, EndsAt = 1000000 + 25, Ended = false }
	fixes(true)
	PanelV6b.Receive("Poll", ended)
	check("P1 allumé : sondage terminé, PollLive montré (avant : caché, LAUNCH répondait « A poll is running » sans rien montrer)", live.Visible == true)
	check("P2 allumé : END NOW caché après la fin (le serveur le refuse)", stop.Visible == false)
	check("P3 allumé : statut « ENDED · 3 votes · new poll in 8 s »", status.Text == 'ENDED<font color="#FFFFFF"> · 3 votes · new poll in 8 s</font>', status.Text)
	PanelV6b.Receive("Poll", running)
	check("P4 allumé : sondage en cours, PollLive et END NOW montrés", live.Visible == true and stop.Visible == true)
	check("P5 statut d'un sondage en cours (inchangé)", status.Text == 'RUNNING<font color="#FFFFFF"> · 1 votes · 0:25 left</font>', status.Text)
	PanelV6b.Receive("Poll", { Id = "" })
	check("P6 plus de sondage : PollLive caché", live.Visible == false and status.Text == "No poll running.", status.Text)
	section.PollQuestionBox.Text = "Next zone?"
	section.AnswerBox1.Text = "Yes"
	section.AnswerBox2.Text = "No"
	table.clear(QUERIES)
	click(section.LaunchPollButton)
	check("P7 allumé : LAUNCH envoie le sondage puis redemande l'état (PollLive et END NOW à jour)", #POLL_FIRES == 1 and POLL_FIRES[1][2] == "Next zone?" and QUERIES[1] == "Poll|nil", QUERIES[1])
	fixes(false)
	PanelV6b.Receive("Poll", ended)
	check("P8 coupé : sondage terminé, PollLive caché (comme avant)", live.Visible == false)
	check("P9 coupé : statut d'avant", status.Text == "Poll ended · 3 votes", status.Text)
	table.clear(QUERIES)
	click(section.LaunchPollButton)
	check("P10 coupé : LAUNCH sans relecture (comme avant)", #POLL_FIRES == 2 and #QUERIES == 0)
	section.Parent = nil
	loudSpawn()
end

-- 4. Écran des joueurs : UI_Poll_F2R lu quand UI_Poll manque (L-935 point 19) ------------------------------------------------------------
do
	quietSpawn()
	local controllers = node("Folder", "Controllers")
	node("ModuleScript", "Motion", node("Folder", "UI", controllers))
	FAKES.Motion = {
		Activated = function(button)
			return { Connect = function(_, fn) rawset(button, "_click", fn) end }
		end,
	}
	local PollController = req(node("ModuleScript", "PollController", controllers))
	local playerGui = node("PlayerGui", "PlayerGui", localPlayer)
	playerGui.ChildAdded = { Connect = function() end }
	local screen = node("ScreenGui", "UI_Poll_F2R", playerGui)
	screen.Enabled = false
	local root = node("Frame", "Root", screen)
	node("TextLabel", "QuestionLabel", root)
	for i = 1, 2 do
		local choice = node("TextButton", "ChoiceButton" .. i, root)
		node("TextLabel", "AnswerLabel", choice)
	end
	table.clear(POLL_HANDLERS)
	PollController.Start()
	local handler = POLL_HANDLERS[#POLL_HANDLERS]
	fixes(false)
	JSON_NEXT = { Id = "job-3", Question = "Best zone?", Answers = { "Mini Mart", "Pirate Port" }, Counts = { 0, 0 }, Total = 0, EndsAt = 1000000 + 30, Ended = false }
	handler("{}")
	check("U1 coupé : UI_Poll_F2R pas lu (comme avant : aucun écran)", screen.Enabled == false)
	fixes(true)
	JSON_NEXT = table.clone(JSON_NEXT)
	handler("{}")
	check("U2 allumé : sans UI_Poll, UI_Poll_F2R ouvert avec la question", screen.Enabled == true and root.QuestionLabel.Text == "Best zone?", root.QuestionLabel.Text)
	check("U3 allumé : réponses écrites", root.ChoiceButton1.AnswerLabel.Text == "Mini Mart" and root.ChoiceButton2.AnswerLabel.Text == "Pirate Port")
	local main = node("ScreenGui", "UI_Poll", playerGui)
	main.Enabled = false
	local mainRoot = node("Frame", "Root", main)
	node("TextLabel", "QuestionLabel", mainRoot)
	JSON_NEXT = table.clone(JSON_NEXT)
	handler("{}")
	check("U4 UI_Poll posé : c'est lui qui s'ouvre", main.Enabled == true and mainRoot.QuestionLabel.Text == "Best zone?")
	playerGui.Parent = nil
	loudSpawn()
end

-- 5. Ciels : plusieurs thèmes ensemble (L-929 point 1) -----------------------------------------------------------------------------------
do
	local COLOR = {}
	local function C(r, g, b)
		return setmetatable({ R = r, G = g, B = b }, COLOR)
	end
	Color3 = { new = C, fromRGB = function(r, g, b) return C(r / 255, g / 255, b / 255) end, fromHex = function() return C(0, 0, 0) end }
	local baseTypeof = typeof
	typeof = function(v)
		if getmetatable(v) == COLOR then
			return "Color3"
		end
		return baseTypeof(v)
	end
	services.Lighting = node("Lighting", "Lighting")
	local Theme = req(node("ModuleScript", "EventThemeController", node("Folder", "Controllers2")))
	local boosts = { { Boost = { Id = "Luck" }, Factor = 2 }, { Boost = { Id = "Speed" }, Factor = 3 }, { Boost = { Id = "Cash" }, Factor = 1.5 } }
	local map = { Luck = { Theme = "Cloverfall", MinFactor = 2 }, Speed = { Theme = "SpeedStorm", MinFactor = 2 }, Cash = { Theme = "MoneyRain", MinFactor = 2 } }
	local list = Theme.WantedAll(nil, boosts, map, nil, nil, 1000000, {})
	check("T1 Luck ×2 et Speed ×3 ensemble : les deux thèmes voulus, dans l'ordre", #list == 2 and list[1] == "Cloverfall" and list[2] == "SpeedStorm", table.concat(list, ","))
	list = Theme.WantedAll("Disco", boosts, map, "ItemRain", 1000000 + 60, 1000000, { ItemRain = "ItemRainTheme" })
	check("T2 thème d'admin abuse d'abord, puis boosts, puis l'événement live", table.concat(list, ",") == "Disco,Cloverfall,SpeedStorm,ItemRainTheme", table.concat(list, ","))
	list = Theme.WantedAll("Cloverfall", boosts, map, "ItemRain", 1000000 - 1, 1000000, { ItemRain = "ItemRainTheme" })
	check("T3 sans doublon ; événement live fini : pas de thème", table.concat(list, ",") == "Cloverfall,SpeedStorm", table.concat(list, ","))
	check("T4 rien en cours : aucun thème", #Theme.WantedAll(nil, {}, map, nil, nil, 1000000, {}) == 0)
	local function near(a, b)
		return a ~= nil and b ~= nil and math.abs(a - b) < 1e-9
	end
	local orig = { AtmDensity = 0.3, CcTint = C(1, 1, 1), CcBrightness = 0, ShiftTop = C(0, 0, 0) }
	local green = { AtmDensity = 0.5, CcTint = C(0, 1, 0), CcBrightness = 0.2, ShiftTop = C(0, 0.2, 0) }
	local blue = { AtmDensity = 0.1, CcTint = C(0, 0, 1), CcBrightness = 0.2, ShiftTop = C(0, 0, 0.2) }
	local one = Theme.Mix(orig, { { values = green, weight = 1 } })
	check("T5 un thème seul, entré : exactement ses valeurs", near(one.AtmDensity, 0.5) and near(one.CcTint.R, 0) and near(one.CcTint.G, 1) and near(one.CcBrightness, 0.2))
	local half = Theme.Mix(orig, { { values = green, weight = 0.5 } })
	check("T6 un thème à mi-fondu : la moitié du chemin", near(half.AtmDensity, 0.4) and near(half.CcTint.R, 0.5) and near(half.CcTint.B, 0.5) and near(half.CcBrightness, 0.1))
	local both = Theme.Mix(orig, { { values = green, weight = 1 }, { values = blue, weight = 1 } })
	check("T7 deux thèmes entrés : teinte partagée (vert et bleu à moitié)", near(both.CcTint.R, 0) and near(both.CcTint.G, 0.5) and near(both.CcTint.B, 0.5), `{both.CcTint.R},{both.CcTint.G},{both.CcTint.B}`)
	check("T8 deux thèmes : écarts moyennés, jamais doublés", near(both.AtmDensity, 0.3) and near(both.CcBrightness, 0.2) and near(both.ShiftTop.G, 0.1) and near(both.ShiftTop.B, 0.1))
	check("T9 valeur absente de la lumière d'origine : reste absente", both.AtmColor == nil and both.AtmHaze == nil)
	local none = Theme.Mix(orig, {})
	check("T10 aucun thème : la lumière d'origine exacte", near(none.AtmDensity, 0.3) and near(none.CcTint.G, 1) and near(none.ShiftTop.R, 0))
	typeof = baseTypeof
end

print(`banc admin1612 B : {checks} vérification(s), {fails} échec(s)`)

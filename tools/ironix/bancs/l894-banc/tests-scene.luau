--!nocheck
-- Banc l894, scène (Reveal/Chest sur le faux Roblox d'a53, horloge simulée : Chest.Step image par image). Ce que le joueur
-- voit, mesuré sur les copies : capot qui saute (5, 8, 11, 14°) puis s'ouvre (108, 101, 104°), une seule silhouette à la
-- fois, colis parti sous les silhouettes et à la rupture, fragments éteints au blanc, gagnant blanc puis en couleur, objet
-- du serveur, « Done » une seule fois à la fin de la partition, un son à la fois chez l'ouvreur, tout retiré à la fin.
-- Coût : pièces touchées par image bornées.

-- Compléments du faux Roblox (ce que Reveal/Chest appelle en plus).
do
	local oldIndex = CFMT.__index
	CFMT.__index = function(c, k)
		if k == "VectorToWorldSpace" then
			return function(self, v)
				return mulRV(self.r, v)
			end
		end
		return oldIndex(c, k)
	end
	Color3.fromHSV = Color3.fromHSV or function(h, s, v)
		return Color3.new(v, v, v)
	end
	NumberSequenceKeypoint = NumberSequenceKeypoint or { new = function(t, v, e) return { Time = t, Value = v, Envelope = e } end }
	EMITTED = {}
	Methods.Emit = Methods.Emit or function(self, n)
		EMITTED[self] = (EMITTED[self] or 0) + n
	end
	Methods.Clear = Methods.Clear or function() end
	PLAYED = {}
	Methods.Play = Methods.Play or function(self)
		table.insert(PLAYED, { t = simTime, name = self.Name, volume = self.Volume })
		self.IsPlaying = true
	end
	Methods.Stop = Methods.Stop or function(self)
		self.IsPlaying = false
	end
	Methods.RemoveTag = Methods.RemoveTag or function() end
	Methods.WorldToViewportPoint = Methods.WorldToViewportPoint or function(_, p)
		return Vector3.new(495, 300, 1), true
	end
	Methods.GetScale = function(self)
		return rawget(self, "_scale") or 1
	end
	Methods.ScaleTo = function(self, s)
		local old = rawget(self, "_scale") or 1
		local f = s / old
		local pivot = Methods.GetPivot(self)
		for _, d in self:GetDescendants() do
			if d:IsA("BasePart") then
				local offset = pivot:ToObjectSpace(d.CFrame)
				d.Size = d.Size * f
				d.CFrame = pivot * (CFrame.new(offset.Position * f) * offset.Rotation)
			end
		end
		rawset(self, "_scale", s)
	end
end

local run = function()
	local Items = sharedModule("Config/Items")
	local UnboxPlan = sharedModule("UnboxPlan", "client")
	local revealFolder = folder(CONTROLLERS, "Reveal")
	moduleScript(revealFolder, "ChestPlan", "client/Controllers/Reveal/ChestPlan.luau")
	moduleScript(revealFolder, "Chest", "client/Controllers/Reveal/Chest.luau")
	local Chest = requireModule(revealFolder:FindFirstChild("Chest"), "client")
	local ChestPlan = requireModule(revealFolder:FindFirstChild("ChestPlan"), "client")
	check(type(Chest) == "table" and type(Chest.Begin) == "function", "Reveal/Chest chargé")

	-- Assets : colis BOX_Mythic (Body, Lid), objets de la zone 6, sons, animation Unbox_Open.
	local boxes = folder(ASSETS, "Boxes")
	local box = make("Model", { Name = "BOX_Mythic" }, boxes)
	local body = make("Part", { Name = "Body", Size = Vector3.new(3, 2.4, 3), CFrame = CFrame.new(0, 1.2, 0), Color = Color3.fromRGB(120, 60, 200) }, box)
	local lid = make("Model", { Name = "Lid" }, box)
	make("Part", { Name = "LidTop", Size = Vector3.new(3, 0.3, 3), CFrame = CFrame.new(0, 2.55, 0) }, lid)
	box.PrimaryPart = body
	local itemsFolder = folder(ASSETS, "Items")
	for _, item in Items.List do
		if itemsFolder:FindFirstChild(item.Asset) == nil then
			local m = make("Model", { Name = item.Asset }, itemsFolder)
			local p = make("Part", { Name = "Mesh", Size = Vector3.new(2, 3, 1), CFrame = CFrame.new(0, 1.5, 0), Color = Color3.fromRGB(200, 180, 40) }, m)
			m.PrimaryPart = p
		end
	end
	local sounds = folder(ASSETS, "Sounds")
	for _, name in { "Unbox_BoxSlide", "Unbox_Kick", "UI_Click_Tick", "Unbox_OddsTick", "Unbox_CrowbarCreak", "Unbox_Suspense", "Unbox_Smoke", "Reveal_LandColossal", "Cash_Collect" } do
		make("Sound", { Name = name, TimeLength = 0, PlaybackSpeed = 1, Volume = 0.5 }, sounds)
	end
	local animations = folder(folder(ASSETS, "Animations"), "Player")
	make("Animation", { Name = "Unbox_Open", AnimationId = "rbxassetid://1" }, animations)
	TRACK_LENGTH.Unbox_Open = 40 / 30
	CAMERA.ViewportSize = Vector2.new(990, 960)

	local plan = UnboxPlan.parse("Hammer:Mythic|250|1.00|111111")
	local fx = folder(Workspace, "_RevealFX")
	local hidden = 0
	local function ctxFor(opener, player)
		return {
			Id = "Test1",
			Opener = opener,
			Player = player,
			Store = nil,
			ShelfBox = nil,
			Base = CFrame.new(0, 0, 0),
			Rarity = "Mythic",
			ItemId = "Z6_FoudreDeZeus",
			Weight = 1000,
			FinalScale = 2,
			Plan = plan,
			Scale = nil,
			Word = nil,
			IncomeText = "+$1.2K/s",
			FormatWeight = function(kg)
				return `{kg} kg`
			end,
			LowEnd = false,
			Reduced = false,
			Folder = fx,
			Hide = function()
				hidden += 1
			end,
		}
	end

	-- Spectateur : la scène 3D seule.
	local state, why = Chest.Begin(ctxFor(false, nil))
	check(state ~= nil, `Chest.Begin : scène construite ({tostring(why)})`)
	if state == nil then
		return
	end
	local p = state.plan
	check(p.target == 250 and p.shapes[#p.shapes].id == "Z6_FoudreDeZeus", "objet et cote du serveur (Z6_FoudreDeZeus, 1 IN 250)")
	local copy = fx:FindFirstChild("ChestBox")
	local copyBody = copy and copy:FindFirstChild("Body")
	local copyLid = copy and copy:FindFirstChild("LidTop", true)
	check(copyBody ~= nil and copyLid ~= nil, "copie locale du colis (Body, Lid) dans le dossier de la scène")
	local function angleNow()
		local rel = copyBody.CFrame:ToObjectSpace(copyLid.CFrame)
		local r = rawget(rel, "r")
		return math.deg(math.atan2(r[8], r[5]))
	end
	local function visibleParts(model)
		local n = 0
		for _, d in model:GetDescendants() do
			if d:IsA("BasePart") and d.Transparency < 1 then
				n += 1
			end
		end
		return n
	end
	local shapes = {}
	for _, child in fx:GetChildren() do
		if string.sub(child.Name, 1, 6) == "Shape_" then
			table.insert(shapes, child)
		end
	end
	local gain = fx:FindFirstChild("ChestItem")
	check(#shapes == #p.shapes and gain ~= nil, `une silhouette par forme ({#shapes}/{#p.shapes}) et l'objet gagné`)
	local samples = {}
	for j = 1, #p.hits do
		samples[#samples + 1] = { at = p.hits[j] + ChestPlan.Hop(p, j) * 0.43, want = 2 + 3 * j, label = `coup {j}` }
	end
	samples[#samples + 1] = { at = p.lift + p.course * 0.72, want = 108, label = "ouverture" }
	samples[#samples + 1] = { at = p.lift + p.course * 0.88, want = 101, label = "retour" }
	samples[#samples + 1] = { at = p.lift + p.course, want = 104, label = "pose" }
	local dt = 1 / 120
	local doneCount, doneAt = 0, nil
	local oneShape, crateGone, fragmentsOff, whiteOk, colorOk, maxTouched = true, true, true, true, true, 0
	local sampleIndex = 1
	local t = 0
	local angles = {}
	while t < p.finish + 0.5 do
		-- avance exactement jusqu'au prochain échantillon du capot s'il tombe dans ce pas
		local step = dt
		local sample = samples[sampleIndex]
		if sample and t + step >= sample.at then
			step = sample.at - t
		end
		local event = Chest.Step(state, step)
		t += step
		if event == "Done" then
			doneCount += 1
			doneAt = t
		end
		if sample and math.abs(t - sample.at) < 1e-9 then
			angles[sampleIndex] = angleNow()
			sampleIndex += 1
		end
		maxTouched = math.max(maxTouched, state.perFrame)
		if t >= p.shapesAt + 0.02 and t < p.white then
			local n = 0
			for _, m in shapes do
				n += if visibleParts(m) > 0 then 1 else 0
			end
			oneShape = oneShape and n == 1 and visibleParts(gain) == 0
		end
		if t >= p.color - 0.24 and t < p.finish then
			crateGone = crateGone and visibleParts(copy) == 0
		end
		if t >= p.white + 1e-6 then
			for _, child in fx:GetChildren() do
				if child.Name == "Fragment" and child.Transparency < 1 then
					fragmentsOff = false
				end
			end
		end
		if t >= p.white + 1e-6 and t < p.color then
			local winner = fx:FindFirstChild("Shape_Z6_FoudreDeZeus")
			local part = winner and winner:FindFirstChildWhichIsA("BasePart", true)
			whiteOk = whiteOk and part ~= nil and part.Transparency < 1 and part.Color.R == 1 and part.Color.G == 1 and part.Color.B == 1
		end
		if t >= p.color + 1e-6 then
			colorOk = colorOk and visibleParts(gain) > 0
		end
	end
	for i, s in samples do
		check(angles[i] ~= nil and math.abs(angles[i] - s.want) < 0.2, `capot, {s.label} : {s.want}° (mesuré sur la copie : {string.format("%.2f", angles[i] or -1)})`)
	end
	check(doneCount == 1 and doneAt and math.abs(doneAt - p.finish) < 1e-6, `« Done » une fois, à la fin de la partition ({doneCount}, {tostring(doneAt)})`)
	check(oneShape, "une seule silhouette visible à la fois, l'objet gagné caché pendant l'index")
	check(crateGone, "colis invisible 0,24 s avant la couleur (et sous les silhouettes)")
	check(fragmentsOff, "fragments éteints au blanc")
	check(whiteOk, "seule la silhouette gagnante blanchit")
	check(colorOk, "l'objet en couleur à partir de la couleur")
	check(maxTouched <= 30, `coût : au plus 30 pièces touchées par image ({maxTouched})`)
	local created = #fx:GetChildren()
	Chest.Destroy(state)
	check(#fx:GetChildren() == 0, `fin : tout retiré ({created} → {#fx:GetChildren()})`)

	-- L-896 (Clément 13/12, tailles des BOX_<Rareté>) : une caisse Commune (2 studs) et une Légendaire (3,2 studs) gardent
	-- leur rapport de taille dans la scène (aucun plancher de 3 studs).
	local function boxModel(name, height)
		local m = make("Model", { Name = name }, boxes)
		local b = make("Part", { Name = "Body", Size = Vector3.new(height, height * 0.8, height), CFrame = CFrame.new(0, height * 0.4, 0) }, m)
		local l = make("Model", { Name = "Lid" }, m)
		make("Part", { Name = "LidTop", Size = Vector3.new(height, height * 0.2, height), CFrame = CFrame.new(0, height * 0.9, 0) }, l)
		m.PrimaryPart = b
	end
	boxModel("BOX_Common", 2)
	boxModel("BOX_Legendary", 3.2)
	local function shownHeight(rarity, itemId, odds)
		local ctx = ctxFor(false, nil)
		ctx.Rarity = rarity
		ctx.ItemId = itemId
		ctx.Weight = 1
		ctx.Plan = UnboxPlan.parse(`Hammer:{rarity}|{odds}|1.00|111111`)
		local st = Chest.Begin(ctx)
		if st == nil then
			return nil
		end
		Chest.Step(st, st.plan.intro) -- posé au sol, avant le premier coup
		local copyBox = fx:FindFirstChild("ChestBox")
		local h = copyBox and copyBox:GetExtentsSize().Y
		Chest.Destroy(st)
		return h
	end
	local hc = shownHeight("Common", "Z1_Canette67", 10)
	local hl = shownHeight("Legendary", "Z6_Pegase", 21)
	check(hc ~= nil and hl ~= nil and math.abs(hl / hc - 1.6) < 0.01, `L-896 : Commune {tostring(hc)} et Légendaire {tostring(hl)} studs, rapport 1,6 gardé (aucun plancher)`)
	check(hc ~= nil and hc < 2.9, `L-896 : la Commune n'est pas montée à 3 studs ({tostring(hc)})`)

	-- Ouvreur : sons (un à la fois), perso placé et effacé en local, puis rendu.
	local ada = join("Ada", newProfile8(), 91)
	advance(1)
	table.clear(PLAYED)
	Players.LocalPlayer = ada
	local s2 = Chest.Begin(ctxFor(true, ada))
	check(s2 ~= nil, "ouvreur : scène construite")
	if s2 then
		local playing, overlap = 0, false
		local function count()
			local n = 0
			for _, child in s2.anchor:GetChildren() do
				if child:IsA("Sound") and child.IsPlaying then
					n += 1
				end
			end
			return n
		end
		local gui = ada.PlayerGui:FindFirstChild("ChestOpenText")
		check(gui ~= nil and gui:IsA("ScreenGui") and gui.IgnoreGuiInset == true, "ouvreur : textes dans un ScreenGui « ChestOpenText » (hors HudMask)")
		local q = s2.plan
		local fadedMid = false
		local seen = { luck = false, odds = false, ninetyNine = false, stack = false, income = false, wrong = 0 }
		local tt = 0
		while tt < q.finish + 0.1 do
			Chest.Step(s2, 1 / 60)
			tt += 1 / 60
			overlap = overlap or count() > 1
			if tt > q.open + 0.2 and tt < q.finish - 0.05 then
				fadedMid = fadedMid or ada.Character.Head.LocalTransparencyModifier == 1
			end
			if gui then
				local luckRow = gui:FindFirstChild("LuckRow")
				local odds = gui:FindFirstChild("Odds")
				local stack = gui:FindFirstChild("Stack")
				local luckText = luckRow and luckRow:FindFirstChild("Luck") and luckRow.Luck:FindFirstChild("Fill")
				local number = odds and odds:FindFirstChild("Number") and odds.Number:FindFirstChild("Fill")
				if tt > q.intro + 0.02 and tt < q.open - 0.02 then
					seen.luck = seen.luck or (luckRow.Visible and luckText and string.find(luckText.Text, "1.", 1, true) ~= nil)
					seen.wrong += if odds.Visible then 1 else 0
				end
				if tt >= q.shapesAt + 0.02 and tt < q.color - 0.02 then
					seen.odds = seen.odds or (odds.Visible and number and number.Text ~= "")
					seen.ninetyNine = seen.ninetyNine or (number and number.Text == "99")
					seen.wrong += if luckRow.Visible then 1 else 0
				end
				if tt >= q.stack + 0.05 then
					local weight = stack:FindFirstChild("Weight") and stack.Weight:FindFirstChild("Fill")
					seen.stack = seen.stack or (stack.Visible and weight and string.find(weight.Text, "kg", 1, true) ~= nil)
				end
				if tt >= q.pose + 0.02 and tt < q.finish then
					local income = gui:FindFirstChild("Income") and gui.Income:FindFirstChild("Fill")
					seen.income = seen.income or (gui.Income.Visible and income and income.Text == "+$1.2K/s")
				end
			end
		end
		check(seen.luck, "ouvreur : « ×N LUCK » affichée pendant les coups")
		check(seen.odds and seen.ninetyNine, "ouvreur : « 1 IN N » pendant l'index, bloqué à 99 sur l'appât")
		check(seen.stack and seen.income, "ouvreur : poids en kg après la couleur, revenu du serveur à la pose")
		check(seen.wrong == 0, `ouvreur : la luck quitte l'écran avant la cote, jamais les deux ensemble ({seen.wrong})`)
		check(#PLAYED == #s2.cues and #PLAYED == 35, `ouvreur : {#s2.cues} sons joués, 35 pour la Mythique témoin ({#PLAYED})`)
		check(not overlap, "ouvreur : jamais deux sons à la fois")
		local root = ada.Character.HumanoidRootPart
		check(math.abs(root.CFrame.Position.Z) < 1e-6 and math.abs(root.CFrame.Position.X) > 2, `ouvreur : perso posé à côté du colis ({tostring(root.CFrame.Position)})`)
		local head = ada.Character.Head
		check(fadedMid, "ouvreur : perso effacé en local après l'ouverture")
		check((head.LocalTransparencyModifier or 0) == 0, "ouvreur : perso rendu dès la fin de la partition (RevealDone)")
		Chest.Destroy(s2)
		check((head.LocalTransparencyModifier or 0) == 0, "ouvreur : perso toujours rendu après la fin")
		check(ada.PlayerGui:FindFirstChild("ChestOpenText") == nil, "ouvreur : textes retirés à la fin")
	end
end

local ok, err = pcall(run)
check(ok, `scène jouée sans erreur ({tostring(err)})`)
summary("l894 scène")

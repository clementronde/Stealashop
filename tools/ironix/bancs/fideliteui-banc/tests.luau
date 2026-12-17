--!nocheck
-- Banc fideliteui (audit copie conforme du 15/12, docs/claude/notes/2026-12-15_audit-copie-conforme.md, parties A1, A2, D) :
-- Features.ProtoFidelityUi / ProtoFidelityUiDev, Config/UiMotion.ProtoFidelity et son câblage dans Controllers/UI/Motion,
-- UiAttrFx, InventoryController, RewardsController, UpgradesListController, SettingsController, GainController,
-- PawnShopController, OfflineController et UiFeelController. Harnais (faux arbre d'instances, mondes PROD, DEV, TEST) repris
-- du banc ui1412. SOURCES est posé par run.sh.
-- Attentes en littéraux, recopiées des prototypes de Clément (fichier et ligne à chaque contrôle), jamais recalculées avec
-- la formule testée. Chaque monde vérifie Motion.ProtoFidelity (LiveFeatures.On) et le calcul allumé ou coupé ; le câblage
-- des contrôleurs (branche allumée, branche coupée gardée) est vérifié dans leur texte.
local checks, fails = 0, 0
local function check(ok, what)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC : " .. what)
	elseif VERBOSE then
		print("ok : " .. what)
	end
end

local PROD_GAME = 0
local DEV_GAME = 10774974820
local TEST_GAME = 10778712931

---------------------------------------------------------------- valeurs Roblox (assez pour la recette)
local function loose(kind)
	return setmetatable({ kind = kind }, { __index = function() return function() return { kind = kind } end end })
end
Vector3, Vector2, UDim, NumberRange, TweenInfo, CFrame, Rect, Font = loose("Vector3"), loose("Vector2"), loose("UDim"),
	loose("NumberRange"), loose("TweenInfo"), loose("CFrame"), loose("Rect"), loose("Font")
Color3 = setmetatable({
	fromHex = function(hex) return { kind = "Color3", hex = string.upper(hex) } end,
	fromRGB = function(r, g, b) return { kind = "Color3", rgb = { r, g, b } } end,
	new = function(r, g, b) return { kind = "Color3", rgb = { (r or 0) * 255, (g or 0) * 255, (b or 0) * 255 } } end,
}, { __index = function() return function() return { kind = "Color3" } end end })
UDim2 = setmetatable({
	fromScale = function(x, y) return { kind = "UDim2", sx = x, sy = y } end,
	new = function(sx, ox, sy, oy) return { kind = "UDim2", sx = sx, ox = ox, sy = sy, oy = oy } end,
	fromOffset = function(x, y) return { kind = "UDim2", ox = x, oy = y } end,
}, { __index = function() return function() return { kind = "UDim2" } end end })
ColorSequenceKeypoint = { new = function(t, c) return { t = t, c = c } end }
NumberSequenceKeypoint = { new = function(t, v) return { t = t, v = v } end }
ColorSequence = { new = function(a) return { kind = "ColorSequence", keys = if type(a) == "table" and a[1] ~= nil then a else { { t = 0, c = a } } } end }
NumberSequence = { new = function(a) return { kind = "NumberSequence", keys = if type(a) == "table" then a else { { t = 0, v = a } } } end }
Enum = setmetatable({}, { __index = function(_, k) return setmetatable({}, { __index = function(_, v) return k .. "." .. v end }) end })

---------------------------------------------------------------- faux arbre d'instances
local GUI = { Frame = true, TextLabel = true, TextButton = true, ImageLabel = true, ImageButton = true, ScrollingFrame = true }
local BUTTON = { TextButton = true, ImageButton = true }
local proto = {}
local function new(class, props, parent)
	local self = { ClassName = class, Name = class, __kids = {}, __attrs = {} }
	if GUI[class] then
		self.Visible = true
	end
	if class == "ScreenGui" then
		self.Enabled = true
	end
	setmetatable(self, { __index = proto })
	for k, v in props or {} do
		self[k] = v
	end
	if parent then
		self:SetParent(parent)
	end
	return self
end
function proto:SetParent(parent)
	local old = rawget(self, "__parent")
	if old then
		for i, kid in old.__kids do
			if kid == self then
				table.remove(old.__kids, i)
				break
			end
		end
	end
	rawset(self, "__parent", parent)
	if parent then
		table.insert(parent.__kids, self)
	end
end
-- `Parent` se lit et s'écrit comme dans Roblox.
local mt = { __index = function(self, k)
	if k == "Parent" then
		return rawget(self, "__parent")
	end
	if proto[k] ~= nil then
		return proto[k]
	end
	for _, kid in rawget(self, "__kids") do -- script.Parent.Config.ProductIds, comme dans Roblox
		if kid.Name == k then
			return kid
		end
	end
	return nil
end, __newindex = function(self, k, v)
	if k == "Parent" then
		proto.SetParent(self, v)
	else
		rawset(self, k, v)
	end
end }
local rawNew = new
new = function(class, props, parent)
	local self = rawNew(class, nil, nil)
	setmetatable(self, mt)
	for k, v in props or {} do
		self[k] = v
	end
	if parent then
		self.Parent = parent
	end
	return self
end
function proto:IsA(class)
	return self.ClassName == class or class == "Instance" or (class == "GuiObject" and GUI[self.ClassName] == true)
		or (class == "GuiButton" and BUTTON[self.ClassName] == true) or (class == "LayerCollector" and self.ClassName == "ScreenGui")
end
function proto:GetChildren() return table.clone(self.__kids) end
function proto:GetDescendants()
	local out = {}
	local function walk(n)
		for _, k in n.__kids do
			table.insert(out, k)
			walk(k)
		end
	end
	walk(self)
	return out
end
function proto:FindFirstChild(name, recursive)
	for _, k in (if recursive then self:GetDescendants() else self.__kids) do
		if k.Name == name then
			return k
		end
	end
	return nil
end
function proto:WaitForChild(name) return assert(self:FindFirstChild(name), "WaitForChild " .. name) end
function proto:FindFirstChildOfClass(class)
	for _, k in self.__kids do
		if k.ClassName == class then
			return k
		end
	end
	return nil
end
function proto:FindFirstChildWhichIsA(class, recursive)
	for _, k in (if recursive then self:GetDescendants() else self.__kids) do
		if k:IsA(class) then
			return k
		end
	end
	return nil
end
function proto:GetAttribute(name) return self.__attrs[name] end
function proto:SetAttribute(name, value) self.__attrs[name] = value end
function proto:Destroy() self.Parent = nil end
function proto:IsDescendantOf(other)
	local p = self.Parent
	while p do
		if p == other then
			return true
		end
		p = p.Parent
	end
	return false
end
Instance = { new = function(class) return new(class) end }

---------------------------------------------------------------- monde : vrais modules dans le faux arbre
local function world(gameId, subs)
	local replicated = new("Folder", { Name = "ReplicatedStorage" })
	local shared = new("Folder", { Name = "Shared" }, replicated)
	local client = new("Folder", { Name = "Controllers" })
	local ui = new("Folder", { Name = "UI" }, client)
	local function place(path)
		local root, rest
		if string.sub(path, 1, 7) == "shared/" then
			root, rest = shared, string.sub(path, 8)
		elseif string.sub(path, 1, 22) == "client/Controllers/UI/" then
			root, rest = ui, string.sub(path, 23)
		else
			return
		end
		rest = string.gsub(rest, "%.luau$", "")
		local node = root
		local parts = string.split(rest, "/")
		for i, part in parts do
			local found = node:FindFirstChild(part)
			if found == nil then
				found = new(if i == #parts then "ModuleScript" else "Folder", { Name = part }, node)
			end
			node = found
		end
		node.__source = path
	end
	for path in SOURCES do
		place(path)
	end
	local runService = { IsStudio = function() return false end, IsRunning = function() return false end,
		IsClient = function() return true end, IsServer = function() return false end }
	local workspace = new("Folder", { Name = "Workspace" })
	local fakeGame = { GameId = gameId, PlaceId = 0, PrivateServerOwnerId = 0, CreatorId = 0 }
	function fakeGame:GetService(name)
		if name == "ReplicatedStorage" then return replicated end
		if name == "RunService" then return runService end
		if name == "Workspace" then return workspace end
		return setmetatable({}, { __index = function() return function() return false end end })
	end
	local cache = {}
	local function req(n)
		local path = assert(n.__source, "pas un module : " .. tostring(n.Name))
		if cache[path] ~= nil then return cache[path] end
		local src = assert(SOURCES[path], "source absente : " .. path)
		if path == "shared/Config/Features.luau" and subs then
			for _, p in subs do
				local out, count = string.gsub(src, p[1], p[2])
				assert(count == 1, p[1] .. " introuvable")
				src = out
			end
		end
		local fn = assert(loadstring(src, "=" .. path))
		local env = setmetatable({ script = n, game = fakeGame, workspace = workspace, task = task }, { __index = getfenv(0) })
		env.require = req
		setfenv(fn, env)
		cache[path] = fn()
		return cache[path]
	end
	return {
		Features = req(shared.Config.Features),
		UiMotion = req(shared.Config.UiMotion),
		LiveFeatures = req(shared.LiveFeatures),
	}
end

local function near(a, b, eps)
	return type(a) == "number" and math.abs(a - b) <= (eps or 1e-4)
end

---------------------------------------------------------------- fichier : interrupteurs et valeurs des prototypes
local W0 = world(PROD_GAME)
local F = W0.Features
check(F.ProtoFidelityUi == true and F.ProtoFidelityUiDev == true, "fichier : ProtoFidelityUi = true (alignement du 17/12 tard ; avant : false), ProtoFidelityUiDev = true")
local UM = W0.UiMotion
local P = UM.ProtoFidelity
check(P ~= nil, "UiMotion.ProtoFidelity existe")
P = P or {}
-- 1. ui_feel_proto.luau l. 42 (SwapOutGap 0,03, SwapOutTime 0,1) ; l. 300 (attente) ; l. 412-413 (ChoiceLabel) ; l. 357 (clic)
check(UM.Swap.OutGap == 0.03 and UM.Swap.OutTime == 0.1, "onglets : sortie 0,03 entre deux, 0,1 s (ui_feel_proto l. 42)")
local CP = P.ChoicePop or {}
check(CP.From == 1.25 and CP.Time == 0.25 and CP.Style == "EasingStyle.Back" and CP.Direction == "EasingDirection.Out",
	"ChoiceLabel 1,25 → 1 en 0,25 s Back Out (ui_feel_proto l. 412-413)")
-- 2. maquette ui_reglages_interrupteur_curseurs_preview.luau l. 183-184, 189
check(P.KnobGrab == 1.35, "rond tenu × 1,35 (maquette du 22/11 l. 183)")
check(P.Halo == "Halo", "Knob.Halo (maquette du 22/11 l. 109, 184)")
-- 3. gain_proto.luau l. 24 (PlusHold = 1,6), l. 87
check(UM.CounterPop.Hold == 1.6 and UM.CounterPop.Time == 0.22, "CounterPop : pop 0,22 s, tenue 1,6 s (gain_proto l. 24)")
-- 4. pawnshop_preview.luau l. 111-117, 121, 133
local CH = P.Choices or {}
check(CH.Start == 0.08 and CH.Gap == 0.035 and CH.Time == 0.14 and CH.Style == "EasingStyle.Back" and CH.Direction == "EasingDirection.Out",
	"choix du receleur : 0,08 + (i − 1) × 0,035 s, 0 → 1 en 0,14 s Back (pawnshop_preview l. 114-116)")
check(type(CH.Main) == "table" and table.concat(CH.Main, ",") == "SellHeld,SellAll,Leave", "choix : SellHeld, SellAll, Leave (pawnshop_preview l. 121)")
check(type(CH.Confirm) == "table" and table.concat(CH.Confirm, ",") == "Deal,NoDeal", "confirmation : Deal, NoDeal (pawnshop_preview l. 133)")
-- 5. f2r_apercu_animations.luau l. 29, 100
check(UM.AttrFx.Wiggle.Angle == 12 and UM.AttrFx.Wiggle.Time == 0.8, "Wiggle : 12°, 0,8 s (f2r_apercu_animations l. 29)")
check(P.WiggleShakes == 3, "Wiggle : 3 allers-retours (f2r_apercu_animations l. 29)")
-- 6. feel2_proto.luau l. 692-702
local OF = P.Offline or {}
check(type(OF.Items) == "table" and table.concat(OF.Items, ",") == "EarnedLabel,CashIcon,Amount,ClaimButton,DoubleButton",
	"UI_Offline : EarnedLabel, CashIcon, Amount, ClaimButton, DoubleButton (feel2_proto l. 692)")
check(OF.Start == 0.08 and OF.Gap == 0.045 and OF.Time == 0.16 and OF.Style == "EasingStyle.Back" and OF.Direction == "EasingDirection.Out",
	"UI_Offline : 0,08 + i × 0,045 s, 0 → 1 en 0,16 s Back (feel2_proto l. 696-697)")
check(OF.Sway == "CashIcon" and OF.SwayCenter == -4 and OF.SwayAngle == 3 and OF.SwaySpeed == 2.2,
	"CashIcon : −4 + sin(t × 2,2) × 3 (feel2_proto l. 701)")
-- 7. inventory_proto.luau l. 31
local IV = P.InventoryIcon or {}
check(IV.Screen == "UI_Inventory" and IV.IconScale == 1.1 and IV.Tilt == -5 and IV.ShiftX == 0.02 and IV.ShiftY == -0.015,
	"UI_Inventory : Icon × 1,1, −5°, (0,02 ; −0,015) (inventory_proto l. 31)")
check(UM.HoverCard.Time == 0.1 and UM.HoverCard.Style == "EasingStyle.Back" and UM.HoverCard.BackTime == 0.12,
	"survol : 0,1 s Back, retour 0,12 s (inventory_proto l. 31), inchangé")
check(UM.HoverCard.IconScale == 1.12 and UM.HoverCard.Tilt == -6 and UM.HoverCard.ShiftY == -0.03,
	"survol des autres cartes inchangé : × 1,12, −6°, −0,03 (question à Clément, pas dans ce lot)")
-- 8. feel2_proto.luau l. 62, 868-871, 916
local RS = P.RunSettle or {}
check(UM.RunBanner.Peak == 1.18 and UM.RunBanner.InTime == 0.18 and UM.RunBanner.SettleTime == 0.12 and UM.RunBanner.Tilt == 1.5,
	"RUN! : 0 → 1,18 en 0,18 s, 0,12 s, ± 1,5° (feel2_proto l. 869-871, 916)")
check(RS.Time == 0.12 and RS.Style == "EasingStyle.Quad" and RS.Direction == "EasingDirection.Out",
	"RUN! : retour à 1 en 0,12 s Quad Out (feel2_proto l. 871 ; courbe par défaut l. 62)")
check(P.RunTiltSpeed == 14, "RUN! : inclinaison à sin(t × 14) (feel2_proto l. 916)")

---------------------------------------------------------------- mondes : interrupteur en vigueur et calculs allumés / coupés
local function sub(name, from, to)
	return { "\n\t" .. name .. " = " .. from .. ",", "\n\t" .. name .. " = " .. to .. "," }
end
local MONDES = {
	-- Alignement du 17/12 tard (copie d'avant : .avant-alignement) : ProtoFidelityUi = true dans le dépôt ; la PROD du fichier est allumée,
	-- les mondes coupés remettent eux-mêmes l'interrupteur à false, et …Dev seul n'allume que le jeu DEV.
	{ tag = "PROD (fichier)", game = PROD_GAME, subs = nil, on = true },
	{ tag = "PROD, ProtoFidelityUi coupé (…Dev seul)", game = PROD_GAME, subs = { sub("ProtoFidelityUi", "true", "false") }, on = false },
	{ tag = "DEV, ProtoFidelityUi coupé (…Dev seul)", game = DEV_GAME, subs = { sub("ProtoFidelityUi", "true", "false") }, on = true },
	{ tag = "DEV (fichier)", game = DEV_GAME, subs = nil, on = true },
	{ tag = "TEST (fichier)", game = TEST_GAME, subs = nil, on = true },
	{ tag = "DEV, ProtoFidelityUi et ProtoFidelityUiDev coupés", game = DEV_GAME, subs = { sub("ProtoFidelityUi", "true", "false"), sub("ProtoFidelityUiDev", "true", "false") }, on = false },
	{ tag = "PROD, ProtoFidelityUi allumé seul (…Dev coupé)", game = PROD_GAME, subs = { sub("ProtoFidelityUiDev", "true", "false") }, on = true },
}
for _, M in MONDES do
	local W = world(M.game, M.subs)
	local tag = M.tag .. (if M.on then ", allumé" else ", coupé")
	-- Motion.ProtoFidelity() = LiveFeatures.On("ProtoFidelityUi") (texte de Motion vérifié plus bas).
	check(W.LiveFeatures.On("ProtoFidelityUi") == M.on, `{tag} : LiveFeatures.On("ProtoFidelityUi") = {tostring(M.on)}`)
	local PF = W.UiMotion.ProtoFidelity
	if PF == nil then
		check(false, `{tag} : UiMotion.ProtoFidelity absent`)
		continue
	end
	local on = W.LiveFeatures.On("ProtoFidelityUi") == true
	-- 1. Onglets : 3 cartes, 8 au plus, 0,03 s, 0,1 s. Prototype : 3 × 0,03 + 0,1 = 0,19 s ; avant : 2 × 0,03 + 0,1 = 0,16 s.
	check(near(PF.SwapWait(on, 3, 8, 0.03, 0.1), if M.on then 0.19 else 0.16), `{tag} : onglet, 3 cartes, page changée à {if M.on then "0,19" else "0,16"} s`)
	check(near(PF.SwapWait(on, 20, 8, 0.03, 0.1), if M.on then 0.34 else 0.31), `{tag} : onglet, 20 cartes (8 comptées), {if M.on then "0,34" else "0,31"} s`)
	-- 3. CounterPop : prototype 1,6 s après l'apparition ; avant 0,22 + 1,6.
	check(near(PF.CounterPopDelay(on, 0.22, 1.6), if M.on then 1.6 else 1.82), `{tag} : CounterPop effacé à {if M.on then "1,6" else "1,82"} s`)
	-- 5. Wiggle (12°, 0,8 s) : prototype 12 × (1 − k) × sin(6πk) ; avant 12 × sin(2π t / 0,8).
	local w1, w2, w3 = PF.WiggleAngle(on, 0.2, 12, 0.8, 3), PF.WiggleAngle(on, 0.1, 12, 0.8, 3), PF.WiggleAngle(on, 0.6, 12, 0.8, 3)
	if M.on then
		check(near(w1, -9), `{tag} : Wiggle à 0,2 s = −9° (amorti, 3 allers-retours) (vu {w1})`)
		check(near(w2, 7.42462), `{tag} : Wiggle à 0,1 s = 7,4246° (vu {w2})`)
		check(near(w3, 3), `{tag} : Wiggle à 0,6 s = 3° (vu {w3})`)
	else
		check(near(w1, 12), `{tag} : Wiggle à 0,2 s = 12°, comme avant (vu {w1})`)
		check(near(w2, 8.48528), `{tag} : Wiggle à 0,1 s = 8,4853°, comme avant (vu {w2})`)
		check(near(w3, -12), `{tag} : Wiggle à 0,6 s = −12°, comme avant (vu {w3})`)
	end
end

---------------------------------------------------------------- câblage dans le texte des contrôleurs
local function has(path, needle, what)
	local src = SOURCES[path]
	check(src ~= nil and string.find(src, needle, 1, true) ~= nil, `câblage : {what} ({path})`)
end
local function hasNot(path, needle, what)
	local src = SOURCES[path]
	check(src ~= nil and string.find(src, needle, 1, true) == nil, `câblage : {what} ({path})`)
end
local MOTION = "client/Controllers/UI/Motion.luau"
has(MOTION, "function Motion.ProtoFidelity(): boolean", "Motion.ProtoFidelity existe")
has(MOTION, "return (require(module :: any) :: any).On(\"ProtoFidelityUi\")", "Motion.ProtoFidelity lit LiveFeatures.On(\"ProtoFidelityUi\")")
has(MOTION, "UiMotion.ProtoFidelity.SwapWait(Motion.ProtoFidelity(), #outs, STAGGER.Max, gap, UiMotion.Swap.OutTime)", "1 : Swap attend SwapWait")
has(MOTION, "if card:FindFirstAncestor(inventory.Screen) ~= nil and Motion.ProtoFidelity() then", "7 : Icon du prototype dans UI_Inventory, allumé seulement")
has(MOTION, "Scale = if pop then UiMotion.HoverPop.IconScale else iconSpec.IconScale", "7 : échelle de l'Icon")
has(MOTION, "Rotation = state.baseRotation + iconSpec.Tilt", "7 : inclinaison de l'Icon")
has(MOTION, "basePosition + UDim2.fromScale(iconSpec.ShiftX, iconSpec.ShiftY)", "7 : décalage de l'Icon")

local INV = "client/Controllers/InventoryController.luau"
has(INV, "if Motion.ProtoFidelity() then\n\t\t\t\t\t-- Audit copie conforme 15/12 : les cartes sortent, la section change, les nouvelles entrent (ui_feel_proto).\n\t\t\t\t\tMotion.Swap(current.gui, function()", "1 : onglet de l'inventaire par Motion.Swap, allumé")
has(INV, "\t\t\t\telse\n\t\t\t\t\tselectTab(current, tabName)\n\t\t\t\tend", "1 : coupé, selectTab tout de suite")
local REW = "client/Controllers/RewardsController.luau"
has(REW, "if tab == wanted or not Motion.ProtoFidelity() then\n\t\tselectTab(current, wanted)\n\t\treturn\n\tend\n\tMotion.Swap(current.gui, function()", "1 : onglet des récompenses par Motion.Swap, allumé")
for _, t in { "Daily", "Playtime", "Gift" } do
	has(REW, `clickTab(current, "{t}")`, `1 : onglet {t} cliqué → clickTab`)
end
local UPG = "client/Controllers/UpgradesListController.luau"
has(UPG, "if tab ~= name and Motion.ProtoFidelity() then\n\t\t\t\t\t\t\tMotion.Swap(current.gui, function()", "1 : onglet des améliorations par Motion.Swap, allumé")

local SET = "client/Controllers/SettingsController.luau"
has(SET, "knobTo(slider, if proto then PROTO.KnobGrab else KNOB.To, GRAB_INFO)", "2 : rond tenu × KnobGrab allumé, × KnobGrab.To coupé")
has(SET, "if proto and halo then\n\t\thalo.Visible = true", "2 : Knob.Halo montré, allumé seulement")
has(SET, "\t\tshownHalo = nil\n\t\thalo.Visible = false", "2 : Knob.Halo recaché au lâcher")
has(SET, "if protoDrag then\n\t\tprotoDrag = false\n\t\tplayClick(nil)", "1-2 : clic au lâcher, glisser commencé allumé")
has(SET, "if isSliderPart(button) and Motion.ProtoFidelity() then\n\t\t\treturn", "1-2 : pas de 2e clic de bouton sur Knob ou Track, allumé")
has(SET, "Motion.Pop(label :: GuiObject, pop.From, TweenInfo.new(pop.Time, pop.Style, pop.Direction))", "1 : pop de ChoiceLabel")
has(SET, "if label and label:IsA(\"GuiObject\") and Motion.ProtoFidelity() then", "1 : pop de ChoiceLabel allumé seulement")

local GAIN = "client/Controllers/GainController.luau"
has(GAIN, "task.delay(UiMotion.ProtoFidelity.CounterPopDelay(Motion.ProtoFidelity(), POP.Time, POP.Hold), function()", "3 : CounterPop effacé après CounterPopDelay")
hasNot(GAIN, "task.delay(POP.Time + POP.Hold", "3 : plus d'attente en dur")

local PAWN = "client/Controllers/PawnShopController.luau"
has(PAWN, "if poppedConfirm ~= confirmShown then\n\t\tpoppedConfirm = confirmShown\n\t\tif Motion.ProtoFidelity() then\n\t\t\tpopChoices(current)", "4 : choix un par un à chaque changement d'affichage, allumé")
has(PAWN, "local delay = spec.Start + rank * spec.Gap", "4 : 0,08 + (i − 1) × 0,035")
has(PAWN, "Motion.Pop(choice.button, 0, TweenInfo.new(spec.Time, spec.Style, spec.Direction, 0, false, delay))", "4 : chaque choix 0 → 1")
has(PAWN, "poppedConfirm = nil -- audit copie conforme 15/12 : les choix entrent un par un à l'ouverture aussi", "4 : aussi à l'ouverture")

local FX = "client/Controllers/UI/UiAttrFx.luau"
has(FX, "+ PROTO.WiggleAngle(protoOn == true, phase, WIGGLE.Angle, WIGGLE.Time, PROTO.WiggleShakes)", "5 : Wiggle par WiggleAngle")
has(FX, "if protoOn == nil then\n\t\t\t\tprotoOn = Motion.ProtoFidelity()", "5 : interrupteur lu une fois par image, pendant un balancement")
hasNot(FX, "object.Rotation = entry.rest + WIGGLE.Angle * math.sin(2 * math.pi * phase / WIGGLE.Time)", "5 : plus de sinus en dur")

local OFF = "client/Controllers/OfflineController.luau"
has(OFF, "\tMotion.Open(current.gui)\n\tif Motion.ProtoFidelity() then\n\t\tprotoOpen(current)", "6 : cascade et balancement à l'ouverture, allumé seulement")
has(OFF, "OFFLINE_FX.Start + index * OFFLINE_FX.Gap", "6 : 0,08 + i × 0,045 (i de 1 à 5)")
has(OFF, "Motion.Pop(item :: GuiObject, 0, info)", "6 : chaque élément 0 → 1")
has(OFF, "sway = RunService.RenderStepped:Connect(function()\n\t\t\ticon.Rotation = OFFLINE_FX.SwayCenter + math.sin(os.clock() * OFFLINE_FX.SwaySpeed) * OFFLINE_FX.SwayAngle", "6 : CashIcon à chaque image")
has(OFF, "Motion.Close(current.gui, stopSway)", "6 : balancement arrêté à la fin de la fermeture")
has(OFF, "\t\ticon.Rotation = swayRest", "6 : rotation de Clément remise")

local FEEL = "client/Controllers/UiFeelController.luau"
has(FEEL, "TweenService:Create(scale, if proto then PROTO_SETTLE_INFO else BANNER_SETTLE_INFO, { Scale = 1 })", "8 : retour de RUN! en Quad Out allumé, Back coupé")
has(FEEL, "local tilt = if state.proto then math.sin(elapsed * UiMotion.ProtoFidelity.RunTiltSpeed) else math.sin(phase)", "8 : inclinaison à sin(t × 14) allumé, rythme des bords coupé")
has(FEEL, "state.object.Rotation = state.rotation + BANNER.Tilt * tilt", "8 : ± 1,5°")

print(`{checks} vérification(s), {fails} échec(s)`)

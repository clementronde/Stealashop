---------------------------------------------------------------- banc fidelitef (lot F du chantier de fidélité, 16/12)
-- MODE : "prod" (jeu PROD, interrupteurs par défaut), "dev" (jeu DEV, par défaut), "devoff" (jeu DEV, …Dev coupés par sed).
-- ON : les deux interrupteurs sont allumés. Faux Roblox du banc a50 (tweens simulés, ext-a290) ; vrais Motion,
-- HudMenuController, AlertBadge et LiveFeatures. Attentes en littéraux (battement de Clément L-127 : 1 → 1,15 → 1 en 0,8 s ;
-- survol Config/UiMotion : Hover.To 1,06, HoverPop.To 1,1, appui 0,95 ; HoverFit.Inset 2), jamais recalculées avec la
-- formule testée. Les valeurs ne sont pas celles du lot : le lot n'en écrit aucune.
local ON = MODE == "dev"
local UD2 = {}
local function ud2(xs, xo, ys, yo)
	return setmetatable({ X = { Scale = xs or 0, Offset = xo or 0 }, Y = { Scale = ys or 0, Offset = yo or 0 } }, UD2)
end
UD2.__add = function(a, b)
	return ud2(a.X.Scale + b.X.Scale, a.X.Offset + b.X.Offset, a.Y.Scale + b.Y.Scale, a.Y.Offset + b.Y.Offset)
end
UD2.__eq = function(a, b)
	return a.X.Scale == b.X.Scale and a.X.Offset == b.X.Offset and a.Y.Scale == b.Y.Scale and a.Y.Offset == b.Y.Offset
end
UDim2.new = ud2
UDim2.fromScale = function(x, y)
	return ud2(x, 0, y, 0)
end
UDim2.fromOffset = function(x, y)
	return ud2(0, x, 0, y)
end
USE_UIS290 = true
ROBLOX_STRICT = false
-- Tween simulé de Position (UDim2) : le faux TweenService d'a50 ne prend que des nombres ; ici la Position est posée
-- au bout de Time s (task.delay du faux Roblox), sauf si le tween a été annulé ou remplacé.
do
	local realCreate = TweenServiceStub.Create
	TweenServiceStub.Create = function(self, inst, info, goals)
		if goals.Position == nil then
			return realCreate(self, inst, info, goals)
		end
		local tween = { Completed = newSignal(), _cancelled = false }
		function tween:Play()
			taskLib.delay(info.Time, function()
				if not self._cancelled then
					inst.Position = goals.Position
					self.Completed:Fire("Completed")
				end
			end)
		end
		function tween:Cancel()
			self._cancelled = true
		end
		return tween
	end
end

local playerGui = P1.PlayerGui
local client = StarterPlayerScripts.Client
local ctrl = folder(client, "ControllersF")
local ui = folder(ctrl, "UI")
local motionModule = moduleScript(ui, "Motion", "client/Controllers/UI/Motion.luau")
moduleScript(ui, "Appear", "client/Controllers/UI/Appear.luau")
local hudModule = moduleScript(ctrl, "HudMenuController", "client/Controllers/HudMenuController.luau")
Random = Random or {
	new = function()
		return {
			NextNumber = function(_self, lo, hi)
				return ((lo or 0) + (hi or 1)) / 2
			end,
			NextInteger = function(_self, lo, _hi)
				return lo
			end,
		}
	end,
}
local Motion = requireModule(motionModule, "client")
Motion.SetSoundPlayer(function()
	return true
end)
USE_UIS290 = true
ROBLOX_STRICT = false
local function scaleOf(object)
	for _, child in object:GetChildren() do
		if child:IsA("UIScale") then
			return child
		end
	end
	return nil
end
local function scaleCount(object)
	local n = 0
	for _, child in object:GetChildren() do
		if child:IsA("UIScale") then
			n += 1
		end
	end
	return n
end
local function sv(object)
	local s = scaleOf(object)
	return if s then s.Scale else 1
end
local function fmt(v)
	return string.format("%.3f", v)
end
local function pointer(x, y)
	UIS290.InputChanged:Fire(input290("MouseMovement", x, y), false)
end

---------------------------------------------------------------- F-067 : un seul propriétaire de l'échelle du SpeedBoostButton
print("-- F-067 : SpeedBoostButton qui bat sur le tapis")
do
	local gui = new("ScreenGui", { Name = "UI_HUD", Enabled = true })
	local rail = new("Frame", { Name = "RightRail", AbsolutePosition = Vector2.new(0, 0), AbsoluteSize = Vector2.new(1000, 600) }, gui)
	local b = new("TextButton", { Name = "SpeedBoostButton", Visible = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 500, 0, 300), Size = UDim2.new(0, 160, 0, 60) }, rail)
	local price = new("Frame", { Name = "Price" }, b)
	new("TextLabel", { Name = "Amount", Text = "" }, price)
	base290(b, 420, 270, 160, 60)
	Motion.Button(b)
	P1:SetAttribute("PassKnownDoubleSpeed", true)
	P1:SetAttribute("TrainingMachine", "Treadmill")
	Players.LocalPlayer = P1
	gui.Parent = playerGui
	local hud = requireModule(hudModule, "client")
	hud.Start()
	hud.Refresh()
	step(0.01)
	if MODE == "prod" then
		check(scaleCount(b) == 0 and b:FindFirstChild("PulseClock") == nil, "P0 PROD : le bouton ne bat pas (TreadmillSpeedOffer coupé), aucun UIScale")
	elseif ON then
		check(b.Visible == true, "A0 allumé sur le tapis : SpeedBoostButton montré")
		-- A1, A2 : une période complète : un seul UIScale, jamais un Pulse dans le bouton, entre 1 et 1,15.
		local single, noPulseChild, lo, hi = true, true, math.huge, -math.huge
		for _ = 1, 80 do
			step(0.01)
			render290(b)
			single = single and scaleCount(b) <= 1
			noPulseChild = noPulseChild and b:FindFirstChild("Pulse") == nil
			lo, hi = math.min(lo, sv(b)), math.max(hi, sv(b))
		end
		check(single and noPulseChild, "A1 allumé : un seul UIScale actif sur le bouton pendant le battement, aucun Pulse dans le bouton")
		check(hi > 1.149 and hi < 1.1501 and lo > 0.9999, `A2 battement de Clément gardé : 1 → 1,15 → 1 ({fmt(lo)} à {fmt(hi)})`)
		-- A3 : survol pendant le battement : × 1,06 et il y reste.
		pointer(500, 300 + 36)
		b.MouseEnter:Fire()
		local steady, worst = true, 0
		for i = 1, 100 do
			step(0.01)
			render290(b)
			if i >= 30 then
				steady = steady and near(sv(b), 1.06, 1e-3)
			end
		end
		check(steady, `A3 survol rendu pendant le battement : × 1,06 tenu pendant 0,7 s ({fmt(sv(b))})`)
		check(scaleCount(b) == 1, "A3b un seul UIScale pendant le survol")
		-- A4 : appui : × 0,95 ; relâché : retour au survol.
		b.MouseButton1Down:Fire()
		step(0.2)
		render290(b)
		check(near(sv(b), 0.95, 1e-3), `A4 appui pendant le battement : × 0,95 ({fmt(sv(b))})`)
		b.MouseButton1Up:Fire()
		step(0.3)
		render290(b)
		check(near(sv(b), 1.06, 1e-3), `A4b relâché, souris restée dessus : × 1,06 ({fmt(sv(b))})`)
		-- A5 : la souris sort : le bouton revient, puis le battement reprend.
		pointer(-50, -50)
		b.MouseLeave:Fire()
		step(0.5)
		lo, hi = math.huge, -math.huge
		for _ = 1, 80 do
			step(0.01)
			render290(b)
			lo, hi = math.min(lo, sv(b)), math.max(hi, sv(b))
		end
		check(hi > 1.149 and lo < 1.01 and scaleCount(b) == 1, `A5 souris sortie : le battement reprend ({fmt(lo)} à {fmt(hi)}), un seul UIScale`)
		-- A6 : fin du tapis : bouton caché, plus de UIScale, plus d'horloge.
		P1:SetAttribute("TrainingMachine", nil)
		hud.Refresh()
		step(0.5)
		check(b.Visible == false and scaleCount(b) == 0 and b:FindFirstChild("PulseClock") == nil, "A6 quitte le tapis : caché, aucun UIScale, aucune horloge")
		-- A7 : retour sur le tapis : il rebat.
		P1:SetAttribute("TrainingMachine", "Treadmill")
		hud.Refresh()
		hi = -math.huge
		for _ = 1, 80 do
			step(0.01)
			hi = math.max(hi, sv(b))
		end
		check(b.Visible == true and hi > 1.149, "A7 retour sur le tapis : il rebat")
	else
		-- Coupé (devoff) : exactement comme avant : un UIScale Pulse dans le bouton, le survol de Motion refusé.
		check(b.Visible == true and b:FindFirstChild("Pulse") ~= nil and b:FindFirstChild("PulseClock") == nil, "C1 coupé : UIScale Pulse dans le bouton, pas d'horloge (comme avant)")
		local hi = -math.huge
		for _ = 1, 80 do
			step(0.01)
			hi = math.max(hi, b:FindFirstChild("Pulse").Scale)
		end
		check(hi > 1.149 and hi < 1.1501, `C2 coupé : le battement de l'ancien code ({fmt(hi)})`)
		pointer(500, 300 + 36)
		b.MouseEnter:Fire()
		step(0.3)
		check(b:FindFirstChild("HoverScale") == nil, "C3 coupé : le survol de Motion est refusé pendant le battement (le défaut F-067, gardé tel quel)")
		pointer(-50, -50)
		b.MouseLeave:Fire()
	end
end

---------------------------------------------------------------- F-052 : fitLimit sans la marge TouchPad
print("-- F-052 : survol d'un bouton de carte à marge TouchPad")
do
	ISA.UIPadding = ISA.UIPadding or { "UIComponent" }
	PROPS.UIPadding = PROPS.UIPadding or { PaddingLeft = 0, PaddingRight = 0, PaddingTop = 0, PaddingBottom = 0 }
	local g = new("ScreenGui", { Name = "UI_F052", Enabled = true })
	g.Parent = playerGui
	local list = new("ScrollingFrame", { Name = "List", AbsolutePosition = Vector2.new(0, 0), AbsoluteSize = Vector2.new(600, 400) }, g)
	-- Carte : x 135 à 265 (130 px), y 100 à 200. Pivot des boutons : (200, 150).
	local card = new("Frame", { Name = "Card", BackgroundTransparency = 0, AbsolutePosition = Vector2.new(135, 100), AbsoluteSize = Vector2.new(130, 100) }, list)
	local function button(name, x, y, w, h, pad)
		local b = new("TextButton", { Name = name, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 200, 0, 150), Size = UDim2.new(0, w, 0, h) }, card)
		b:SetAttribute("Hover", "Pop")
		if pad then
			local p = new("UIPadding", { Name = "TouchPad" }, b)
			p.PaddingLeft = { Scale = 0, Offset = pad }
			p.PaddingRight = { Scale = 0, Offset = pad }
			p.PaddingTop = { Scale = 0, Offset = pad }
			p.PaddingBottom = { Scale = 0, Offset = pad }
		end
		base290(b, x, y, w, h)
		Motion.Button(b)
		return b
	end
	local function hoverScale(b)
		pointer(200, 150 + 36)
		b.MouseEnter:Fire()
		step(0.4)
		render290(b)
		local s = sv(b)
		pointer(-50, -50)
		b.MouseLeave:Fire()
		step(0.6)
		return s
	end
	-- A : 120 × 40 avec marge de 10 px (bouton dessiné 100 × 20). B : le même bouton dessiné, sans marge. C : 120 × 40 sans marge.
	local a = button("ButtonA", 140, 130, 120, 40, 10)
	local sa = hoverScale(a)
	a:Destroy()
	local b = button("ButtonB", 150, 140, 100, 20, nil)
	local sb = hoverScale(b)
	b:Destroy()
	local c = button("ButtonC", 140, 130, 120, 40, nil)
	local sc = hoverScale(c)
	c:Destroy()
	check(near(sc, 1.05, 2e-3), `T0 bouton sans marge de 120 px dans une carte de 130 : × 1,05 au bord de la carte ({fmt(sc)}), comme avant`)
	check(near(sb, 1.1, 2e-3), `T1 bouton dessiné de 100 × 20 sans marge : × 1,1 ({fmt(sb)})`)
	if ON then
		check(near(sa, 1.1, 2e-3), `T2 allumé : fitLimit de A (120 × 40, marge 10) = celui de B : × 1,1 ({fmt(sa)})`)
	else
		check(near(sa, 1.05, 2e-3), `T3 coupé : fitLimit mesure le bouton avec sa marge, comme avant : × 1,05 ({fmt(sa)})`)
	end
end

summary()

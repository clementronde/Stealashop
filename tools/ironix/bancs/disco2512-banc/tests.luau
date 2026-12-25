-- Banc disco2512 : voir run.sh. Attentes en littéraux : fondu de 2 s, Brightness 3 le jour et 1,35 le soir (× 0,45), saturation de la
-- place 0,22, thème d'avant −0,45 × 0,8, lumière de la soirée +0,06 ; un relevé toutes les 0,1 s.
local fxFolder = ReplicatedStorage:FindFirstChild("Assets"):FindFirstChild("FX")
local fxDisco = make("Model", { Name = "FX_Event_Disco" }, fxFolder)
for name, value in { CcSaturationDelta = -0.45, Strength = 0.8, FadeTime = 2, CcTint = Color3.fromRGB(255, 178, 230) } do
	fxDisco:SetAttribute(name, value)
end
local fxMeteor = make("Model", { Name = "FX_Event_MeteorShower" }, fxFolder)
fxMeteor:SetAttribute("FadeTime", 2)
make("Highlight", { Name = "OutlineHighlight", Enabled = true }, fxFolder:FindFirstChild("Evenements"):FindFirstChild("ENV_Event_Meteor"))
moveTo(A, Vector3.new(190, 3, 0))
moveTo(B, Vector3.new(330, 3, 0))
flush()

do -- le faux Roblox n'a pas Workspace.AttributeChanged
	local signal = newSignal()
	rawget(Workspace, "_props").AttributeChanged = signal
	local set = Methods.SetAttribute
	Methods.SetAttribute = function(self, name, value)
		set(self, name, value)
		if self == Workspace then
			signal:Fire(name)
		end
	end
end
local cl = decorClient(A)
local L = cl.Lighting
local cc = make("ColorCorrectionEffect", { Name = "ColorCorrection", Saturation = 0.22, Contrast = 0, Brightness = 0, TintColor = Color3.new(1, 1, 1) }, L)
do
	local root = ServerStorage:FindFirstChild("BancDecor1")
	requireModule(moduleScript(root, "EventThemeController", "client/Controllers/EventThemeController.luau"), "decor1").Start()
end
local base = cl.look()
local DUSK = 1.37 -- la soirée tombée : 1,35, à un relevé de 0,1 s près (SkyController écrit la lumière à son propre battement)

-- Une lecture tous les 0,1 s pendant `seconds` : { t, scène dessinée, ciel du soir, Brightness, saturation }.
local function film(seconds)
	local list = {}
	for index = 1, math.round(seconds * 10) do
		cl.beat(0.1)
		table.insert(list, { t = index / 10, disco = #named("EventDecorDisco"), volcano = #named("EventDecorVolcano"), sky = L:FindFirstChild("SKY_Event_Disco") ~= nil, light = L.Brightness, sat = cc.Saturation })
	end
	return list
end
local function first(list, test)
	for _, shot in list do
		if test(shot) then
			return shot
		end
	end
	return nil
end
local function jump(list, from, before) -- plus grand saut de saturation d'un relevé au suivant, à partir de `from` s
	local worst, last = 0, before
	for _, shot in list do
		if last ~= nil and shot.t >= from then
			worst = math.max(worst, math.abs(shot.sat - last))
		end
		last = shot.sat
	end
	return worst
end
local function start(label, seconds)
	local before = cc.Saturation
	launch("Disco")
	local shots = film(seconds)
	local seen = first(shots, function(shot) return shot.disco > 0 end)
	check(seen ~= nil and seen.light < DUSK, `{label} : la scène n'arrive que la soirée tombée ({seen and seen.t} s, Brightness {seen and seen.light} pour 1,35)`)
	local night = first(shots, function(shot) return shot.light < DUSK end)
	check(seen ~= nil and night ~= nil and seen.t - night.t < 0.15, `{label} : elle arrive dès que la soirée est tombée ({night and night.t} s, {seen and seen.t} s)`)
	check(night ~= nil and night.t >= 1.95 and night.t <= 2.75, `{label} : soirée en 2 s, plus au plus 0,5 s d'attente du serveur ({night and night.t} s)`)
	local sky = first(shots, function(shot) return shot.sky end)
	check(sky ~= nil and sky.light < 2.2 and sky.light > 1.8, `{label} : le ciel change à mi-chemin (Brightness {sky and sky.light}, entre 3 et 1,35)`)
	check(jump(shots, 0.8, before) < 0.02, `{label} : aucun saut de saturation après 0,8 s (le plus grand : {jump(shots, 0.8, before)})`)
	check(jump(shots, 0, before) < 0.12, `{label} : et moins de 0,12 quand le décor arrive ({jump(shots, 0, before)} ; 0,21 avant, à 1 s)`)
	check(cc.Saturation > 0.265 and cc.Saturation <= 0.28 + 1e-9, `{label} : la lumière de la soirée, 0,28 au plus ({cc.Saturation})`)
	return shots
end
local function halt(label, seconds)
	local before = cc.Saturation
	THEME = nil
	Workspace:SetAttribute("AdminAbuseTheme", nil)
	Workspace:SetAttribute("AdminAbuseThemeEndsAt", nil)
	local shots = film(seconds)
	check(jump(shots, 0, before) < 0.01, `{label} : la couleur s'en va sans saut (le plus grand : {jump(shots, 0, before)})`)
	check(math.abs(cc.Saturation - 0.22) < 1e-9 and cl.sameLook(base) and cl.RealSky.Parent == L and not shots[#shots].sky, `{label} : lumière, couleur et ciel du jeu remis ({cc.Saturation})`)
	check(#named("EventDecorDisco") + #named("EventDecorVolcano") == 0 and cl.Decor.GetState().Errors == 0, `{label} : plus rien de dessiné, aucune erreur`)
end

section("DISCO, de jour : image par image")
cl.beat(2)
start("PC", 4)
if DEPART == "promenade" then
	halt("PC, STOP", 4)
	summary("banc disco2512 " .. DEPART)
	return
end
halt("PC, STOP", 4)

section("Fin à l'heure, puis relancé pendant que la soirée se lève")
do
	local at = launch("Disco")
	Workspace:SetAttribute("AdminAbuseThemeEndsAt", at + 6)
	film(5.5)
	local before = cc.Saturation
	local shots = film(1.6) -- la fin tombe dedans ; le serveur la voit à son tour
	THEME = nil
	check(jump(shots, 0, before) < 0.01, `fin à l'heure : pas de saut de couleur ({jump(shots, 0, before)})`)
	check(shots[#shots].disco == 0, "la scène est partie")
	-- La soirée se lève encore : la nouvelle scène attend qu'elle soit retombée.
	Workspace:SetAttribute("AdminAbuseTheme", nil)
	cl.beat(0.6)
	launch("Disco")
	local seen = first(film(4), function(shot) return shot.disco > 0 end)
	check(seen ~= nil and seen.light < DUSK, `relancé tout de suite : la scène attend encore la soirée ({seen and seen.t} s, {seen and seen.light})`)
	halt("relancé, STOP", 4)
end

section("METEOR SHOWER, puis DISCO sans pause ; téléphone")
do
	launch("MeteorShower")
	cl.beat(4)
	check(#named("EventDecorVolcano") == 1, "le volcan est dessiné")
	launch("Disco")
	local shots = film(4)
	local both = first(shots, function(shot) return shot.disco > 0 and shot.volcano > 0 end)
	local seen = first(shots, function(shot) return shot.disco > 0 end)
	check(both == nil and seen ~= nil and seen.light < DUSK and shots[#shots].volcano == 0, "le volcan part, la disco n'arrive que la soirée tombée, jamais les deux")
	halt("volcan puis disco, STOP", 4)
	cl.input.PreferredInput = Enum.PreferredInput.Touch
	launch("Disco")
	seen = first(film(4), function(shot) return shot.disco > 0 end)
	check(seen ~= nil and seen.light < DUSK, "téléphone : de même")
	halt("téléphone, STOP", 4)
	cl.input.PreferredInput = Enum.PreferredInput.KeyboardAndMouse
end

section("Météorite cassée : sans contour")
do
	local at = launch("MeteorShower")
	till(at + 17)
	local M = named("EventMeteor")[1]
	check(M ~= nil and M:FindFirstChild("OutlineHighlight", true) ~= nil, "posée : elle a son contour")
	local pos = M:GetPivot().Position
	moveTo(A, Vector3.new(pos.X, 3, pos.Z + 7), Vector3.new(0, 0, -1))
	equipCasse(A)
	for _ = 1, 60 do
		fireAs(A, "HitWindow", M:GetAttribute("WindowId"))
		advance(0.25)
	end
	check(M:GetAttribute("MeteorOpen") == true and M.Parent == Workspace, "cassée : elle reste ouverte autour de ses caisses")
	check(M:FindFirstChild("OutlineHighlight", true) == nil, "et n'a plus de contour (éteint, il serait rallumé chez le joueur)")
	stop()
end
summary("banc disco2512 " .. DEPART)

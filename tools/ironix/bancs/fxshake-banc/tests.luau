---------------------------------------------------------------- banc fxshake (Cantin 11/12)
-- Après setup.luau du banc a50, faux Roblox d'a290 (tweens simulés, UserInputService, render290). Le centre à l'écran
-- est calculé ici d'après Position, Size, AnchorPoint et UIScale (le faux Roblox ne dessine rien), image par image.
-- B boutons (Motion.Button, Hover = Pop, Press = Squash) d'AnchorPoint (0, 0), (0,5 ; 0,5) et (1, 1) ; E UIScale de
-- Clément ; L bouton rangé par un layout ; Q contrainte ; P carte Pop (Icon × 1,15) ; J carte Pop + IconHover Jump ;
-- N carte sans Pop (× 1,03) ; O réglage coupé.
-- UDim2 + UDim2 et == par valeur (UiAttrFx Jump, Motion.HoverCard, comme dans Roblox) : le faux Roblox d'a50 rend des
-- tables nues ; les UDim2 créés à partir d'ici en ont la métatable.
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
local ctrl = folder(client, "ControllersFx")
local ui = folder(ctrl, "UI")
local motionModule = moduleScript(ui, "Motion", "client/Controllers/UI/Motion.luau")
moduleScript(ui, "Appear", "client/Controllers/UI/Appear.luau")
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
local skill = folder(ctrl, "SkillTree")
local fxModule = moduleScript(skill, "Fx", "client/Controllers/SkillTree/Fx.luau")
local Motion = requireModule(motionModule, "client")
local Fx = requireModule(fxModule, "client")
Motion.SetSoundPlayer(function()
	return true
end)
local function scaleOf(object)
	for _, child in object:GetChildren() do
		if child:IsA("UIScale") then
			return child
		end
	end
	return nil
end
local function sv(object)
	local s = scaleOf(object)
	return if s then s.Scale else 1
end
local function fmt(v)
	return string.format("%.3f", v)
end
local W, H = 1000, 600
local gui = new("ScreenGui", { Name = "UI_T299", Enabled = true })
gui.Parent = playerGui
local holder = new("Frame", { Name = "Holder", BackgroundTransparency = 1, AbsolutePosition = Vector2.new(0, 0), AbsoluteSize = Vector2.new(W, H) }, gui)

-- Centre à l'écran d'un élément dans un parent de pw × ph px en (ox, oy) ; real : taille dessinée (contrainte).
local function center(o, pw, ph, ox, oy, real)
	local w = if real then real.X else o.Size.X.Scale * pw + o.Size.X.Offset
	local h = if real then real.Y else o.Size.Y.Scale * ph + o.Size.Y.Offset
	local x = ox + o.Position.X.Scale * pw + o.Position.X.Offset
	local y = oy + o.Position.Y.Scale * ph + o.Position.Y.Offset
	local s = sv(o)
	local a = o.AnchorPoint
	return x + (0.5 - a.X) * w * s, y + (0.5 - a.Y) * h * s
end
-- Joue `seconds` s par pas de 0,01 s ; rend l'écart maximal du centre (px) à (cx, cy), et les échelles min et max.
local function watch(o, seconds, at, cx, cy, real)
	local dev, lo, hi = 0, math.huge, -math.huge
	for _ = 1, math.max(1, math.ceil(seconds / 0.01)) do
		step(0.01)
		render290(o)
		local x, y = at(o, real)
		dev = math.max(dev, math.abs(x - cx), math.abs(y - cy))
		lo, hi = math.min(lo, sv(o)), math.max(hi, sv(o))
	end
	return dev, lo, hi
end
local function inHolder(o, real)
	return center(o, W, H, 0, 0, real)
end
local function sameRest(o, rest)
	return o.Position == rest.Position and o.AnchorPoint == rest.AnchorPoint and o.Size == rest.Size and scaleOf(o) == rest.scale and not Motion.IsCentered(o)
end
local function restOf(o)
	return { Position = o.Position, AnchorPoint = o.AnchorPoint, Size = o.Size, scale = scaleOf(o) }
end
local function pointer(x, y)
	UIS290.InputChanged:Fire(input290("MouseMovement", x, y), false)
end

print("-- Fx.shake : bouton du panneau (AnchorPoint 0,5 ; 0, comme NeedButton), 10 clics rapides")
local gui = new("ScreenGui", { Name = "UI_TFx", Enabled = true })
gui.Parent = playerGui
local W, H = 1000, 600
local holder = new("Frame", { Name = "Holder", BackgroundTransparency = 1, AbsolutePosition = Vector2.new(0, 0), AbsoluteSize = Vector2.new(W, H) }, gui)
local b = new("TextButton", { Name = "NeedButton", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.815, 0), Size = UDim2.new(0.88, 0, 0.13, 0) }, holder)
b:SetAttribute("Hover", "Pop")
b:SetAttribute("Press", "Squash")
local rest = { Position = b.Position, AnchorPoint = b.AnchorPoint, Size = b.Size }
local w, h = rest.Size.X.Scale * W, rest.Size.Y.Scale * H
local x0, y0 = rest.Position.X.Scale * W - 0.5 * w, rest.Position.Y.Scale * H
base290(b, x0, y0, w, h)
Motion.Button(b)
local cx, cy = x0 + w / 2, y0 + h / 2
pointer(cx, cy)
b.MouseEnter:Fire()
step(0.2)
check(Motion.IsCentered(b), "S0 survol : le bouton est recentré (cas du bug)")
for i = 1, 10 do
	Fx.shake(b)
	step(0.03)
end
-- La souris sort au milieu des secousses : le bouton reprend l'AnchorPoint de Clément, la secousse finit après.
pointer(-50, -50)
b.MouseLeave:Fire()
step(1.5)
check(b.Position == rest.Position, `S2 10 clics rapides : Position finale = origine exacte ({b.Position.X.Scale},{b.Position.X.Offset},{b.Position.Y.Scale},{b.Position.Y.Offset})`)
check(b.AnchorPoint == rest.AnchorPoint and b.Size == rest.Size and not Motion.IsCentered(b), "S3 AnchorPoint et Size = origine, plus recentré")
-- Une 2e série complète (le défaut accumulait : le clic suivant partait de la position décalée).
for round = 1, 3 do
	pointer(cx, cy)
	b.MouseEnter:Fire()
	step(0.15)
	for i = 1, 10 do
		Fx.shake(b)
		step(0.02)
	end
	pointer(-50, -50)
	b.MouseLeave:Fire()
	step(1.5)
end
check(b.Position == rest.Position and b.AnchorPoint == rest.AnchorPoint and b.Size == rest.Size, "S4 3 séries de 10 clics : toujours l'origine exacte")
-- Sans survol : secousse seule, retour exact.
for i = 1, 10 do
	Fx.shake(b)
	step(0.02)
end
step(1.5)
check(b.Position == rest.Position and Fx.basePosition(b) == rest.Position, "S5 sans survol : 10 secousses, origine exacte")
print("-- Survol : entrée par le haut ou par le bas (pointeur rapporté 36 px plus bas que le repère des tailles absolues)")
do
	local hb = new("TextButton", { Name = "HoverBtn", AnchorPoint = Vector2.new(0, 0), Position = UDim2.new(0, 100, 0, 300), Size = UDim2.new(0, 200, 0, 100) }, holder)
	hb:SetAttribute("Hover", "Pop")
	base290(hb, 100, 300, 200, 100)
	Motion.Button(hb)
	local function move(absY)
		pointer(200, absY + 36)
		step(0.05)
		render290(hb)
	end
	local function visit(name, enterY, path)
		pointer(200, enterY + 36)
		hb.MouseEnter:Fire()
		step(0.05)
		render290(hb)
		for _, y in path do
			move(y)
		end
		step(0.3)
		render290(hb)
		check(near(sv(hb), 1.1, 1e-3), `H {name} : le pop va au bout (× {fmt(sv(hb))}) et ne s'annule pas, souris restée dans la zone d'origine`)
		pointer(-50, -50)
		hb.MouseLeave:Fire()
		step(0.6)
		render290(hb)
		check(near(sv(hb), 1, 1e-3) or scaleOf(hb) == nil, `H {name} : sortie réelle, retour à 1`)
	end
	visit("entrée par le haut", 302, { 330, 360, 385, 395 })
	visit("entrée par le bas", 398, { 380, 340, 310 })
	visit("entrée par le haut, descente directe", 305, { 395 })
	visit("entrée par le bas, montée directe", 396, { 304 })
end
summary()

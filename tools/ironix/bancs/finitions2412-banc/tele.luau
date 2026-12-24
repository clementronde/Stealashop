---------------------------------------------------------------- finitions2412 : marges télé (L-980, 24/12), attentes en littéraux
local ON = FIN_PASS == "on"
if not ON then
	local F = "shared/Config/Features.luau"
	local text, n = string.gsub(SOURCES[F], "\n\tPadFixes2412Dev = true,", "\n\tPadFixes2412Dev = false,")
	assert(n == 1, "PadFixes2412Dev introuvable")
	SOURCES[F] = text
end
Vector2.zero = Vector2.new(0, 0)
-- Zones sûres de Roblox : l'écran entier, ou sous sa barre (`bar` px) pour CoreUISafeInsets.
function ZONE_SURE(W, bar, insets)
	local top = if insets == "ScreenInsets.CoreUISafeInsets" then 0 else -bar
	return { Min = Vector2.new(0, top), Max = Vector2.new(W.w, W.h - bar), Width = W.w, Height = W.h - bar - top }
end
-- Relevé de la place DEV (v2976) : écran, élément, Position, TvPosition posée par Clément.
local FIVE = {
	{ "UI_HUD", "LeftRail", UDim2.new(0.0204, 0, 0.4639, 0), UDim2.new(0.0204, 57, 0.4639, 0) },
	{ "UI_HUD", "RightRail", UDim2.new(0.935, 28, 0.5, 0), UDim2.new(0.935, 11, 0.5, 0) },
	{ "UI_Chase", "RunBanner", UDim2.new(0.5, 0, 0, 3), UDim2.new(0.5, 0, 0, 16) },
	{ "UI_ZoneBanner", "Banner", UDim2.new(0.5, 0, 0.003, 5), UDim2.new(0.5, 0, 0.003, 41) },
	{ "UI_EventBanner", "Banner", UDim2.new(0.985, 0, 0.78, 0), UDim2.new(0.985, -60, 0.78, 0) },
}
local function prepare(W)
	for _, row in FIVE do
		local screen = W.gui:FindFirstChild(row[1])
		if screen == nil then
			screen = Instance.new("ScreenGui")
			screen.Name, screen.Enabled = row[1], false
			screen.AbsoluteSize, screen.AbsolutePosition = Vector2.new(W.w, W.h), Vector2.new(0, 0)
			screen.Parent = W.gui
		end
		local object = screen:FindFirstChild(row[2])
		if object == nil then
			object = Instance.new("Frame")
			object.Name, object.Size = row[2], UDim2.new(0.2, 0, 0.2, 0)
			object.Parent = screen
		end
		object.Position = row[3]
		object:SetAttribute("TvPosition", row[4])
	end
	local announce = W.gui.UI_Announce
	announce.ScreenInsets = "ScreenInsets.CoreUISafeInsets"
	for name, y in { BigAnnounce = UDim2.new(0.155, 0, 0, 8), BoxCard = UDim2.new(0.5, 0, 0.4205, -34) } do
		local card = Instance.new("Frame")
		card.Name, card.Position, card.Size = name, y, UDim2.new(0.13, 0, 0.3, 0)
		card.Parent = announce
	end

	W.tv = W.require(W.tvModule)
	W.tv.Init()
end
local function world(size)
	local opts = table.clone(size)
	opts.start = prepare
	return newWorld(opts)
end
local function px(value) return math.round(value * 100) / 100 end
local function place(object) return tostring(object.Position) end
local function scenario(name, fn)
	local ok, err = pcall(fn)
	check(`{name} : jusqu'au bout`, ok, err)
end

scenario("les cinq TvPosition", function()
	local W = world({ w = 1920, h = 1080, console = true })
	for _, row in FIVE do
		local object = W.gui[row[1]][row[2]]
		check(`télé : {row[1]}.{row[2]} prend sa TvPosition`, object.Position == row[4], place(object))
		check(`télé : {row[1]}.{row[2]}, attribut retiré de la copie (jamais deux fois)`, object:GetAttribute("TvPosition") == nil)
	end
	-- La rangée des événements (vrai EventTop/Under) pousse l'entrée de zone dessous, puis la rend à sa place de télé.
	W.boost("Speed", 2, 300)
	advance(4)
	-- bas de la rangée : 54 + (44 + 8) × 1,6 = 137,2 ; 0,003 × 1080 = 3,24 : 137,2 - 3,24 = 133,96
	same("télé : l'entrée de zone sous la rangée", px(W.gui.UI_ZoneBanner.Banner.Position.Y.Offset), 133.96)
	W.boost("Speed", nil)
	advance(3)
	check("télé : rangée partie, l'entrée de zone revient à sa TvPosition", W.gui.UI_ZoneBanner.Banner.Position == FIVE[4][4], place(W.gui.UI_ZoneBanner.Banner))
	for _, size in { { w = 1920, h = 1080 }, { w = 844, h = 390, touch = true } } do
		W = world(size)
		for _, row in FIVE do
			local object = W.gui[row[1]][row[2]]
			check(`{size.w} × {size.h} : {row[1]}.{row[2]} ne bouge pas`, object.Position == row[3] and object:GetAttribute("TvPosition") ~= nil, place(object))
		end
	end
end)

scenario("UI_Announce", function()
	local W = world({ w = 1920, h = 1080, console = true })
	local announce = W.gui.UI_Announce
	same("télé sans barre de Roblox : Banner à 54 px", place(announce.Banner), if ON then "{0.5, 0, 0, 54}" else "{0.5, 0, 0, 4}")
	same("BigAnnounce à 54 px, à sa largeur", place(announce.BigAnnounce), if ON then "{0.155, 0, 0, 54}" else "{0.155, 0, 0, 8}")
	same("BoxCard : place de Clément (elle prend celle de Banner)", place(announce.BoxCard), "{0.5, 0, 0.4205, -34}")
	W.tv.Place(announce.Banner)
	same("deux passages : pas deux fois plus bas", place(announce.Banner), if ON then "{0.5, 0, 0, 54}" else "{0.5, 0, 0, 4}")
	W.boost("Speed", 2, 300)
	advance(4)
	same("sous la rangée des événements", px(announce.Banner.Position.Y.Offset), 137.2)
	W.boost("Speed", nil)
	advance(3)
	same("rangée partie : retour à la marge, pas au bord", place(announce.Banner), if ON then "{0.5, 0, 0, 54}" else "{0.5, 0, 0, 4}")
	W = world({ w = 1920, h = 1080, console = true, bar = 58 })
	same("télé avec la barre de Roblox (58 px) : 4 px dessous, déjà dans la marge", place(W.gui.UI_Announce.Banner), "{0.5, 0, 0, 4}")
	W = world({ w = 1920, h = 1080, console = true, bar = 30 })
	-- 54 px de l'écran entier = 24 px sous une barre de 30
	same("télé, barre de 30 px : ce qui manque seulement", place(W.gui.UI_Announce.Banner), if ON then "{0.5, 0, 0, 24}" else "{0.5, 0, 0, 4}")
	for _, size in { { w = 1920, h = 1080 }, { w = 844, h = 390, touch = true } } do
		W = world(size)
		check(`{size.w} × {size.h} : UI_Announce ne bouge pas`, place(W.gui.UI_Announce.Banner) == "{0.5, 0, 0, 4}" and place(W.gui.UI_Announce.BigAnnounce) == "{0.155, 0, 0, 8}")
	end
	-- Clément pose lui-même une TvPosition : elle gagne.
	local own = table.clone({ w = 1920, h = 1080, console = true })
	own.start = function(W2)
		W2.gui.UI_Announce.Banner:SetAttribute("TvPosition", UDim2.new(0.5, 0, 0, 80))
		prepare(W2)
	end
	W = newWorld(own)
	same("TvPosition de Clément sur Banner : la sienne", place(W.gui.UI_Announce.Banner), "{0.5, 0, 0, 80}")
end)

scenario("UI_EventTop", function()
	-- Haut de la rangée et de l'annonce, en px de l'écran entier : milieu moins la moitié de la hauteur (44 et 112 px à l'échelle 1).
	local function tops(size)
		local W = world(size)
		W.boost("Speed", 2, 300)
		advance(0.9)
		local panel = W.top().StartEvent
		check(`{size.w} × {size.h} : l'annonce est là`, panel.Visible)
		local announce = panel.Position.Y.Offset - 56 * panel.Pop.PopScale.Scale
		advance(3.5)
		local row = W.top().Row
		return W, px(row.Position.Y.Offset - 22 * row.DeviceScale.Scale), px(announce)
	end
	local W, row, announce = tops({ w = 1920, h = 1080, console = true })
	same("télé 1080 : rangée à 54 px", row, 54)
	same("télé 1080 : annonce à 54 px", announce, 54)
	W, row, announce = tops({ w = 3840, h = 2160, console = true })
	same("télé 2160 : rangée à la marge (108 px)", row, if ON then 108 else 54)
	same("télé 2160 : annonce à la marge", announce, if ON then 108 else 54)
	W, row, announce = tops({ w = 1920, h = 1080 })
	same("PC 1080 : 14 px, comme avant", `{row} {announce}`, "14 14")
	W, row, announce = tops({ w = 3840, h = 2160 })
	same("PC 2160 : 14 px, comme avant", `{row} {announce}`, "14 14")
	W, row, announce = tops({ w = 844, h = 390, touch = true })
	same("téléphone : 8 px, comme avant", `{row} {announce}`, "8 8")
end)
summary()

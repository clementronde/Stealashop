---------------------------------------------------------------- boutiquev38, passe v26 : relevé de la boutique d'aujourd'hui
-- Après l'ouverture (préambule de catalogue950), à chaque étape : toutes les pièces de l'écran, une ligne chacune.
local function side(u) return if u then string.format("%.4f,%d,%.4f,%d", u.X.Scale, u.X.Offset, u.Y.Scale, u.Y.Offset) else "-" end
local step = 0
local function snap(what)
	step += 1
	local lines = {}
	local function walk(inst, path)
		for _, child in inst:GetChildren() do
			local here = `{path}/{child.Name}`
			table.insert(lines, `{here} {child.ClassName} v={tostring(child.Visible)} o={tostring(child.LayoutOrder)} t={string.gsub(tostring(child.Text), "\n", "|")} i={tostring(child.Image)} p={side(child.Position)} s={side(child.Size)}`)
			walk(child, here)
		end
	end
	walk(V2, "")
	table.sort(lines)
	for _, line in lines do
		print(`SNAP {step} {line}`)
	end
	print(`SNAP {step} fenêtres {#MARKET.prompts} ({what})`)
end
local function settle()
	refresh()
	refresh()
end
settle()
snap("ouverte")
for _, key in { "DoubleCash", "DoubleSpeed", "ExtraStands", "AutoCollect", "FastOpen", "DoubleLuck", "Cash10", "Cash30", "Cash60", "Cash180", "Cash300", "Cash720", "Speed10", "Speed480", "Luck3", "SleepGuards", "CashX2", "SpeedX2", "Lock10" } do
	local c = card(key)
	if c then
		click(c:FindFirstChild("BuyButton", true))
		advance(0.2)
	end
	local last = MARKET.prompts[#MARKET.prompts]
	print(`SNAP {step} achat {key} {if c then "carte" else "absente"} {#MARKET.prompts} {if last then last.id else "-"}`)
end
P1:SetAttribute("PassDoubleCash", true)
P1:SetAttribute("PassAutoCollect", true)
P1:SetAttribute("SpeedPackGain", 7200)
settle()
snap("×2 Cash et Auto Collect possédés")
for _, key in { "CashTier4", "CashTier8", "CashTier16", "CashTier32", "CashTier64" } do
	P1:SetAttribute("Pass" .. key, true)
end
settle()
snap("×64 Cash possédé")

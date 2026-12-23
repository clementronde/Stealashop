---------------------------------------------------------------- UI_EventTop, relevé dans le DEV le 23/12 (noms, tailles, attributs)
local function el(class, name, props, kids)
	local n = Instance.new(class)
	n.Name = name
	for k, v in props or {} do
		n[k] = v
	end
	for _, kid in kids or {} do
		kid.Parent = n
	end
	return n
end
local function box(px, ox, py, oy, sx, w, sy, h, ax, ay)
	return { Position = UDim2.new(px, ox, py, oy), Size = UDim2.new(sx, w, sy, h), AnchorPoint = Vector2.new(ax, ay) }
end
local function frame(name, b, kids)
	return el("Frame", name, b, kids)
end
local function scale()
	return el("UIScale", "PopScale", { Scale = 1 })
end
local function grad(name, color)
	return el("UIGradient", name, { Color = color, Rotation = 90, Offset = 0, Transparency = 0 })
end
local function label(name, b, text, kids)
	local n = el("TextLabel", name, b, kids)
	n.Text = text
	grad("Look", "texte").Parent = n
	return n
end
local function image(name, b, kids)
	local n = el("ImageLabel", name, b, kids)
	n.Image, n.ImageRectOffset, n.ImageRectSize = "maquette", 0, 0
	return n
end
local mid = box(0.5, 0, 0.5, 0, 1, 0, 1, 0, 0.5, 0.5)
local function popFrame(edge, face, red, kids)
	local list = { scale(), frame("Border", mid), frame("Edge", mid), frame("Face", mid, { grad("Look", "neutre") }) }
	if red then
		table.insert(list, el("Frame", "RedEdge", { Visible = false }))
		table.insert(list, el("Frame", "RedFace", { Visible = false }))
	end
	for _, kid in kids do
		table.insert(list, kid)
	end
	return frame("Pop", mid, list)
end
local function hidden(n)
	n.Visible = false
	return n
end
local function card(name, width, red, kids)
	return hidden(frame(name, box(0, 0, 0, 0, 0, width, 0, 44, 0, 0), { popFrame(3, 6, red, kids) }))
end
local function layout(padding)
	return el("UIListLayout", "UIListLayout", { Padding = UDim.new(0, padding) })
end
local function panel(name, width, height, y, kids)
	return hidden(frame(name, box(0.5, 0, 0, y, 0, width, 0, height, 0.5, 0.5), { popFrame(4, 9, false, kids) }))
end
local function boosts(count, width, cardWidth)
	local kinds = {}
	for _, kind in if count <= 3 then { "SameTime", "OwnTime", "SameTimeLong", "OwnTimeLong" } else { "SameTime", "OwnTime" } do
		local kids = { image("Icon", mid), label("FactorLabel", mid, "×2"), label("BoostName", mid, "SPEED") }
		if string.sub(kind, 1, 3) == "Own" then
			table.insert(kids, label("EventTimer", mid, "5 MIN"))
		end
		local f = frame(kind, mid, kids)
		f.Visible = kind == "SameTime"
		table.insert(kinds, f)
	end
	local template = hidden(frame("Template", box(0, 0, 0, 0, 0, cardWidth, 0, 57, 0, 0), { popFrame(0, 3, false, kinds) }))
	if count == 5 then
		template:SetAttribute("WideWidth", 104)
	end
	local kids = {
		label("EventTitle", box(0.5, 0, 0, 24, 0, 178, 0, 30, 0.5, 0.5), "SERVER BOOST!", { scale() }),
		label("EventTimer", box(1, -47, 0, 24, 0, 66, 0, 19, 0.5, 0.5), "5 MIN", { scale() }),
		frame("BoostList", box(0.5, 0, 0, 72, 1, -12, 0, 57, 0.5, 0.5), { layout(4), template }),
	}
	if count == 2 then
		hidden(kids[1])
		table.insert(kids, label("EventTitleSide", box(0, 103, 0, 24, 0, 178, 0, 30, 0.5, 0.5), "SERVER BOOST!", { scale() }))
	end
	return panel("StartBoosts" .. count, width, 112, 64, kids)
end
local LOOKS = {
	Theme_Disco = { MutationTag = "DISCO ITEMS", Title = "DISCO", TitleWidth = 124, WidthFull = 312, WidthNoMutation = 216 },
	Theme_MeteorShower = { MutationTag = "LAVA ITEMS", Title = "METEOR SHOWER", TitleWidth = 254, WidthFull = 332, WidthNoMutation = 240 },
	Theme_Cloverfall = { Title = "CLOVERFALL", TitleWidth = 252, WidthFull = 206, WidthNoMutation = 206 },
	Theme_MoneyRain = { Title = "MONEY RAIN", TitleWidth = 254, WidthFull = 212, WidthNoMutation = 212 },
	Theme_SpeedStorm = { Title = "SPEED STORM", TitleWidth = 254, WidthFull = 216, WidthNoMutation = 216 },
	Boost_Speed = { Effect = "FASTER TREADMILL", Title = "SPEED", WidthFull = 254 },
	Boost_Luck = { Effect = "BETTER ITEMS", Title = "LUCK", WidthFull = 218 },
	Boost_Cash = { Effect = "MORE $/S", Title = "CASH", WidthFull = 218 },
	Boost_Glass = { Effect = "WINDOWS BREAK FASTER", LongName = 1, Title = "WEAK GLASS", WidthFull = 296 },
	Boost_Trucks = { Effect = "MORE TRUCKS", Title = "TRUCKS", WidthFull = 240 },
	Boost_SleepGuards = { Effect = "THEY WON'T CHASE YOU", Title = "GUARDS ASLEEP", WidthFull = 286 },
	Truck = { Title = "TRUCK", WidthFull = 226 },
	Van = { Title = "ARMORED VAN", WidthFull = 270 },
	Vault = { Title = "FORTUNE VAULT", WidthFull = 278 },
}
function buildScreen()
	local gui = el("ScreenGui", "UI_EventTop", { Enabled = false, ResetOnSpawn = false })
	for name, value in { MaxWidthPhone = 500, MaxWidthSmall = 420, ScaleFull = 1.6, ScaleLarge = 1.2, ScalePhone = 1, TopLarge = 14, TopPhone = 8, TopSmall = 6, TopTv = 54 } do
		gui:SetAttribute(name, value)
	end
	local function lineTemplate(w, h, kids)
		return hidden(frame("Template", box(0, 0, 0, 0, 0, w, 0, h, 0, 0), { frame("Pop", mid, kids) }))
	end
	local kids = {
		frame("Row", box(0.5, 0, 0, 30, 1, 0, 0, 44, 0.5, 0.5), { el("UIScale", "DeviceScale", { Scale = 1 }), layout(6) }),
		hidden(el("TextButton", "RowHit", box(0.5, 0, 0, 30, 0, 420, 0, 48, 0.5, 0.5))),
		card("CardFull", 312, true, {
			frame("Body", box(0.5, -49, 0.5, 0, 1, -98, 1, 0, 0.5, 0.5), {
				image("EventIcon", mid), label("EventTitle", mid, "DISCO"),
				frame("BoostList", mid, { layout(5), lineTemplate(42, 17, { scale(), image("Icon", mid), label("FactorLabel", mid, "×1.5") }) }),
				hidden(label("EffectText", mid, "FASTER TREADMILL")), label("EventTimer", mid, "4:32"),
			}),
			frame("Mutation", box(1, -51, 0.5, 0, 0, 95, 1, -7, 0.5, 0.5), { label("MutationTag", mid, "DISCO ITEMS"), label("MutationFactor", mid, "×3"), image("Icon", mid) }),
		}),
		card("CardShort", 94, true, { image("EventIcon", mid), label("FactorLabel", mid, "×2"), hidden(label("EventTitle", mid, "DISCO")), label("EventTimer", mid, "4:32") }),
		card("Tile", 44, true, { image("EventIcon", mid), label("EventTimer", mid, "4:32") }),
		card("CardMore", 44, false, { label("MoreLabel", mid, "+3") }),
		card("CardTarget", 278, true, {
			image("EventIcon", mid),
			frame("TitleRow", mid, { layout(7), label("EventTitle", mid, "TRUCK"), label("ZoneLabel", mid, "ZONE 3") }),
			label("EventTimer", mid, "2:14"),
			frame("HPBar", mid, { frame("Fill", box(0, 0, 0, 0, 0.61, 0, 1, 0, 0, 0)), label("HPText", mid, "18.3K / 30K") }),
		}),
		panel("StartEvent", 450, 112, 64, {
			image("EventIcon", mid, { scale() }), label("EventTitle", box(0, 177, 0, 30, 0, 130, 0, 53, 0.5, 0.5), "DISCO", { scale() }),
			label("EventTimer", mid, "6 MIN", { scale() }),
			frame("BoostList", mid, { layout(12), lineTemplate(142, 26, { scale(), image("Icon", mid), label("FactorLabel", mid, "×1.5") }) }),
			frame("MutationRow", mid, { scale(), label("EffectText", mid, "STOLEN ITEMS CAN TURN DISCO"), label("MutationFactor", mid, "×3"), image("Icon", mid) }),
		}),
		boosts(2, 308, 138), boosts(3, 450, 138), boosts(4, 450, 104), boosts(5, 488, 87),
		panel("Recap", 450, 90, 53, {
			image("EventIcon", mid, { scale() }), label("EventTitle", mid, "DISCO IS OVER! YOU GOT:", { scale() }),
			frame("CashGained", mid, { scale(), image("Icon", mid), label("AmountLabel", mid, "+$1.2M") }),
			frame("ItemsGained", mid, { scale(), image("Icon", mid), label("AmountLabel", mid, "2 DISCO") }),
		}),
		panel("LastSeconds", 186, 66, 41, { label("EventTitle", mid, "DISCO ENDS IN"), label("EventNumber", mid, "10", { scale() }) }),
	}
	local line = hidden(frame("Template", box(0, 0, 0, 0, 0, 276, 0, 36, 0, 0), {
		grad("Look", "vitesse"), image("Icon", mid), label("BoostName", mid, "×4 SPEED"), label("SourceText", mid, "×2 EVENT · ×2 AD"), label("EventTimer", mid, "0:24"),
	}))
	table.insert(kids, panel("ListPanel", 290, 212, 166, { frame("List", box(0.5, 0, 0.5, 0, 1, 0, 1, -12, 0.5, 0.5), { layout(4), line }) }))
	local looks = {}
	for name, attributes in LOOKS do
		local folder = el("Folder", name, {}, { grad("Face", "face:" .. name), grad("Title", "titre:" .. name), image("Icon", mid) })
		folder.Icon.Image = "icone:" .. name
		for key, value in attributes do
			folder:SetAttribute(key, value)
		end
		table.insert(looks, folder)
	end
	table.insert(kids, el("Folder", "Looks", {}, looks))
	for _, kid in kids do
		kid.Parent = gui
	end
	return gui
end

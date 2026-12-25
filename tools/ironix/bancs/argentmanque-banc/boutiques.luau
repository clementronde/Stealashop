-- Les deux petites boutiques de Clément (L-1039, relevé de la place DEV v3010 le 25/12), pour les bancs argentmanque, finitions2412 et
-- offresmoment. `create(class, props, parent)` : le fabricant d'objets du banc. Tailles : Packs<n> 1000 px, cadre des textes 400 px.
PACK_SHOP_KEYS = { Cash = { "Cash720", "Cash60", "Cash10" }, Speed = { "Speed480", "Speed60", "Speed10" } }
function buildPackShop(kind, create, parent)
	local gui = create("ScreenGui", { Name = `UI_{kind}Shop`, Enabled = false, ResetOnSpawn = false, DisplayOrder = 30 }, parent)
	local window = create("Frame", { Name = "Window", Size = UDim2.fromScale(1, 1) }, gui)
	local function text(name, sample, root, extra)
		local props = { Name = name, Text = sample }
		for key, value in extra or {} do props[key] = value end
		create("TextLabel", { Name = "F2R_Shadow_" .. name, Text = sample, Position = props.Position, Size = props.Size }, root)
		return create("TextLabel", props, root)
	end
	for count = 1, 3 do
		local packs = create("Frame", { Name = "Packs" .. count, Visible = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.5, 0.5), AbsoluteSize = Vector2.new(1000, 500) }, window)
		text("Title", "NOT ENOUGH", packs)
		local header = create("Frame", { Name = "Header", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.07) }, packs)
		create("ImageLabel", { Name = "TargetImage", Image = "" }, header)
		text("Need", "exemple", header, { AbsoluteSize = Vector2.new(400, 40), TextBounds = Vector2.new(300, 40) })
		text("TargetName", "exemple", header, { AbsoluteSize = Vector2.new(400, 40), TextBounds = Vector2.new(200, 40) })
		text("Enough", if count == 1 then "This pack is enough!" else "Every pack here is enough!", packs)
		for index = 1, count do
			local item = create("Frame", { Name = PACK_SHOP_KEYS[kind][index] }, packs)
			text("ItemName", "durée", item)
			text("Effect", "exemple", item)
			local buy = create("TextButton", { Name = "BuyButton", Text = "", Selectable = true, AbsolutePosition = Vector2.new(900 - 200 * index, 600), AbsoluteSize = Vector2.new(120, 50) }, item)
			local content = create("Frame", { Name = "Content", Size = UDim2.fromScale(1, 1), AbsoluteSize = Vector2.new(120, 50) }, buy)
			text("Price", "exemple", content, { FontFace = { Family = "Montserrat", Weight = { Name = "Heavy" } }, Position = UDim2.fromScale(0.45, 0.14), Size = UDim2.fromScale(0.48, 0.81) })
			create("ImageLabel", { Name = "RobuxIcon", Visible = true, Position = UDim2.fromScale(0.17, 0.1), Size = UDim2.fromScale(0.29, 0.77) }, content)
		end
		create("TextButton", { Name = "CloseButton", Text = "", Selectable = true, AbsolutePosition = Vector2.new(1100, 300), AbsoluteSize = Vector2.new(120, 50) }, packs)
	end
	return gui
end
-- Ce que montre l'écran : « Packs2 : Cash60 +$360K 1119, Cash720 … », ou « fermée ».
function packShopShown(gui)
	if not gui.Enabled then return "fermée" end
	local list = {}
	for _, packs in gui.Window:GetChildren() do
		if packs.Visible then
			local items = {}
			for _, item in packs:GetChildren() do
				local buy = item:FindFirstChild("BuyButton")
				if buy then
					for _, pair in { { item, "Effect" }, { buy.Content, "Price" } } do
						local shadow = pair[1]:FindFirstChild("F2R_Shadow_" .. pair[2]).Text
						if shadow ~= pair[1]:FindFirstChild(pair[2]).Text then return `ombre de {item.Name}.{pair[2]} : {shadow}` end
					end
					table.insert(items, `{item.Name} {item.Effect.Text} {buy.Content.Price.Text}`)
				end
			end
			table.sort(items)
			table.insert(list, `{packs.Name} : {table.concat(items, ", ")}`)
		end
	end
	return table.concat(list, " / ")
end
function packShopHeader(gui) -- « ce qui manque | pourquoi | image » de la disposition montrée
	for _, packs in gui.Window:GetChildren() do
		if packs.Visible then
			local h = packs.Header
			if h.Need.Text ~= h.F2R_Shadow_Need.Text or h.TargetName.Text ~= h.F2R_Shadow_TargetName.Text then return "ombre" end
			return `{h.Need.Text} | {h.TargetName.Text} | {h.TargetImage.Image}`
		end
	end
	return "rien"
end

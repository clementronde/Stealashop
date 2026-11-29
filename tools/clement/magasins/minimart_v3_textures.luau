--!nocheck
-- minimart_v3_textures.luau — textures variées du Mini Mart (29/11, retour de Clément : « tu mets toujours les mêmes briques »).
-- Tuiles locales du chef 3D (rbxasset://textures/StealAShopStuds/, calques : la couleur vient de la pièce ; rien n'est publié).
-- Sol en carrelage, plafond en dalles techniques, rayons en métal peint (dos en tôle perforée), frigos en inox brossé,
-- comptoir et cageots en bois stratifié, cartons ondulés avec ruban, un produit sur trois sous emballage générique
-- (adouci : les colis gardent seuls les couleurs vives). La brique reste pour les façades. À lancer après minimart_v3.luau.
local T = "rbxasset://textures/StealAShopStuds/"
local m = workspace._PROTO_MAGASINS.PROTO_MAG_MiniMart
local NF = Enum.NormalId
local ALL = { NF.Front, NF.Back, NF.Left, NF.Right, NF.Top, NF.Bottom }
local SIDES = { NF.Front, NF.Back, NF.Left, NF.Right }
local n = 0
local function tex(p, img, tile, faces, opt)
	opt = opt or {}
	for _, f in faces do
		local nm = "Tex_" .. f.Name
		local o = p:FindFirstChild(nm) if o then o:Destroy() end
		local t = Instance.new("Texture") t.Name = nm t.Texture = T .. img t.Face = f
		if opt.once then -- une fois par face : la tuile prend la taille de la face
			local s = p.Size
			local u, v
			if f == NF.Top or f == NF.Bottom then u, v = s.X, s.Z elseif f == NF.Front or f == NF.Back then u, v = s.X, s.Y else u, v = s.Z, s.Y end
			t.StudsPerTileU, t.StudsPerTileV = u, v
		else t.StudsPerTileU, t.StudsPerTileV = tile, tile end
		if opt.tr then t.Transparency = opt.tr end
		t.Parent = p
		n += 1
	end
end
local function faceToward(p, dir)
	local best, bn = -2, nil
	for _, f in Enum.NormalId:GetEnumItems() do
		local d = p.CFrame:VectorToWorldSpace(Vector3.FromNormalId(f)):Dot(dir)
		if d > best then best, bn = d, f end
	end
	return bn
end
-- sol et plafond
local I = m.Interior
if I:FindFirstChild("FloorShop") then tex(I.FloorShop, "Carrelage_Damier_4x4.png", 8, { NF.Top }) end
if I:FindFirstChild("Ceiling") then
	local c = I.Ceiling
	for _, p in (c:IsA("BasePart") and { c } or c:GetDescendants()) do if p:IsA("BasePart") then tex(p, "Plafond_Dalles_2x2.png", 4, { NF.Bottom }) end end
end
local MOB = I.Mobilier
local P0 = m:GetPivot().Position
local seed = 5
local function rnd() seed = (seed * 1103515245 + 12345) % 2147483648 return seed / 2147483648 end
local PACKS = { "Emballage_Cereales.png", "Emballage_Conserve.png", "Emballage_Bouteille.png", "Emballage_Biscuits.png" }
for _, p in MOB:GetDescendants() do
	if p:IsA("BasePart") then
		local nm = p.Name
		if nm:match("^Gondole_") or nm:match("^Etagere_Mur_") or nm:match("^Caisse_Presentoir") or nm == "Frigo_Socle" then
			if nm == "Gondole_Dos" then tex(p, "Tole_Perforee.png", 2, { NF.Left, NF.Right })
			elseif nm == "Etagere_Mur_Dos" then tex(p, "Tole_Perforee.png", 2, { faceToward(p, Vector3.new(-1, 0, 0)) })
			else tex(p, "Metal_Peint.png", 4, ALL) end
		elseif nm:match("^Frigo_Montant") or nm:match("^Frigo_Fronton") or nm:match("^Frigo_Poignee") then
			tex(p, "Inox_Brosse.png", 4, ALL)
		elseif nm == "Caisse_Comptoir" or nm:match("^Cageot$") or nm:match("^Etal_") then
			tex(p, "Bois_Stratifie.png", 4, ALL)
		elseif nm == "Carton" then
			tex(p, "Carton_Ondule.png", 2, SIDES)
			tex(p, "Carton_Ruban.png", 0, { NF.Top }, { once = true })
		elseif nm == "Produit_Boite" and rnd() < 0.34 then
			-- face avant du produit : celle qui regarde l'allée (côté opposé au dos de la gondole ou au mur)
			local r = p.Position - P0
			local dir = (math.abs(r.X) > 34) and Vector3.new(-1, 0, 0) or Vector3.new(0, 0, 0)
			if dir.Magnitude == 0 then
				local gx = math.floor((r.X + 22) / 12) -- gondoles centrées en x −18, −6, 6, 18
				local cx = -18 + 12 * math.clamp(gx, 0, 3)
				dir = Vector3.new(r.X < cx and -1 or 1, 0, 0)
			end
			p.Color = Color3.fromHex("f4f1ea")
			-- le bandeau d'étiquette blanc de ce produit cacherait l'emballage : il part
			for _, b in MOB:GetChildren() do
				if b.Name == "Produit_Bandeau" and math.abs(b.Position.X - p.Position.X) < 1.2 and math.abs(b.Position.Z - p.Position.Z) < p.Size.Z / 2
					and math.abs(b.Position.Y - p.Position.Y) < p.Size.Y / 2 then b:Destroy() end
			end
			tex(p, PACKS[1 + math.floor(rnd() * #PACKS) % #PACKS], 0, { faceToward(p, dir) }, { once = true, tr = 0.3 })
		end
	end
end
return "textures posées : " .. n

--!nocheck
-- minimart_v4.luau — Mini Mart v4 (29/11, retour sur la v3 : « les colis sont enfin visibles, mais l'intérieur a perdu
-- la vie de la v2 : tout est bleu pâle et blanc, on dirait une salle d'attente »).
-- À lancer après minimart_v3.luau et minimart_v3_textures.luau. Ne touche que _PROTO_MAGASINS/PROTO_MAG_MiniMart.
--   1. Les colis restent sur leurs îlots jaunes (présentoirs v3), seul jaune franc du magasin.
--   2. Les rayons muraux (frigos à gauche et au fond, étagères à droite) reprennent les couleurs franches de la v2 :
--      frontons rouges et bleus, produits variés en tons francs ; ils encadrent la scène.
--   3. Plus de contraste : sol carrelé beige grisé au lieu de bleu pâle, murs crème chaud, bandeau rouge supérette à
--      liseré blanc, panneaux d'allée rouge/vert/bleu, néons blanc chaud moins forts (ils éclairent sans tout blanchir).
--   4. Les gondoles centrales gardent des tons moyens : elles ne doivent pas concurrencer les îlots jaunes.
-- Textures v3 gardées (damier, dalles, métal, tôle, inox, bois, carton, emballages). Sans Highlight, sans script.
local function hex(h) return Color3.fromHex(h) end
local m = workspace._PROTO_MAGASINS.PROTO_MAG_MiniMart
local I, MOB, H = m.Interior, m.Interior.Mobilier, m.Interior:FindFirstChild("Habillage_Haut")
local n = 0
local function set(p, c) p.Color = c n += 1 end
-- tons francs de la v2, sans jaune ni orange (réservés aux colis)
local FRANC = { hex("e8443a"), hex("2f6fa3"), hex("3fae49"), hex("ff4f8b"), hex("59c9f2"), hex("8e5cd6"), hex("f7f7f2"), hex("c8a06a"), hex("7ccf4a"), hex("d8342c") }
local seed = 3
local function rnd() seed = (seed * 1103515245 + 12345) % 2147483648 return seed / 2147483648 end
local function pick(t) return t[1 + math.floor(rnd() * #t) % #t] end
local P0 = m:GetPivot().Position
local function rel(p) return p.Position - P0 end

-- 1. structure : sol, murs, plafond
if I:FindFirstChild("FloorShop") then set(I.FloorShop, hex("b9b2a6")) end
for _, nm in { "InnerWall_L", "InnerWall_R", "InnerWall_B" } do local p = I:FindFirstChild(nm) if p then set(p, hex("efe2c4")) end end
if I:FindFirstChild("Ceiling") and I.Ceiling:IsA("BasePart") then set(I.Ceiling, hex("d9d6cf")) end

-- 2. rayons muraux : frigos (gauche x < −33, fond z > 48) et étagères murales (droite x > 33)
for _, p in MOB:GetDescendants() do
	if p:IsA("BasePart") then
		local r, nm = rel(p), p.Name
		local wall = r.X < -33 or r.X > 33 or r.Z > 48
		if wall then
			if nm == "Frigo_Fronton" then set(p, r.Z > 48 and hex("e8443a") or hex("2f6fa3"))
			elseif nm == "Frigo_Bouteille" then set(p, pick(FRANC))
			elseif nm == "Frigo_Fond" then set(p, hex("dbe6ef"))
			elseif nm == "Etagere_Mur_Fronton" then
				local i = math.floor((r.Z + 24) / 8) set(p, ({ hex("e8443a"), hex("2f6fa3"), hex("3fae49"), hex("8e5cd6") })[i % 4 + 1])
			elseif nm == "Etagere_Mur_Dos" then set(p, hex("dfe3e8"))
			elseif nm == "Etiquettes_Prix" and r.X > 33 then set(p, ({ hex("e8443a"), hex("2f6fa3"), hex("3fae49") })[math.floor(rnd() * 3) + 1])
			elseif nm:match("^Produit_") and nm ~= "Produit_Bandeau" then
				-- les produits sous emballage (texture) restent blancs pour garder leurs couleurs
				if not p:FindFirstChildWhichIsA("Texture") then set(p, pick(FRANC)) end
			end
		end
	end
end
-- les bouchons suivent leur bouteille, un ton plus sombre
local bott = {}
for _, p in MOB:GetDescendants() do if p:IsA("BasePart") and p.Name == "Frigo_Bouteille" then table.insert(bott, p) end end
for _, p in MOB:GetDescendants() do
	if p:IsA("BasePart") and p.Name == "Frigo_Bouchon" then
		for _, b in bott do
			if math.abs(b.Position.X - p.Position.X) < 0.05 and math.abs(b.Position.Z - p.Position.Z) < 0.05 and b.Position.Y < p.Position.Y and p.Position.Y - b.Position.Y < 1.2 then
				set(p, b.Color:Lerp(Color3.new(0, 0, 0), 0.3)) break
			end
		end
	end
end
-- 3. étal et caisse : couleurs de la v2
for _, p in MOB:GetDescendants() do
	if p:IsA("BasePart") then
		if p.Name == "Etal_Fronton" then set(p, hex("3fae49"))
		elseif p.Name == "Caisse_Comptoir" then set(p, hex("b5713f"))
		elseif p.Name == "Panier" then set(p, hex("e8443a"))
		elseif p.Name == "Friandise" then set(p, pick(FRANC)) end
	end
end
-- 4. habillage du haut : bandeau rouge supérette, panneaux d'allée en couleur, néons blanc chaud plus doux
if H then
	local SIGN = { [-12] = hex("e8443a"), [0] = hex("3fae49"), [12] = hex("2f6fa3") }
	for _, p in H:GetDescendants() do
		if p:IsA("BasePart") then
			local r = rel(p)
			if p.Name == "Bandeau_Mur" then set(p, hex("d8342c"))
			elseif p.Name == "Bandeau_Mur_Lisere" then set(p, hex("f7f7f2"))
			elseif p.Name == "Panneau_Allee" then local x = math.floor(r.X / 12 + 0.5) * 12 set(p, SIGN[x] or hex("e8443a"))
			elseif p.Name == "Panneau_Allee_Bord" then set(p, hex("f7f7f2"))
			elseif p.Name == "Panneau_Allee_Bandeau" then set(p, hex("f7f7f2"))
			elseif p.Name == "Rampe_Neon" then
				set(p, hex("fff3dc"))
				for _, l in p:GetChildren() do if l:IsA("SurfaceLight") then l.Brightness = 0.35 l.Color = hex("fff0d6") end end
			end
		end
	end
end
return "Mini Mart v4 : " .. n .. " pièces recolorées ; z-fight " .. tostring(_G.ZFight and _G.ZFight(m, false))

--!nocheck
-- zone1_immeubles_arriere.luau — retours de Clément sur la planche v4 (01/12) : « Mettre des immeubles aussi à droite,
-- retirer les arbres et revoir si des items ou des assets ne se superposent pas. » Sur _PROTO_ZONE1_LONG.
--   1. Arbres retirés : jardins (arbres, buissons Yasu, massifs, haies), arbres du square, arbres en bac du trottoir
--      et leurs bacs ; dalle, benne, palettes et cartons du quai. Les palmiers du port (Amorce_Port) restent : ils
--      préparent la zone 2 (Clément tranchera).
--   2. Immeubles_Arriere : 12 immeubles (4 rangées de 3 lots, de part et d'autre de chaque magasin, derrière les
--      maisons de la rue), 56 à 74 studs de haut, couleurs des maisons de la rue, rez sombre, corniche, parapet,
--      réservoir ou clim sur le toit ; fenêtres sur les faces vues (face extérieure, face vers la rue pour le premier
--      lot, face du fond pour le dernier, face vers le magasin au-dessus de son toit). Ruelle de service de 7,4 à
--      8,4 studs entre le flanc du magasin et les immeubles. Le premier lot côté hub nord commence après le square ;
--      les premiers lots derrière les maisons reculées (retrait de 18 derrière la façade des magasins, demande de
--      Clément « Décale encore plus ») commencent à z 148.
--   3. Chevauchements mesurés par boîtes entre 135 objets (étals, bancs, lampadaires, témoins, panneaux, fanions,
--      maisons, immeubles, port, entrée) et corrigés : voir le paquet du 01/12 au Chef de projet.
-- Le code ci-dessous reprend la construction des immeubles (étape 2) ; les étapes 1 et 3 ont été faites à la main
-- en Edit, sauvegardes dans ServerStorage/MapBackups/2026-12-01_zone1_v5_arbres_jardins et …_v5_chevauchements.
local L = workspace._PROTO_ZONE1_LONG
local OX = 2400
local function hex(h) return Color3.fromHex(h) end
local STUD_MAT, STUD_VAR = Enum.Material.Plastic, ""
for _, d in workspace.Map:GetDescendants() do if d:IsA("BasePart") and d.MaterialVariant ~= "" and d.MaterialVariant:lower():match("stud") then STUD_MAT, STUD_VAR = d.Material, d.MaterialVariant break end end
local old = L:FindFirstChild("Immeubles_Arriere") if old then old:Destroy() end
local R = Instance.new("Folder") R.Name = "Immeubles_Arriere" R.Parent = L
local function P(parent, name, x0, x1, y0, y1, z0, z1, col, opt)
	opt = opt or {}
	if x1 < x0 then x0, x1 = x1, x0 end
	if z1 < z0 then z0, z1 = z1, z0 end
	local p = Instance.new("Part") p.Name = name p.Anchored = true
	p.Size = Vector3.new(x1 - x0, y1 - y0, z1 - z0) p.CFrame = CFrame.new(OX + (x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)
	p.Color = col p.Material = opt.mat or STUD_MAT p.MaterialVariant = opt.mat and "" or STUD_VAR
	p.CastShadow = opt.shadow ~= false p.CanCollide = opt.collide ~= false
	p.TopSurface = Enum.SurfaceType.Smooth p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end
local PAL = { { "f2c14e", "b8862a" }, { "e8695a", "a8463b" }, { "7fc8a9", "4f8f75" }, { "8fb8e8", "5a7fb0" }, { "b0603e", "7a3f28" }, { "c7a4e0", "8a6aa8" } }
local WIN, SILL = hex("27304a"), hex("f4efe6")
local k = 0
for _, s in { 1, -1 } do
	local hubLot1 = s > 0 and { 38, 63, 155.5, 183, 62 } or { 38, 63, 148, 183, 62 } -- au nord, le square occupe z 120..154 ; au sud, les maisons reculées vont jusqu'à 138,1
	for _, strip in {
		{ out = 1, alley = { 188.6, 196 }, lots = { { 196, 222, 148, 183, 56 }, { 196, 230, 183, 226, 68 }, { 196, 230, 226, 270, 60 } } },
		{ out = -1, alley = { 63, 71.4 }, lots = { hubLot1, { 30, 63, 183, 226, 74 }, { 30, 63, 226, 270, 58 } } },
	} do
		P(R, "Ruelle", strip.alley[1], strip.alley[2], -0.07, 0.15, s * 131, s * 271.4, hex("5d6270")) -- 271,4 : pas de face commune avec la pelouse
		for li, lot in ipairs(strip.lots) do
			k += 1
			local pal = PAL[(k - 1) % #PAL + 1]
			local col, dark = hex(pal[1]), hex(pal[2])
			local M = Instance.new("Model") M.Name = string.format("Immeuble_%s_%s_%d", s > 0 and "N" or "S", strip.out > 0 and "Sortie" or "Hub", li) M.Parent = R
			local x0, x1, H = lot[1], lot[2], lot[5]
			local za, zb = s * lot[3], s * lot[4]
			-- corniche et parapet ne débordent pas sur l'immeuble voisin (côtés partagés)
			local ca = (li == 1) and 0.6 or 0
			local cb = (li == 3) and 0.6 or 0
			P(M, "Corps", x0, x1, 0, H, za, zb, col)
			P(M, "Rez", x0 - 0.2, x1 + 0.2, 0, 6, za, zb, dark)
			P(M, "Corniche", x0 - 0.6, x1 + 0.6, H, H + 1.2, za - s * ca, zb + s * cb, hex("f4efe6"))
			P(M, "Parapet", x0, x1, H + 1.2, H + 2.4, za, zb, dark)
			P(M, "Toit", x0 + 0.6, x1 - 0.6, H + 1.2, H + 1.6, za + s * 0.6, zb - s * 0.6, hex("9aa3ae"))
			if li == 2 then
				local cx, cz = (x0 + x1) / 2, (za + zb) / 2
				P(M, "Reservoir", cx - 3, cx + 3, H + 1.6, H + 9, cz - 3, cz + 3, hex("8b5a3c"))
				P(M, "Reservoir_Toit", cx - 3.4, cx + 3.4, H + 9, H + 10, cz - 3.4, cz + 3.4, hex("5a3a24"))
			else
				P(M, "Clim", x0 + 4, x0 + 10, H + 1.6, H + 4, za + s * 6, za + s * 12, hex("a7b0bc"))
			end
			local function rowX(xf, dir, yMin)
				for y = math.max(9, yMin), H - 5, 8.6 do
					P(M, "Appui", xf, xf + dir * 0.3, y - 0.5, y - 0.1, za + s * 2, zb - s * 2, SILL, { mat = Enum.Material.SmoothPlastic, shadow = false, collide = false })
					local n = math.floor(math.abs(zb - za - s * 4) / 7)
					for i = 1, n do
						local zc = za + s * 2 + (zb - za - s * 4) * (i - 0.5) / n
						P(M, "Fenetre", xf, xf + dir * 0.2, y, y + 4.6, zc - 1.7, zc + 1.7, WIN, { mat = Enum.Material.SmoothPlastic, shadow = false, collide = false })
					end
				end
			end
			local function rowZ(zf, dir, yMin)
				for y = math.max(9, yMin), H - 5, 8.6 do
					P(M, "Appui", x0 + 2, x1 - 2, y - 0.5, y - 0.1, zf, zf + dir * 0.3, SILL, { mat = Enum.Material.SmoothPlastic, shadow = false, collide = false })
					local n = math.floor((x1 - x0 - 4) / 7)
					for i = 1, n do
						local xc = x0 + 2 + (x1 - x0 - 4) * (i - 0.5) / n
						P(M, "Fenetre", xc - 1.7, xc + 1.7, y, y + 4.6, zf, zf + dir * 0.2, WIN, { mat = Enum.Material.SmoothPlastic, shadow = false, collide = false })
					end
				end
			end
			rowX(strip.out > 0 and x1 or x0, strip.out, 0)
			rowX(strip.out > 0 and x0 or x1, -strip.out, 52)
			if li == 1 then rowZ(za, -s, (s > 0 and strip.out < 0) and 0 or 48) end
			if li == 3 then rowZ(zb, s, 0) end
		end
	end
end
local n = 0 for _, d in R:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
return k .. " immeubles, " .. n .. " pièces"

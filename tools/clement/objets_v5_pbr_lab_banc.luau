-- Steal a Shop, chef 3D (01/12) : objets v5.2, essai Meshy retexturé en PBR, comparé dans le LAB à la version meshy-n1. En Edit,
-- SANS Play. Aperçu local, rien n'est publié : les maillages et les cartes sont dans le dossier content de Studio
-- (rbxasset://textures/StealAShopStuds/v5n1_* et v5pbr_*, écrits par StealAShop-Art/Items/V5_Meshy_Essai/_scripts/apercu_local_pbr.py).
-- Banc Workspace/_PROTO_OBJETS_V5 (z = 1310) : pour chaque objet, de gauche à droite, la version « mélange » (couleur meshy-n1 +
-- métal et rugosité refaits à la main, v5mix_*, écrits par _scripts/cartes_mix.py ; maillage n1, UV identiques au retexturé),
-- la version meshy-n1 (TextureID, couleur seule), puis la version PBR (SurfaceAppearance : ColorMap, MetalnessMap, RoughnessMap ;
-- pas de carte de normales), chacune sur une copie du présentoir de la boutique
-- (PLOT_Shop/Rayon_01/DisplayStand_01, 3 × 1 × 3, sans ses enfants) ; un R15 gris pour l'échelle. Taille de l'essai gardée
-- (piles 4, console 5, chandelier 5). Refait à chaque lancement.
local AS = game:GetService("AssetService")
local RS = game:GetService("ReplicatedStorage")
local T = "rbxasset://textures/StealAShopStuds/"
local Y, Z = 600.5, 1310
local old = workspace:FindFirstChild("_PROTO_OBJETS_V5")
if old then old:Destroy() end
local F = Instance.new("Folder")
F.Name = "_PROTO_OBJETS_V5"
F.Parent = workspace

local function part(name: string, size: Vector3, cf: CFrame, color: string, mat: Enum.Material?)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Anchored = true
	p.Color = Color3.fromHex(color)
	p.Material = mat or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = F
	return p
end
part("Sol", Vector3.new(90, 1, 30), CFrame.new(630, Y - 0.5, Z), "#C9C2B6", Enum.Material.WoodPlanks)
part("Fond", Vector3.new(90, 20, 1), CFrame.new(630, Y + 9.5, Z - 8), "#E9E2D3", Enum.Material.SmoothPlastic)

local shop = RS:FindFirstChild("Assets") and RS.Assets:FindFirstChild("Plots") and RS.Assets.Plots:FindFirstChild("PLOT_Shop")
local srcStand = shop and shop:FindFirstChild("DisplayStand_01", true)
local function stand(x: number): number
	local s: BasePart
	if srcStand and srcStand:IsA("BasePart") then
		s = srcStand:Clone()
		s:ClearAllChildren()
		s.Anchored = true
		s.Parent = F
	else
		s = part("Stand", Vector3.new(3, 1, 3), CFrame.new(), "#704026", Enum.Material.Fabric)
	end
	s.Name = "Presentoir"
	s.CFrame = CFrame.new(x, Y + s.Size.Y / 2, Z)
	return Y + s.Size.Y
end

local out = {}
local OBJ = { { "PackPiles", "ITM_Z1_PackPiles" }, { "ConsoleNextGen", "ITM_Z3_ConsoleNextGen" }, { "ChandelierOr", "ITM_Z5_ChandelierOr" } }
for i, o in OBJ do
	for k, tag in { "v5mix", "v5n1", "v5pbr" } do
		local x = 600 + (i - 1) * 24 + (k - 1) * 7
		local top = stand(x)
		local ok, mp = pcall(function()
			return AS:CreateMeshPartAsync(T .. (if tag == "v5pbr" then "v5pbr" else "v5n1") .. "_" .. o[1] .. ".mesh", { RenderFidelity = Enum.RenderFidelity.Precise, CollisionFidelity = Enum.CollisionFidelity.Box })
		end)
		if not ok then
			table.insert(out, o[2] .. " " .. tag .. " : maillage introuvable (" .. tostring(mp) .. ")")
			continue
		end
		mp.Name = o[2] .. (if tag == "v5pbr" then "_PBR" elseif tag == "v5mix" then "_MIX" else "_N1")
		mp.Anchored = true
		mp.CanCollide = false
		mp.Material = Enum.Material.SmoothPlastic
		if tag == "v5n1" then
			mp.TextureID = T .. "v5n1_" .. o[1] .. "_color.png"
		else
			-- Constaté le 01/12 : une SurfaceAppearance ne dessine pas un fichier local (rbxasset) posé en chaîne ; chargé dans
			-- une EditableImage (Content.fromObject), il passe. Les EditableImage ne sont pas enregistrées avec la place :
			-- relancer ce script après chaque ouverture du LAB. La carte de normales n'est PAS posée : par cette voie, même
			-- une carte neutre (128, 128, 255) donne un reflet irisé ; elle ne se juge qu'une fois les cartes publiées.
			local sa = Instance.new("SurfaceAppearance")
			for _, spec in { { "ColorMapContent", if tag == "v5mix" then "color" else "base_color" }, { "MetalnessMapContent", "metallic" }, { "RoughnessMapContent", "roughness" } } do
				local okI, img = pcall(function()
					return AS:CreateEditableImageAsync(Content.fromUri(T .. tag .. "_" .. o[1] .. "_" .. spec[2] .. ".png"))
				end)
				if okI then
					(sa :: any)[spec[1]] = Content.fromObject(img)
				else
					table.insert(out, o[2] .. " : carte " .. spec[2] .. " introuvable")
				end
			end
			sa.Parent = mp
		end
		mp.CFrame = CFrame.new(x, top + mp.Size.Y / 2, Z) * CFrame.Angles(0, math.rad(-20), 0)
		mp.Parent = F
		table.insert(out, ("%s : taille %.1f × %.1f × %.1f"):format(mp.Name, mp.Size.X, mp.Size.Y, mp.Size.Z))
	end
end
-- R15 gris pour l'échelle (copie du REF_R15 du banc des PNJ s'il est là)
local ref = workspace:FindFirstChild("_PROTO_PNJ") and workspace._PROTO_PNJ:FindFirstChild("REF_R15")
if ref then
	local r = ref:Clone()
	for _, d in r:GetDescendants() do if d:IsA("BasePart") then d.Anchored = true end end
	r.Parent = F
	local pv = r:GetPivot()
	r:PivotTo(CFrame.new(591, pv.Y - 600.5 + Y, Z) * (pv - pv.Position))
end
return table.concat(out, "\n")

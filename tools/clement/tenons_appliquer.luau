-- Steal a Shop, chef 3D (29/11) : poser l'ombrage à tenons en L ou la brique sur des pièces (barre de commande, en Edit).
-- Règle de Clément (29/11) : la tuile à coin en L sert pour tous les tenons ; les façades sont en briques.
-- Textures d'aperçu, NON publiées, lues dans le dossier content local de Studio (sur ce PC seulement) :
--   rbxasset://textures/StealAShopStuds/Tenon_L_4x4.png : 4 × 4 tenons par image ;
--   rbxasset://textures/StealAShopStuds/Brique_4x4.png : 4 rangs de briques de 2 × 1 par image de 4 × 4 studs.
-- Source et générateur : StealAShop-Art/References/3D/Studs_2026-11-29/textures/_nos_textures/ et
-- tools/clement/tenons_textures_gen.py. Ce sont des calques transparents : la couleur vient de la pièce (Color),
-- en SmoothPlastic, sans MaterialVariant. Avant la PROD, ces deux images seront publiées au nom du groupe et
-- l'adresse rbxasset remplacée par leur rbxassetid (accord de Clément d'abord).
--
-- Tailles (le tenon fait 1/4 de la tuile) :
--   Fin   : tenon 0,15 stud (objets, machines, ITM)  -> StudsPerTile 0,6
--   Moyen : tenon 0,5 stud (socles, bordures, toits)  -> StudsPerTile 2
--   Gros  : tenon 1 stud (sols, trottoirs, places)     -> StudsPerTile 4
--   Brique : briques de 2 × 1 -> StudsPerTile 4 ; grandes briques de 4 × 2 -> 8
--
-- Exemple : _G.Tenons(workspace.MonDossier, "Moyen") ou _G.Tenons(maPiece, "Brique")

local FILE = { Tenon = "Tenon_L_4x4.png", Brique = "Brique_4x4.png" }
local SIZE = { Fin = 0.6, Moyen = 2, Gros = 4, Brique = 4, GrandeBrique = 8 }

local function apply(p: BasePart, kind: string)
	if p.Transparency > 0 or p.Material == Enum.Material.Glass or p.Material == Enum.Material.Neon
		or p.Material == Enum.Material.ForceField then
		return 0 -- jamais de tenons sur le verre, le néon ni ce qui est transparent
	end
	for _, c in p:GetChildren() do
		if c:IsA("Texture") and c.Name:match("^Tenons_") then c:Destroy() end
	end
	p.Material = Enum.Material.SmoothPlastic
	p.MaterialVariant = ""
	local file = if kind == "Brique" or kind == "GrandeBrique" then FILE.Brique else FILE.Tenon
	for _, face in Enum.NormalId:GetEnumItems() do
		local t = Instance.new("Texture")
		t.Name = "Tenons_" .. face.Name
		t.Face = face
		t.Texture = "rbxasset://textures/StealAShopStuds/" .. file
		t.StudsPerTileU = SIZE[kind]
		t.StudsPerTileV = SIZE[kind]
		t.Parent = p
	end
	return 1
end

_G.Tenons = function(target: Instance, kind: string)
	assert(SIZE[kind], "taille inconnue : Fin, Moyen, Gros, Brique ou GrandeBrique")
	local n = 0
	if target:IsA("BasePart") then n += apply(target, kind) end
	for _, d in target:GetDescendants() do
		if d:IsA("BasePart") then n += apply(d, kind) end
	end
	return n .. " pièces habillées (" .. kind .. ")"
end
return "ok : _G.Tenons(cible, \"Fin\" | \"Moyen\" | \"Gros\" | \"Brique\" | \"GrandeBrique\")"

-- Aperçu du voile de rareté en Edit, avant que Clément publie UI_RarityVeil_Edge.png (StealAShop-Art/UI/RarityVeil).
-- Dessine le même dégradé (faire_voile.py : bandes de 13 % de la largeur et 22 % de la hauteur, courbe ^1,8) dans une
-- EditableImage et la pose sur l'ImageLabel donné. Rien n'est enregistré : l'EditableImage disparaît à la fermeture de
-- Studio. Barre de commande : renvoie une fonction ; appel : apercu(label, couleur, transparence).
local AssetService = game:GetService("AssetService")

local W, H = 512, 288

local function build(): EditableImage
	local img = AssetService:CreateEditableImage({ Size = Vector2.new(W, H) })
	local buf = buffer.create(W * H * 4)
	for y = 0, H - 1 do
		local fy = (y + 0.5) / H
		local ay = math.clamp(1 - math.min(fy, 1 - fy) / 0.22, 0, 1) ^ 1.8
		for x = 0, W - 1 do
			local fx = (x + 0.5) / W
			local ax = math.clamp(1 - math.min(fx, 1 - fx) / 0.13, 0, 1) ^ 1.8
			local a = 1 - (1 - ax) * (1 - ay)
			local i = (y * W + x) * 4
			buffer.writeu8(buf, i, 255)
			buffer.writeu8(buf, i + 1, 255)
			buffer.writeu8(buf, i + 2, 255)
			buffer.writeu8(buf, i + 3, math.floor(a * 255 + 0.5))
		end
	end
	img:WritePixelsBuffer(Vector2.zero, Vector2.new(W, H), buf)
	return img
end

local cached: EditableImage? = nil

return function(label: ImageLabel, color: Color3?, transparency: number?)
	cached = cached or build()
	label.ImageContent = Content.fromObject(cached :: EditableImage)
	label.ImageColor3 = color or Color3.fromHex("#2F9BFF")
	label.ImageTransparency = transparency or 0.45
end

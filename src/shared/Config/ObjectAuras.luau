--!strict
-- Auras propres à un objet exposé (L-1054, validées par Clément le 23/12, posées le 25/12 ; Features.ObjectAuras / ObjectAurasDev ;
-- docs/claude/notes/2026-12-25_auras_grimoire_graal.md). Affichage seul : ni revenu, ni prix.
--   ObjectAuras.On() -> boolean                       interrupteur, lu à chaque appel
--   ObjectAuras.Template(itemId) -> Model?            modèle de Clément : Assets/FX/AurasObjets/FX_AuraObjet_<ItemId> ; nil : pas d'aura
--   ObjectAuras.StripSparkles(display, itemId, halo)  serveur (DisplayService) : l'aura remplace les étincelles du halo ; lumière et rayons restent
-- Les valeurs du mouvement sont celles de sa démo (tools/clement/aura_objets_lab.luau, v4) : ne pas les régler ici sans lui.

local DeepFreeze = require(script.Parent.DeepFreeze)

local ObjectAuras = {}

ObjectAuras.Switch = "ObjectAuras"
ObjectAuras.Folder = "AurasObjets"
ObjectAuras.Prefix = "FX_AuraObjet_"
ObjectAuras.HeightAttribute = "HauteurObjet" -- studs : hauteur de l'objet pour laquelle l'aura est dessinée
ObjectAuras.OrbitAttribute = "Orbite" -- 0 à 3 : place de la pièce sur le cercle, un quart de tour chacune
ObjectAuras.Sparkles = "HaloSparkles"

-- Clément 25/12 : complète à moins de Near ; de Near à Far, débit × FarRate, sans lumière, pièces figées ; au-delà, rien.
ObjectAuras.Near = 40
ObjectAuras.Far = 90
ObjectAuras.FarRate = 0.5
ObjectAuras.MaxAuras = 12 -- par client, les plus proches d'abord
ObjectAuras.MaxLights = 6
ObjectAuras.Margin = 3 -- V0 : studs d'écart avant de changer d'état ou de prendre la place d'une autre (pas de clignotement)
ObjectAuras.Interval = 0.25 -- V0 : s entre deux revues des distances (comme Config/DisplayHalo)

ObjectAuras.Orbit = {
	Period = 12, -- s pour un tour
	Side = 1, -- studs au-delà de la demi-largeur de l'objet
	Front = 1.25, -- et de sa demi-profondeur
	Middle = 0.48, -- hauteur du centre du cercle (part de l'objet)
	Tilt = 0.5, -- bas devant, haut derrière
	Bob = 0.2,
	Yaw = 0.6, -- radians : les pièces restent de face, elles pivotent un peu en tournant
}
ObjectAuras.Eye = {
	Period = 4.5, -- s entre deux éclairs
	Rise = 0.12, -- s pour s'allumer (et durée de la gerbe)
	Hold = 0.45, -- fin de la tenue
	Fade = 1.1, -- fin de l'effacement
	Brightness = 1.6, -- lumière au repos
	Flash = 2.2, -- en plus à l'éclair (3,8)
	Color = Color3.fromRGB(190, 110, 255), -- couleur de la lumière à l'éclair
}
ObjectAuras.Fire = { Brightness = 1.5, Slow = 0.9, Fast = 0.6 }

function ObjectAuras.On(): boolean
	local ok, on = pcall(function(): any
		return ((require :: any)(script.Parent.Parent:FindFirstChild("LiveFeatures"))).On(ObjectAuras.Switch)
	end)
	return ok and on == true
end

function ObjectAuras.Template(itemId: any): Model?
	if type(itemId) ~= "string" or itemId == "" then
		return nil
	end
	local found: Instance? = game:GetService("ReplicatedStorage")
	for _, name in { "Assets", "FX", ObjectAuras.Folder, ObjectAuras.Prefix .. itemId } do
		found = if found then found:FindFirstChild(name) else nil
	end
	return if found and found:IsA("Model") and found.PrimaryPart ~= nil then found :: Model else nil
end

function ObjectAuras.StripSparkles(display: Instance, itemId: string, haloName: string)
	if not ObjectAuras.On() or ObjectAuras.Template(itemId) == nil then
		return
	end
	local halo = display:FindFirstChild(haloName)
	local sparkles = if halo then halo:FindFirstChild(ObjectAuras.Sparkles) else nil
	if sparkles then
		sparkles:Destroy()
	end
end

return DeepFreeze(ObjectAuras)

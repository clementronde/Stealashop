--!strict
-- Les 54 maillages de l'éclat, retrouvés par leur nom dans ReplicatedStorage/Assets/FX/BoxBurst.
-- view.eclat = BoxBurst.Mesh ; BoxBurst.Preload() une fois au démarrage du client (chaque pose dure une image : sans préchargement, la première casse serait vide).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BoxBurst = {}
local function dossier(): Instance?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local fx = assets and assets:FindFirstChild("FX")
	return fx and fx:FindFirstChild("BoxBurst")
end
function BoxBurst.Mesh(nom: string): MeshPart?
	local d = dossier()
	local p = d and d:FindFirstChild(nom)
	return if p and p:IsA("MeshPart") then p else nil
end
function BoxBurst.Preload()
	task.spawn(function()
		local d = dossier()
		if d then game:GetService("ContentProvider"):PreloadAsync(d:GetChildren()) end
	end)
end
-- L'image dépliée de la caisse `boite` (« BOX_Z2_Common ») et sa teinte moyenne : attributs du dossier, écrits par tools/clement/ouverture_planches_dev.luau.
-- view.planche, view.plancheTeinte = BoxBurst.Planche(colis.Name) ; nil : l'éclat garde sa couleur unie.
function BoxBurst.Planche(boite: string): (string?, Color3?)
	local d = dossier()
	local image, teinte = d and d:GetAttribute(boite), d and d:GetAttribute(boite .. "_Teinte")
	if type(image) ~= "string" or typeof(teinte) ~= "Color3" then return nil, nil end
	return image, teinte
end
return BoxBurst

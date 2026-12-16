-- Banc vol-simple (L-933) : après range0812.luau. Guard/GlassMark dans le dossier Guard des services (comme Notice), avant
-- le require de GuardService ; absent d'un arbre d'avant : rien (le banc rougit, U0). Guard/ClientView, lui, est rangé à
-- part (_volClientView) : le harnais suit la capture d'a193 (rangenav.luau), seul son calcul du retard est lu ici.
-- BB_GuardSuspicious (vitre, vitrecoupe) : un BillboardGui gris dans ReplicatedStorage/Assets/UI, comme celui de Clément.
do
	local guardFolder = SERVICES:FindFirstChild("Guard") or folder(SERVICES, "Guard")
	local key = "server/Services/Guard/GlassMark.luau"
	if SOURCES[key] and guardFolder:FindFirstChild("GlassMark") == nil then
		moduleScript(guardFolder, "GlassMark", key)
	end
	local view = "server/Services/Guard/ClientView.luau"
	if SOURCES[view] then
		moduleScript(folder(SERVICES, "_volClientView"), "ClientView", view)
	end
	if VOL_BB then
		local assets = ReplicatedStorage:FindFirstChild("Assets") or folder(ReplicatedStorage, "Assets")
		local ui = assets:FindFirstChild("UI") or folder(assets, "UI")
		make("BillboardGui", { Name = "BB_GuardSuspicious" }, ui)
	end
end

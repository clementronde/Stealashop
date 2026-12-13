--[[
	Trail Shop : retirer la colonne vide des onglets et étaler la liste sur toute la largeur.
	Demande de Clément (13/12) : « Pourquoi il y a encore l'onglet à gauche, il ne doit plus exister
	cette zone et la remplir. » Cantin (L-866, point 8b) : AurasTab et TrailsTab sont cachés par le
	code (TrailShopOneTab), donc la colonne reste vide ; « retire la colonne ou recentre le contenu ».

	Ce que fait le script (StarterGui.UI_AuraShop.Root, Edit, DEV ou LAB) :
	  - Tabs : Visible = false (le cadre reste, avec ses noms : le code peut encore le lire) ;
	  - List : de x 0,135 / largeur 0,85 à x 0,015 / largeur 0,97 (même y, même hauteur) ;
	  - rien d'autre (cartes, couleurs, en-tête, croix : inchangés ; la grille en Scale suit la largeur).
	Sauvegarde : une copie de Root dans ServerStorage/MapBackups/2026-12-13_ui_trailshop avant écriture.
	DRY_RUN = true par défaut : n'affiche que ce qui changerait.
]]

local DRY_RUN = true

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
assert(game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID, "DEV ou LAB seulement")

local StarterGui = game:GetService("StarterGui")
local ServerStorage = game:GetService("ServerStorage")

local sg = StarterGui:FindFirstChild("UI_AuraShop")
assert(sg, "StarterGui.UI_AuraShop introuvable")
local root = sg:FindFirstChild("Root")
assert(root, "UI_AuraShop.Root introuvable")
local list = root:FindFirstChild("List")
local tabs = root:FindFirstChild("Tabs")
assert(list and list:IsA("GuiObject"), "Root.List introuvable")

local NEW_POS = UDim2.new(0.015, 0, list.Position.Y.Scale, list.Position.Y.Offset)
local NEW_SIZE = UDim2.new(0.97, 0, list.Size.Y.Scale, list.Size.Y.Offset)

print(("[TrailShop] List : %s / %s  ->  %s / %s"):format(tostring(list.Position), tostring(list.Size), tostring(NEW_POS), tostring(NEW_SIZE)))
if tabs and tabs:IsA("GuiObject") then
	print(("[TrailShop] Tabs : Visible %s -> false"):format(tostring(tabs.Visible)))
else
	print("[TrailShop] Tabs absent : rien à cacher")
end

if DRY_RUN then
	print("[TrailShop] DRY_RUN : rien écrit. Mettre DRY_RUN = false pour appliquer.")
	return
end

local backups = ServerStorage:FindFirstChild("MapBackups") or Instance.new("Folder")
backups.Name = "MapBackups"
backups.Parent = ServerStorage
local folder = Instance.new("Folder")
folder.Name = "2026-12-13_ui_trailshop"
local copy = root:Clone()
copy.Parent = folder
folder.Parent = backups

list.Position = NEW_POS
list.Size = NEW_SIZE
if tabs and tabs:IsA("GuiObject") then
	tabs.Visible = false
end
print("[TrailShop] Écrit. Sauvegarde : ServerStorage.MapBackups.2026-12-13_ui_trailshop")

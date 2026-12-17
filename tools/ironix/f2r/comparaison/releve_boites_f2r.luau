--!nonstrict
-- releve_boites_f2r.luau : relevé EN LECTURE SEULE des boîtes d'un écran (chantier F2R, 17/12), pour compare_boites.py.
-- Repris du kit de l'autre IA (Releve.luau) : étape et écran choisis AVANT la lecture, aucune bascule silencieuse de PlayerGui vers
-- StarterGui, doublon d'écran ou de Root refusé, écran éteint refusé (ses tailles absolues ne sont pas fiables), en-tête avec le
-- nombre de lignes (un relevé tronqué est refusé par le comparateur). Ajout : le bloc est aussi RENVOYÉ (execute_luau le rend en
-- entier ; la console coupe les longues sorties). Rien n'est créé, changé ni enregistré.
--   D : en Edit, sur un écran ALLUMÉ d'une place de travail (LAB, copie), jamais le DEV de référence pendant sa validation ;
--   E : datamodel Client, pendant un Play lancé par Cantin (ou avec l'accord de Clément dans le LAB).
local STAGE = "E" -- "D" ou "E"
local SCREEN = "UI_RobuxShop_v2"
local CARD = nil -- facultatif : chemin d'un composant (ex. "Content/Crate") pour ne relever que lui si la sortie est trop longue

local http = game:GetService("HttpService")
local run = game:GetService("RunService")
local function unique(parent, name)
	local found = nil
	for _, v in parent:GetChildren() do
		if v.Name == name then
			assert(not found, "Doublon " .. name)
			found = v
		end
	end
	return assert(found, "Absent " .. name)
end
local parent
if STAGE == "E" then
	assert(run:IsRunning() and run:IsClient(), "Play client requis (étape E)")
	parent = assert(game:GetService("Players").LocalPlayer, "joueur local absent"):FindFirstChildOfClass("PlayerGui")
else
	assert(STAGE == "D" and run:IsEdit(), "Edit requis (étape D)")
	parent = game:GetService("StarterGui")
end
local root = unique(assert(parent, "PlayerGui absent"), SCREEN)
assert(root:IsA("ScreenGui") and root.Enabled, "Écran non actif : l'allumer (copie de travail) avant de relever")
local base = unique(root, "Root")
local rows = {}
for _, obj in root:GetDescendants() do
	if obj:IsA("GuiObject") then
		local chain, names, v = true, {}, obj
		while v ~= root do
			assert(v and not v.Name:find("/", 1, true), "Chemin non pris en charge (« / » dans un nom)")
			table.insert(names, 1, v.Name)
			if v:IsA("GuiObject") and not v.Visible then
				chain = false
			end
			v = v.Parent
		end
		local path = "/" .. table.concat(names, "/")
		if CARD == nil or path:find("/" .. CARD, 1, true) then
			local pos = obj.AbsolutePosition - base.AbsolutePosition
			local size = obj.AbsoluteSize
			local row = { path = path, cls = obj.ClassName, x = pos.X, y = pos.Y, w = size.X, h = size.Y, vis = obj.Visible, chain = chain, f2r = obj:GetAttribute("F2R") or "" }
			if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
				row.fits = obj.TextFits
			end
			if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
				row.img = obj.Image
			end
			table.insert(rows, http:JSONEncode(row))
		end
	end
end
local meta = { screen = SCREEN, stage = STAGE, card = CARD, count = #rows, enabled = root.Enabled, rootW = base.AbsoluteSize.X, rootH = base.AbsoluteSize.Y }
local block = "@@F2R@@\n" .. http:JSONEncode(meta) .. "\n" .. table.concat(rows, "\n") .. "\n@@FIN@@"
print(string.format("[releve_boites_f2r] %s, étape %s : %d lignes (bloc complet renvoyé par execute_luau)", SCREEN, STAGE, #rows))
return block

--[[
	Retouches demandées par Clément le 13/12, après la pose de l'UI dans le DEV (v2331) :
	  1. Plus de bouton SKIP dans le tuto : UI_Tutorial.<...>.SkipButton caché (Visible = false), nom gardé.
	  2. Plus d'aura dans l'UI (les auras sont retirées du jeu depuis le 07/12, L-645) :
	     - UI_AuraShop.Root.Tabs.AurasTab caché (la colonne Tabs est déjà cachée par ui_trailshop_pleine_largeur) ;
	     - UI_Admin ... GiveSection.KindRow.AuraKindButton caché ;
	     - UI_RobuxShop_v2 ... Preview_6.Effect : « +10% income, aura, chat tag » -> « +10% income, VIP title, chat tag ».
	Rien d'autre. Sauvegarde des écrans touchés dans ServerStorage/MapBackups/2026-12-13_ui_retouches.
	DRY_RUN = true par défaut.
]]
local DRY_RUN = true
assert(game.PlaceId == 131580149465482 or game.PlaceId == 97573431489081, "DEV ou LAB seulement")

local SG = game:GetService("StarterGui")
local SS = game:GetService("ServerStorage")
local plan = {}

local function hideAll(screenName, objName)
	local sg = SG:FindFirstChild(screenName)
	if not sg then table.insert(plan, ("ABSENT %s"):format(screenName)) return end
	for _, d in sg:GetDescendants() do
		if d.Name == objName and d:IsA("GuiObject") then
			table.insert(plan, { kind = "hide", obj = d, screen = sg })
		end
	end
end

hideAll("UI_Tutorial", "SkipButton")
hideAll("UI_AuraShop", "AurasTab")
hideAll("UI_Admin", "AuraKindButton")

local shop = SG:FindFirstChild("UI_RobuxShop_v2")
if shop then
	for _, d in shop:GetDescendants() do
		if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text:lower():find("aura") then
			local newText = d.Text:gsub(", aura,", ", VIP title,"):gsub(", aura", ""):gsub("aura, ", "")
			table.insert(plan, { kind = "text", obj = d, screen = shop, new = newText })
		end
	end
end

local screens = {}
for _, p in plan do
	if typeof(p) == "string" then
		print("[Retouches] " .. p)
	elseif p.kind == "hide" then
		print(("[Retouches] cacher %s (Visible %s -> false)"):format(p.obj:GetFullName(), tostring(p.obj.Visible)))
		screens[p.screen] = true
	else
		print(("[Retouches] texte %s : « %s » -> « %s »"):format(p.obj:GetFullName(), p.obj.Text, p.new))
		screens[p.screen] = true
	end
end

if DRY_RUN then
	print("[Retouches] DRY_RUN : rien écrit.")
	return
end

local backups = SS:FindFirstChild("MapBackups") or Instance.new("Folder")
backups.Name = "MapBackups"
backups.Parent = SS
local folder = Instance.new("Folder")
folder.Name = "2026-12-13_ui_retouches"
for sg in screens do
	sg:Clone().Parent = folder
end
folder.Parent = backups

for _, p in plan do
	if typeof(p) ~= "string" then
		if p.kind == "hide" then
			p.obj.Visible = false
		else
			p.obj.Text = p.new
		end
	end
end
print("[Retouches] Écrit. Sauvegarde : ServerStorage.MapBackups.2026-12-13_ui_retouches")

--!nocheck
-- L-924 (15/12), decision de Clement du 13/12 (L-858 point 1) et test T-807 : retire la plaque des boutiques des joueurs.
-- Deplace chaque `PlotDoor.NameSign` (Part + SurfaceGui LabelGui_Front + OwnerName) des 6 parcelles (`PlayerPlot` / PLOT_Shop_01..06)
-- et du gabarit `ReplicatedStorage/Assets/Plots/PLOT_Shop` dans `ServerStorage/MapBackups/<DATE>_NameSign_retire/<parcelle>`.
-- RIEN n'est supprime : la plaque garde son CFrame (monde) et recoit les attributs NameSignRetire_Parent (chemin d'origine) et NameSignRetire_L924.
-- Ne touche pas : le `Header` (grand mur au-dessus de la porte, pas la plaque), SignBorder_1..4 (liserés de la plaque : laisses, CanCollide faux),
-- NumberBadge, Window, Shutter, Post_*, BB_ShopInfo, ni les 4 dossiers d'Ironix, ni Lighting, ni aucun script.
-- Le contrat (Contract/Models) tient la plaque pour facultative depuis L-858 ; le code ne la lit plus quand Features.PlotSignRemoved(Dev) est allume.
-- Garde : DEV (131580149465482) ou LAB (univers 10779757060), Edit seulement.
-- MODE = "RETIRER" (defaut) ou "REMETTRE" (replace chaque plaque de la sauvegarde a son parent d'origine, lu dans l'attribut).
-- Rejouable : une parcelle sans plaque est notee, pas d'erreur ; une sauvegarde existante recoit la plaque suivante sans rien ecraser.
-- APRES : ContractChecker (LogService.MessageOut + require(...).Start()), save_place, ligne au journal.
local DRY_RUN = true
local MODE = "RETIRER"
local DATE = "2026-12-15"

local DEV_PLACE_ID = 131580149465482
local LAB_UNIVERSE_ID = 10779757060

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local Tags = game:GetService("CollectionService")
local SSv = game:GetService("ServerStorage")

if game.PlaceId ~= DEV_PLACE_ID and game.GameId ~= LAB_UNIVERSE_ID then note("[NS] ARRET : ni le DEV ni le LAB, rien touche."); return fin() end
if game:GetService("RunService"):IsRunning() then note("[NS] ARRET : Play en cours, Edit seulement."); return fin() end

local BK_NAME = DATE .. "_NameSign_retire"

local function backupRoot(create)
	local mb = SSv:FindFirstChild("MapBackups")
	if not mb then
		if not create then return nil end
		mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SSv
	end
	local r = mb:FindFirstChild(BK_NAME)
	if not r and create then r = Instance.new("Folder"); r.Name = BK_NAME; r.Parent = mb end
	return r
end

-- ======================================================================================= REMETTRE
if MODE == "REMETTRE" then
	local root = backupRoot(false)
	if not root then note("[NS] REMETTRE : pas de sauvegarde " .. BK_NAME); return fin() end
	local n = 0
	for _, f in root:GetChildren() do
		for _, s in f:GetChildren() do
			local p = s:GetAttribute("NameSignRetire_Parent")
			note(("[NS] remettre %s -> %s"):format(s:GetFullName(), tostring(p)))
			n += 1
			if not DRY_RUN and p then
				local par = game
				for seg in string.gmatch(p, "[^%.]+") do par = par and par:FindFirstChild(seg) end
				if par and not par:FindFirstChild("NameSign") then
					s:SetAttribute("NameSignRetire_Parent", nil); s:SetAttribute("NameSignRetire_L924", nil); s.Parent = par
				else
					note("[NS]   parent introuvable ou NameSign deja la : laisse en sauvegarde")
				end
			end
		end
	end
	note(("[NS] REMETTRE : %d plaque(s) %s."):format(n, DRY_RUN and "(DRY_RUN, rien bouge)" or "traitees"))
	return fin()
end

-- ======================================================================================= RETIRER
-- (nom de dossier de sauvegarde, PlotDoor)
local cibles = {}
local seen = {}
local function add(label, door)
	if door and not seen[door] then seen[door] = true; cibles[#cibles + 1] = { label = label, door = door } end
end
for _, p in Tags:GetTagged("PlayerPlot") do
	if p:IsDescendantOf(workspace) or p:IsDescendantOf(game:GetService("ReplicatedStorage")) then
		local label = p:IsDescendantOf(workspace) and p.Name or ("Assets_" .. p.Name)
		add(label, p:FindFirstChild("PlotDoor"))
	end
end
-- gabarit d'Assets (au cas ou il n'est pas tague)
local assets = game:GetService("ReplicatedStorage"):FindFirstChild("Assets")
local gab = assets and assets:FindFirstChild("Plots") and assets.Plots:FindFirstChild("PLOT_Shop")
if gab then add("Assets_PLOT_Shop", gab:FindFirstChild("PlotDoor")) end
-- parcelles non taguees nommees PLOT_Shop_nn du hub
local shops = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Hub") and workspace.Map.Hub:FindFirstChild("Shops")
if shops then
	for _, m in shops:GetChildren() do
		if m.Name:match("^PLOT_Shop_%d+$") then add(m.Name, m:FindFirstChild("PlotDoor")) end
	end
end
table.sort(cibles, function(a, b) return a.label < b.label end)

local trouvees = 0
local aDeplacer = {}
for _, c in cibles do
	local ns = c.door:FindFirstChild("NameSign")
	if ns then
		trouvees += 1
		local nd = #ns:GetDescendants()
		local gui = ns:FindFirstChild("LabelGui_Front")
		note(("[NS] %s : %s [%s], %d descendants, LabelGui_Front=%s"):format(c.label, ns:GetFullName(), ns.ClassName, nd, tostring(gui ~= nil)))
		aDeplacer[#aDeplacer + 1] = { c = c, ns = ns }
	else
		note(("[NS] %s : pas de NameSign (deja retiree)."):format(c.label))
	end
end
note(("[NS] %d PlotDoor examinees, %d NameSign trouvee(s)."):format(#cibles, trouvees))

if DRY_RUN then note("[NS] DRY_RUN : rien deplace."); return fin() end

local root = backupRoot(true)
for _, e in aDeplacer do
	local f = root:FindFirstChild(e.c.label)
	if not f then f = Instance.new("Folder"); f.Name = e.c.label; f.Parent = root end
	local orig = e.ns.Parent:GetFullName()
	e.ns:SetAttribute("NameSignRetire_Parent", orig)
	e.ns:SetAttribute("NameSignRetire_L924", DATE)
	if f:FindFirstChild("NameSign") then e.ns.Name = "NameSign_" .. tostring(os.time()) end
	e.ns.Parent = f
	note(("[NS] deplacee : %s -> %s"):format(orig .. ".NameSign", f:GetFullName()))
end
note(("[NS] FAIT : %d plaque(s) rangee(s) dans ServerStorage/MapBackups/%s."):format(#aDeplacer, BK_NAME))
return fin()

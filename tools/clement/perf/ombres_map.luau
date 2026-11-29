--!nocheck
-- ombres_map.luau — audit fps phase 1, demande de Clément (29/11) : « retirer toutes les ombres des éléments hors de la map
-- et des éléments derrière les boutiques ». CastShadow = false seulement là où l'ombre ne peut pas se voir :
--   A. Hors jeu : dans les zones (x > 20), tout ce qui est au-delà de l'arrière des magasins (|z| > 165) ;
--      dans le hub (x < 30), tout ce qui est au-delà des murs de terre (|z| > 286 ou x < −290).
--      Soleil du jeu : de jour ClockTime 14,5, au crépuscule 18,2, soleil côté −x : ces ombres partent vers +x et −z
--      d'au plus 0,26 × la hauteur, elles retombent derrière les magasins, jamais dans la rue.
--   B. Minuscule : une pièce dont tout l'ensemble (elle seule, ou son Model parent s'il n'est pas un grand conteneur)
--      tient dans moins de 3 studs (fleurs, brins d'herbe, produits, canettes) ; un arbre ou un rocher en cubes garde son ombre.
--   (D, derrière les boutiques du hub : essayée puis retirée, l'arrière des boutiques est une pelouse visible.)
--   C. Intérieurs des magasins PNJ : le mobilier sous le plafond (le soleil n'entre que par la vitrine et la porte),
--      sauf ce qui est à moins de 6 studs derrière la façade.
-- Jamais touché : les pièces du contrat (Window, WindowFractured, Shutter, Door, Bounds, SignPart, Ceiling…), toute pièce
-- taguée et tout ce qui est sous un Model tagué autre qu'un magasin PNJ, les boutiques des joueurs (PlayerPlot),
-- ce qui porte un ShelfSlot, la nuit (NightWall, NightLight, NightPatrol), les dossiers « _ ».
-- Mode : _G.OMBRES_APPLIQUER = true pour appliquer (sinon comptage à blanc). La liste des pièces coupées est rangée dans
-- ServerStorage/MapBackups/Map_ombres_coupees_2026-11-29 (StringValues de chemins) pour pouvoir tout remettre.
local CS = game:GetService("CollectionService")
local APPLY = _G.OMBRES_APPLIQUER == true
local MAP = workspace.Map
local CONTRACT = { Window = true, WindowFractured = true, Shutter = true, Door = true, Bounds = true, SignPart = true, Ceiling = true, CeilingFractured = true,
	Floor = true, FloorShop = true, InnerWall_L = true, InnerWall_R = true, InnerWall_B = true, Facade = true, FacadeV2 = true, FacadeNY = true, Roof = true }
local function storeOf(p)
	local a = p.Parent
	while a and a ~= MAP do
		if a:IsA("Model") and CS:HasTag(a, "NPCStore") then return a end
		a = a.Parent
	end
end
local function blocked(p)
	if #CS:GetTags(p) > 0 then return "tag" end
	for _, c in p:GetChildren() do if c:IsA("Attachment") and c.Name:match("^ShelfSlot_") then return "slot" end end
	local a = p.Parent
	while a and a ~= MAP do
		if a.Name:sub(1, 1) == "_" then return "proto" end
		if CONTRACT[a.Name] and storeOf(a) then return "contrat" end
		local tags = CS:GetTags(a)
		if #tags > 0 then
			if CS:HasTag(a, "NPCStore") then break end -- on regarde dedans (mobilier seulement, voir C)
			return "tag " .. tags[1]
		end
		a = a.Parent
	end
	if CONTRACT[p.Name] and storeOf(p) then return "contrat" end
	return nil
end
local function assemblySize(p)
	local par = p.Parent
	if par and par:IsA("Model") and par ~= MAP and #par:GetChildren() <= 40 and not CS:HasTag(par, "NPCStore") then
		local _, s = par:GetBoundingBox()
		return math.max(s.X, s.Y, s.Z)
	end
	return math.max(p.Size.X, p.Size.Y, p.Size.Z)
end
local function zoneName(p)
	local a = p
	while a.Parent and a.Parent ~= MAP do a = a.Parent end
	return a.Name
end
local SHOPS = {}
for _, sh in MAP.Hub.Shops:GetChildren() do if sh:IsA("Model") and sh.Name:match("^PLOT_Shop_%d+$") then table.insert(SHOPS, sh:GetPivot()) end end
local stats, list = {}, {}
local function add(z, k) stats[z] = stats[z] or { A = 0, B = 0, C = 0, D = 0, avant = 0, pieces = 0 } stats[z][k] += 1 end
local n = 0
for _, p in MAP:GetDescendants() do
	if p:IsA("BasePart") then
		local z = zoneName(p)
		stats[z] = stats[z] or { A = 0, B = 0, C = 0, D = 0, avant = 0, pieces = 0 }
		stats[z].pieces += 1
		if p.CastShadow and p.Transparency < 1 then
			stats[z].avant += 1
			if not blocked(p) then
				local pos, s = p.Position, p.Size
				local reason
				local store = storeOf(p)
				if store then
					-- C : mobilier d'un magasin PNJ, loin de la façade (repère du magasin : avant vers −z)
					local r = store:GetPivot():PointToObjectSpace(pos)
					local inInterior = false
					local a = p.Parent while a and a ~= store do if a.Name == "Interior" or a.Name == "InteriorNY" or a.Name == "Reserve" then inInterior = true end a = a.Parent end
					if inInterior and r.Z > -46.5 then reason = "C" end
				elseif z == "Hub" then
					if math.abs(pos.Z) - s.Z / 2 > 286 or pos.X + s.X / 2 < -290 then reason = "A" end
					-- D (derrière les boutiques du hub) : retirée le 29/11 avant application. La capture haute montre que
					-- l'arrière des boutiques est une pelouse ouverte où arbres et falaise posent des ombres visibles.
				elseif z:match("^Zone_") then
					if math.abs(pos.Z) - math.max(s.X, s.Z) / 2 > 165 then reason = "A" end
				end
				if not reason and z ~= "Skyline" then
					local v = s.X * s.Y * s.Z
					if v < 8 and math.max(s.X, s.Y, s.Z) < 3 and assemblySize(p) < 3 then reason = "B" end
				end
				if reason then
					add(z, reason)
					table.insert(list, p:GetFullName())
					if APPLY then p.CastShadow = false end
				end
			end
		end
		n += 1
		if n % 4000 == 0 then task.wait() end
	end
end
local out = { (APPLY and "APPLIQUÉ" or "à blanc") .. " — ombres coupées par zone (A hors jeu, B minuscule, C mobilier sous plafond, D derrière les boutiques du hub) :" }
local tot = { A = 0, B = 0, C = 0, D = 0, avant = 0, pieces = 0 }
local names = {} for k in stats do table.insert(names, k) end table.sort(names)
for _, k in names do
	local s = stats[k]
	for kk in tot do tot[kk] += s[kk] end
	table.insert(out, string.format("%s : %d pièces, ombres %d → %d (A %d, B %d, C %d, D %d)", k, s.pieces, s.avant, s.avant - s.A - s.B - s.C - s.D, s.A, s.B, s.C, s.D))
end
table.insert(out, string.format("TOTAL : %d pièces, ombres %d → %d (A %d, B %d, C %d, D %d)", tot.pieces, tot.avant, tot.avant - tot.A - tot.B - tot.C - tot.D, tot.A, tot.B, tot.C, tot.D))
if APPLY then
	local MB = game.ServerStorage:FindFirstChild("MapBackups")
	local f = MB:FindFirstChild("Map_ombres_coupees_2026-11-29") or Instance.new("Folder")
	f.Name = "Map_ombres_coupees_2026-11-29"
	f:SetAttribute("Note", "Pièces passées de CastShadow true à false par tools/clement/perf/ombres_map.luau ; pour remettre : ombres_remettre.luau")
	local chunk, i = {}, 0
	local function flush()
		if #chunk == 0 then return end
		i += 1
		local sv = Instance.new("StringValue") sv.Name = string.format("Liste_%03d", i) sv.Value = table.concat(chunk, "\n") sv.Parent = f
		chunk = {}
	end
	local len = 0
	for _, path in list do
		table.insert(chunk, path) len += #path + 1
		if len > 150000 then flush() len = 0 end
	end
	flush()
	f.Parent = MB
	table.insert(out, "liste rangée dans " .. f:GetFullName() .. " (" .. i .. " StringValues)")
end
return table.concat(out, "\n")

--!nocheck
-- zone6_04 : RETOUCHES DE TONS de la zone 6 apres la revue de DA de zone6_03 (captures MAP022_023_mise_a_niveau). Aucune piece creee ni deplacee :
--   1. RUE : le damier (pieces Retouche03 plates de la chaussee, |z| < 66) et les dalles du trottoir (Retouches_03/.../Dalle_*) rendaient presque blancs :
--      sable ocre plus fonce (#C8AE86 / #B59A72, dalles #CDB892 / #C3AD86), matiere Limestone (le Marble moucheté faisait du bruit).
--   2. OLYMPUS (magasin Nord) : les colonnes du temple ne se lisaient pas sur le mur de facade de meme ton. Murs de la facade (dossier Facade du magasin,
--      pieces Marble de plus de 12 studs, hors contrat) en pierre ocre #CDB48A Limestone ; colonnes du temple (Olympus_Colonne*) en blanc chaud #F6F0E4 SmoothPlastic.
--   Le mur gris de fin (NextZoneWall, 30 %) n'est pas touche : regle de Clement.
-- MODE "POSER" / "RESTAURER" ; DRY_RUN = true d'abord. Chaque piece touchee garde Z604_OrigColor et Z604_OrigMat. Edit seulement, place DEV.

local MODE = "POSER"
local DRY_RUN = true
local DEV_PLACE_ID = 131580149465482
local XC, ZW = 2203, 120.375

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then note("! place " .. game.PlaceId .. " : DEV seulement"); return fin() end
if game:GetService("RunService"):IsRunning() then note("! Play en cours : Edit seulement"); return fin() end
local CS = game:GetService("CollectionService")
local CH = game:GetService("ChangeHistoryService")
local zone = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Zone_6")
if not zone then note("! Map/Zone_6 absent"); return fin() end

local PROT = { Window = true, WindowFractured = true, Shutter = true, Door = true, Bounds = true, SignPart = true, GuardSpawn = true }
local function protege(p)
	local a = p
	while a and a ~= zone do
		if PROT[a.Name] or a.Name:match("^Shard_") or a.Name:match("^ShelfSlot_") or #CS:GetTags(a) > 0 then return true end
		a = a.Parent
	end
	return false
end

if MODE == "RESTAURER" then
	local n = 0
	local rec = CH:TryBeginRecording("zone6_04 restaurer")
	for _, p in zone:GetDescendants() do
		if p:IsA("BasePart") and p:GetAttribute("Z604_OrigColor") then
			if not DRY_RUN then
				p.Color = p:GetAttribute("Z604_OrigColor")
				local m = p:GetAttribute("Z604_OrigMat"); if m then p.Material = Enum.Material[m] end
				local u = p:GetAttribute("Z604_OrigUPC"); if u ~= nil and p:IsA("UnionOperation") then p.UsePartColor = u end
				p:SetAttribute("Z604_OrigUPC", nil)
				p:SetAttribute("Z604_OrigColor", nil); p:SetAttribute("Z604_OrigMat", nil)
			end
			n += 1
		end
	end
	if rec then CH:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
	note(("RESTAURER%s : %d piece(s)."):format(DRY_RUN and " (a sec)" or "", n))
	return fin()
end

local todo = {} -- { p, Color3, matName }
local vus = {}
local function plan(p, hex, mat) if not vus[p] then vus[p] = true; todo[#todo + 1] = { p, Color3.fromHex(hex), mat } end end
local function lum(c) return 0.299 * c.R + 0.587 * c.G + 0.114 * c.B end

-- 1. rue
local nR, nD = 0, 0
for _, p in zone:GetDescendants() do
	if p:IsA("BasePart") and not protege(p) then
		local y0 = p.Position.Y - p.Size.Y / 2
		if p:GetAttribute("Retouche03") and p:GetAttribute("Color02") and p.Size.Y < 2 and y0 < 1 and math.abs(p.Position.Z) < 66 and math.min(p.Size.X, p.Size.Z) > 2 then
			plan(p, lum(p:GetAttribute("Color02")) > 0.8 and "#C8AE86" or "#B59A72", "Limestone"); nR += 1
		elseif p.Name:match("^Dalle_[NS]_%d%d$") then
			plan(p, (tonumber(p.Name:sub(-2)) % 2 == 0) and "#CDB892" or "#C3AD86", "Limestone"); nD += 1
		end
	end
end
note(("1. rue : %d piece(s) du damier, %d dalle(s) de trottoir."):format(nR, nD))
if nR < 10 then note("! moins de 10 pieces de damier trouvees : rien de la rue ne sera change a tort, verifier les noms") end

-- 2. Olympus : magasin Nord de la zone 6
local oly
for _, st in CS:GetTagged("NPCStore") do
	if st:IsDescendantOf(zone) then
		local b = st:FindFirstChild("Bounds", true)
		local pz = b and b.Position.Z or st:GetPivot().Position.Z
		if pz > 0 then oly = st end
	end
end
local nM, nC = 0, 0
if not oly then note("! magasin Nord (Olympus) introuvable")
else
	local fac = oly:FindFirstChild("Facade", true)
	if not fac then note("! dossier Facade absent dans " .. oly:GetFullName())
	else
		for _, p in fac:GetDescendants() do
			if p:IsA("BasePart") and p.Material == Enum.Material.Marble and not protege(p) and not p.Name:match("Colonne")
				and math.max(p.Size.X, p.Size.Y, p.Size.Z) > 12 and p.Transparency < 0.5 then
				plan(p, "#CDB48A", "Limestone"); nM += 1
			end
		end
	end
	note(("2. Olympus (%s) : %d piece(s) de mur de facade."):format(oly:GetFullName(), nM))
end
for _, p in zone:GetDescendants() do
	if p:IsA("BasePart") and p.Name:match("^Olympus_Colonne") then plan(p, "#F6F0E4", "SmoothPlastic"); nC += 1 end
end
note(("   colonnes du temple : %d piece(s)."):format(nC))
if nC == 0 then note("! aucune piece Olympus_Colonne* : zone6_03 est-il pose ?") end

local deja = 0
for _, t in todo do if t[1]:GetAttribute("Z604_OrigColor") then deja += 1 end end
if deja > 0 then note(("[DEJA] %d piece(s) deja retouchees par zone6_04 : on ne reecrit pas leur couleur d'origine."):format(deja)) end

if DRY_RUN then note(("A SEC : %d piece(s) seraient retouchees. Rien n'a change."):format(#todo)); return fin() end
local rec = CH:TryBeginRecording("zone6_04 tons rue et Olympus")
for _, t in todo do
	local p = t[1]
	if p:GetAttribute("Z604_OrigColor") == nil then
		p:SetAttribute("Z604_OrigColor", p.Color)
		p:SetAttribute("Z604_OrigMat", p.Material.Name)
	end
	p.Color = t[2]
	p.Material = Enum.Material[t[3]]
	if p:IsA("UnionOperation") then
		if p:GetAttribute("Z604_OrigUPC") == nil then p:SetAttribute("Z604_OrigUPC", p.UsePartColor) end
		p.UsePartColor = true
	end
end
if rec then CH:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
note(("ECRIT : %d piece(s) retouchees (Z604_OrigColor / Z604_OrigMat). RESTAURER les remet."):format(#todo))
return fin()

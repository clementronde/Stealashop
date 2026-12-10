--!nocheck
-- zone4_20 : (A) EMPREINTES DE DINOSAURE de la rue de la zone 4 (Map/Zone_4/Z4_Grappes/Rue_Empreintes), d'apres la revue de DA de rue_z4 (captures finales du 10/12) :
-- « plaques brun fonce au premier plan, z-fighting ou empreintes mal posees ». Lecture par rayons depuis la camera de rue_z4 (1008, 6, 0) : ce sont les
-- Empreinte_<n>_Orteil_G/C/D et Empreinte_<n>_Talon. Les orteils ont leur grand cote (Size.Z, 18 a 22) PERPENDICULAIRE a la direction du pied (talon -> orteil) :
-- ils se lisent comme des planches paralleles, pas comme 3 doigts. Correctif : chaque orteil est tourne (lacet seul) pour que son grand cote suive la direction
-- talon -> orteil ; pour que les 3 doigts ne se chevauchent pas pres du talon (faces au meme niveau = z-fighting), chaque orteil est raccourci de 4
-- cote talon (bout exterieur garde). Couleur et hauteur gardees. Aucune piece creee ni detruite.
-- MODE "POSER" / "RESTAURER" ; DRY_RUN = true d'abord. Attributs Z420_OrigCF (CFrame) et Z420_OrigSize (Vector3) pour RESTAURER. Edit seulement, place DEV.

local MODE = "POSER"
local DRY_RUN = true
local DEV_PLACE_ID = 131580149465482

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then note("! place " .. game.PlaceId .. " : DEV seulement"); return fin() end
if game:GetService("RunService"):IsRunning() then note("! Play en cours : Edit seulement"); return fin() end
local CH = game:GetService("ChangeHistoryService")
local z4 = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Zone_4")
local dossier = z4 and z4:FindFirstChild("Rue_Empreintes", true)
if not dossier then note("! Map/Zone_4/.../Rue_Empreintes absent"); return fin() end
local rec = (not DRY_RUN) and CH:TryBeginRecording("zone4_20 " .. MODE) or nil
local function finRec() if rec then CH:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end end

-- B. SALLES DE LA ZONE 1 (Superette, Kiosque) : lumieres plus douces (retour du Chef sur z1_interieur_nord_v6, apres l'Ambient #B8A898).
-- Lecture par rayons : la moitie droite « bleu-gris » est la MEME piece que la gauche (Interior.Ceiling #F7ECD6 et InnerWall_L #F4E4C8, MaterialVariant Studs,
-- aucune Texture, aucun Decal, aucune SurfaceAppearance) ; le sol est FloorShop #BEE8D2 et FloorTiles #F4F4EF. Les teintes viennent de la lumiere :
-- la camera (x 150) est sous les lampes x 148/149 (surexposition jaune-orange du mur gauche et du sol) et la moitie x < 120 ne recoit plus que le ciel.
-- Correctif : Map030c_Lumiere_* 0,6 -> 0,4 ; CeilingLight_* (map030b) 0,9 -> 0,7 ; teinte #FFE2B8 -> #FFEBD2 (moins saturee, sol moins orange).
-- Attributs Z420_OrigB / Z420_OrigC sur chaque PointLight ; RESTAURER les remet.
do
	local z1 = workspace.Map:FindFirstChild("Zone_1")
	local nB = 0
	for _, nom in { "STORE_Z1_Superette", "STORE_Z1_Kiosque" } do
		local st = z1 and z1:FindFirstChild(nom)
		if not st then note("! " .. nom .. " absent") else
			for _, l in st:GetDescendants() do
				if l:IsA("PointLight") and l.Parent and (l.Parent.Name:match("^Map030c_Lumiere_") or l.Parent.Name:match("^CeilingLight")) then
					nB += 1
					if MODE == "RESTAURER" then
						if not DRY_RUN and l:GetAttribute("Z420_OrigB") then
							l.Brightness = l:GetAttribute("Z420_OrigB"); l.Color = l:GetAttribute("Z420_OrigC")
							l:SetAttribute("Z420_OrigB", nil); l:SetAttribute("Z420_OrigC", nil)
						end
					else
						local cible = l.Parent.Name:match("^Map030c_") and 0.4 or 0.7
						if not DRY_RUN then
							if l:GetAttribute("Z420_OrigB") == nil then l:SetAttribute("Z420_OrigB", l.Brightness); l:SetAttribute("Z420_OrigC", l.Color) end
							l.Brightness = cible; l.Color = Color3.fromHex("#FFEBD2")
						end
					end
				end
			end
		end
	end
	note(("B. salles zone 1 : %d PointLight(s) %s (dont les 12 Map030c)."):format(nB, MODE == "RESTAURER" and "remises" or "adoucies"))
end

if MODE == "RESTAURER" then
	local n = 0
	for _, p in dossier:GetDescendants() do
		if p:IsA("BasePart") and typeof(p:GetAttribute("Z420_OrigCF")) == "CFrame" then
			n += 1
			if not DRY_RUN then
				local s0 = p:GetAttribute("Z420_OrigSize"); if typeof(s0) == "Vector3" then p.Size = s0 end
				p.CFrame = p:GetAttribute("Z420_OrigCF"); p:SetAttribute("Z420_OrigCF", nil); p:SetAttribute("Z420_OrigSize", nil)
			end
		end
	end
	finRec()
	note(("RESTAURER%s : %d orteil(s) remis."):format(DRY_RUN and " (a sec)" or "", n))
	return fin()
end

local talons = {}
for _, p in dossier:GetDescendants() do
	local n = p:IsA("BasePart") and p.Name:match("^Empreinte_(%d+)_Talon$")
	if n then talons[n] = p end
end
local nP, nO, deja = 0, 0, 0
for _, p in dossier:GetDescendants() do
	local n, cote = nil, nil
	if p:IsA("BasePart") then n, cote = p.Name:match("^Empreinte_(%d+)_Orteil_(%a+)$") end
	if n then
		local t = talons[n]
		if not t then note("! " .. p:GetFullName() .. " : pas de talon Empreinte_" .. n .. "_Talon")
		else
			local pos = p.Position
			local d = Vector3.new(pos.X - t.Position.X, 0, pos.Z - t.Position.Z)
			if d.Magnitude < 1 then note("! " .. p.Name .. " : orteil sur le talon") else
				d = d.Unit
				-- grand cote = l'axe local le plus long parmi X et Z ; on aligne cet axe sur d (lacet seul, assiette gardee a plat)
				local long = p.Size.Z >= p.Size.X and "Z" or "X"
				local orig = p:GetAttribute("Z420_OrigSize")
				local sz = typeof(orig) == "Vector3" and orig or p.Size
				local L = math.max(sz.X, sz.Z)
				local newSize = long == "Z" and Vector3.new(sz.X, sz.Y, L - 4) or Vector3.new(L - 4, sz.Y, sz.Z)
				local oc = p:GetAttribute("Z420_OrigCF")
				pos = (typeof(oc) == "CFrame" and oc.Position or pos) + d * 2
				local cf
				if long == "Z" then cf = CFrame.lookAt(pos, pos + d) else cf = CFrame.lookAt(pos, pos + Vector3.new(-d.Z, 0, d.X)) end
				local avant = p.CFrame.LookVector
				local ang = math.deg(math.acos(math.clamp(math.abs((long == "Z" and avant or p.CFrame.RightVector):Dot(d)), -1, 1)))
				note(("  %s : grand cote %s, ecart a la direction du pied %.0f deg -> 0."):format(p.Name, long, ang))
				if p:GetAttribute("Z420_OrigCF") then deja += 1 end
				if not DRY_RUN then
					if p:GetAttribute("Z420_OrigCF") == nil then p:SetAttribute("Z420_OrigCF", p.CFrame); p:SetAttribute("Z420_OrigSize", p.Size) end
					p.Size = newSize
					p.CFrame = cf
				end
				nO += 1
			end
		end
	end
end
for _ in talons do nP += 1 end
note(("Empreintes : %d talon(s), %d orteil(s) realigne(s)."):format(nP, nO))
if nO == 0 then note("! aucun orteil Empreinte_<n>_Orteil_* trouve") end
if deja > 0 then note(("[DEJA] %d orteil(s) deja passes : CFrame d'origine gardee."):format(deja)) end
finRec()
note(DRY_RUN and "A SEC : rien n'a change." or "ECRIT.")
return fin()

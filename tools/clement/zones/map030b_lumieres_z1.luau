--!nocheck
-- map030b (suite de map030 v4, d'apres le diagnostic map033) : LUMIERES DES SALLES DE LA ZONE 1 en blanc chaud. Les murs creme y paraissaient rose et lavande :
-- dans le Kiosque, les 4 PointLight des CeilingLight etaient eteintes ; dans la Superette, elles etaient a 0,35 / 30 dans une salle de 112 x 157.
--   - PointLight enfants des pieces CeilingLight* des magasins NPCStore de Map/Zone_1 : Enabled, couleur #FFE2B8, Brightness 0,9, Range 60 (comme les salles des zones 5 et 6).
--   - Rien d'autre : ni Lighting, ni les SpotLight du Kiosque, ni les zones 2 a 6 (zone 2 : navire valide, exclu).
--   - Pour information seulement (rien n'est change) : les grandes pieces horizontales pres du plafond, pour retrouver la moitie de plafond restee lavande.
-- MODE "POSER" / "RESTAURER" ; DRY_RUN = true d'abord. Chaque lumiere garde Map030b_Orig ("enabled;RRGGBB;brightness;range"). Edit seulement, place DEV.

local MODE = "POSER"
local DRY_RUN = true
local DEV_PLACE_ID = 131580149465482
local COUL, BRIGHT, RANGE = Color3.fromHex("#FFE2B8"), 0.9, 60

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then note("! place " .. game.PlaceId .. " : DEV seulement"); return fin() end
if game:GetService("RunService"):IsRunning() then note("! Play en cours : Edit seulement"); return fin() end
local CS = game:GetService("CollectionService")
local CH = game:GetService("ChangeHistoryService")
local z1 = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Zone_1")
if not z1 then note("! Map/Zone_1 absent"); return fin() end

local stores = {}
for _, st in CS:GetTagged("NPCStore") do if st:IsDescendantOf(z1) then stores[#stores + 1] = st end end
note(("%d magasin(s) en zone 1."):format(#stores))
if #stores ~= 2 then note("! 2 magasins attendus en zone 1") end

local rec = (not DRY_RUN) and CH:TryBeginRecording("map030b " .. MODE) or nil
local n, deja = 0, 0
for _, st in stores do
	local nl = 0
	for _, l in st:GetDescendants() do
		if l:IsA("PointLight") and l.Parent and l.Parent.Name:match("^CeilingLight") then
			nl += 1
			local o = l:GetAttribute("Map030b_Orig")
			if MODE == "RESTAURER" then
				if o and not DRY_RUN then
					local e, c, b, r = o:match("^(%a+);(%x+);([%d%.]+);([%d%.]+)$")
					l.Enabled = e == "true"; l.Color = Color3.fromHex(c); l.Brightness = tonumber(b); l.Range = tonumber(r)
					l:SetAttribute("Map030b_Orig", nil)
				end
				if o then n += 1 end
			else
				if o then deja += 1 end
				if not DRY_RUN then
					if not o then l:SetAttribute("Map030b_Orig", ("%s;%s;%.3f;%.2f"):format(tostring(l.Enabled), l.Color:ToHex(), l.Brightness, l.Range)) end
					l.Enabled = true; l.Color = COUL; l.Brightness = BRIGHT; l.Range = RANGE
				end
				n += 1
			end
		end
	end
	note(("  %s : %d PointLight de plafond."):format(st.Name, nl))
	if nl == 0 then note("! " .. st.Name .. " : aucune PointLight sous une piece CeilingLight*") end
	-- information : grandes pieces horizontales pres du plafond (rien n'est change)
	local fl = st:FindFirstChild("FloorShop", true) or st:FindFirstChild("Floor", true)
	local y0 = fl and (fl.Position.Y + fl.Size.Y / 2) or nil
	if y0 then
		local lst = {}
		for _, p in st:GetDescendants() do
			if p:IsA("BasePart") and p.Size.Y < 2 and p.Size.X > 30 and p.Size.Z > 30 and math.abs(p.Position.Y - (y0 + 23.4)) < 3 then
				lst[#lst + 1] = ("%s [%s %s #%s%s]"):format((p:GetFullName():gsub("^Workspace%.Map%.Zone_1%.", "")), p.ClassName, p.Material.Name, p.Color:ToHex(),
					p:GetAttribute("Map030_OrigColor") and ", recolore par map030" or "")
			end
		end
		note(("    plafond (info) : %s"):format(#lst > 0 and table.concat(lst, " ; ") or "aucune grande piece horizontale a 23,4 +- 3 au-dessus du sol"))
	end
end
if rec then CH:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
if deja > 0 then note(("[DEJA] %d lumiere(s) deja passees par map030b : leur valeur d'origine est gardee."):format(deja)) end
note(("%s%s : %d lumiere(s)."):format(MODE, DRY_RUN and " A SEC (rien n'a change)" or " ECRIT", n))
return fin()

--!nocheck
-- map034 : TOIT EPAIS des 2 magasins de la zone 1 (Superette, Kiosque), contre la fuite de soleil dans la salle (lot v2154, z1_interieur_milieu_v7 et nord_v7).
-- Diagnostic (lecture seule, 10/12) : les 10 PointLight de la salle sont symetriques et sans ombre ; plafond, murs et sol sont les memes pieces des deux cotes, sans
-- Texture ni Decal. La moitie +x est chaude et surexposee, la moitie -x bleu-gris, avec une ligne nette a x ~120. Soleil (Lighting:GetSunDirection)
-- = (-0,58 ; 0,76 ; 0,28), mais toute la toiture est couverte par les blocs Volume_Toit (y 50 a 86) : pas de soleil direct. HYPOTHESE (non prouvee) :
-- fuite de la grille d'eclairage de Roblox (cases de 4 studs) a travers le plafond (0,21) et la dalle (1,2), depuis le vide entre la dalle (y 25,2) et les
-- blocs (y 50), ouvert sur la rue au-dessus de la vitrine. Ce script est donc un ESSAI rejouable : poser, refaire les 2 captures ; sans effet, RESTAURER.
-- Correctif : un bloc plein de 4,5 studs pose SUR la dalle de toit (RoofSlab), entre les murs hauts, meme matiere et meme couleur que la dalle. Invisible depuis
-- la rue (murs hauts jusqu'a y 50) ; vu d'en haut, la toiture est seulement 4,5 plus haute. Rien dans Lighting.
-- MODE "POSER" / "RESTAURER" ; DRY_RUN = true d'abord. Edit seulement, place DEV. RESTAURER detruit seulement les pieces Map034_Occulteur.

local MODE = "POSER"
local DRY_RUN = true
local DEV_PLACE_ID = 131580149465482
local EPAISSEUR = 4.5
local NOM = "Map034_Occulteur"

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then note("! place " .. game.PlaceId .. " : DEV seulement"); return fin() end
if game:GetService("RunService"):IsRunning() then note("! Play en cours : Edit seulement"); return fin() end
local CH = game:GetService("ChangeHistoryService")
local z1 = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Zone_1")
if not z1 then note("! Map/Zone_1 absent"); return fin() end
local rec = (not DRY_RUN) and CH:TryBeginRecording("map034 " .. MODE) or nil
local nbad = 0
local function bad(s) nbad += 1; note("! " .. s) end

for _, nom in { "STORE_Z1_Superette", "STORE_Z1_Kiosque" } do
	local st = z1:FindFirstChild(nom)
	if not st then bad(nom .. " absent"); continue end
	local ancien = st:FindFirstChild(NOM, true)
	if MODE == "RESTAURER" then
		note(("%s : %s"):format(nom, ancien and "occulteur retire" or "pas d'occulteur"))
		if ancien and not DRY_RUN then ancien:Destroy() end
		continue
	end
	if ancien then note(("[DEJA] %s : occulteur deja pose, rien a faire."):format(nom)); continue end
	local roof = st:FindFirstChild("Roof") and st.Roof:FindFirstChild("RoofSlab")
	local ceil = st:FindFirstChild("Interior") and st.Interior:FindFirstChild("Ceiling")
	if not (roof and ceil) then bad(nom .. " : Roof/RoofSlab ou Interior/Ceiling absent"); continue end
	-- emprise : celle du plafond (dedans des murs), retrecie de 0,05 ; dessus de la dalle
	local cA, cB = ceil.Position - ceil.Size / 2, ceil.Position + ceil.Size / 2
	local y0 = roof.Position.Y + roof.Size.Y / 2
	local size = Vector3.new(cB.X - cA.X - 0.1, EPAISSEUR, cB.Z - cA.Z - 0.1)
	local cf = CFrame.new((cA.X + cB.X) / 2, y0 + EPAISSEUR / 2, (cA.Z + cB.Z) / 2)
	-- ce qui serait enterre : pieces dont le centre tombe dans le bloc (hors murs et facades, qui le traversent)
	local enterre = {}
	local params = OverlapParams.new()
	for _, q in workspace:GetPartBoundsInBox(cf, size - Vector3.new(0.2, 0.2, 0.2), params) do
		local a, b = q.Position - q.Size / 2, q.Position + q.Size / 2
		local centreDedans = math.abs(q.Position.X - cf.X) < size.X / 2 and math.abs(q.Position.Z - cf.Z) < size.Z / 2 and q.Position.Y > y0 and q.Position.Y < y0 + EPAISSEUR
		if centreDedans and q ~= roof and q.Transparency < 1 then enterre[#enterre + 1] = q:GetFullName():gsub("^Workspace%.Map%.", "") end
	end
	note(("%s : bloc %.1f x %.1f x %.1f, de y %.2f a %.2f, %s %s #%s."):format(nom, size.X, size.Y, size.Z, y0, y0 + EPAISSEUR, roof.Material.Name, roof.MaterialVariant, roof.Color:ToHex()))
	if #enterre > 0 then bad(("%s : %d piece(s) seraient enterrees : %s"):format(nom, #enterre, table.concat(enterre, ", ", 1, math.min(#enterre, 8)))) end
	if not DRY_RUN and #enterre == 0 then
		local p = Instance.new("Part")
		p.Name = NOM
		p.Anchored = true
		p.Size = size
		p.CFrame = cf
		p.Material = roof.Material
		p.MaterialVariant = roof.MaterialVariant
		p.Color = roof.Color
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.CastShadow = true
		p.CanCollide = roof.CanCollide
		p.Parent = roof.Parent
	end
end
if rec then CH:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
note(("%s%s, %d probleme(s)."):format(MODE, DRY_RUN and " A SEC (rien n'a change)" or " ECRIT", nbad))
note("Controle visuel : refaire z1_interieur_milieu_v7 et nord_v7 (memes cameras). Attendu : les deux moitiés du plafond de la meme teinte.")
return fin()

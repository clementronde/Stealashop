--!nocheck
-- MAP-013, script 03 : circuits des temoins (WitnessPaths), points du camion (TruckSpawn) et ContractChecker.
--   - WitnessPaths : un dossier par zone (Map/Zone_N/WitnessPaths), une pièce invisible portant 6 Attachments WitnessPath_01..06 :
--     une boucle sur les deux trottoirs (z = +/-92, entre la chaussee de 128 et les facades), centree sur les magasins.
--     Lu par WitnessService et PasserbyService (le WitnessPaths le plus proche au-dessus du magasin).
--   - TruckSpawn : tag + attribut Zone sur les reperes TruckSpawn_Repere des zones 1 et 3 ; zone 2 : un repere cree (copie de celui de la zone 3).
--     FortuneVaultSpawn : zone 6 seulement, rien a poser ici.
--   - Les NightPatrol et ZoneGate ne sont ni crees ni deplaces : seulement comptes (MAP-012).
--   - Fin : require(ContractChecker).Start(), lu par LogService.MessageOut (lecture seule, lance meme en DRY_RUN).
-- A lancer en Edit dans le DEV, SANS Play, APRES map013_01 et map013_02. DRY_RUN = true par defaut.
-- Garde DEV par PlaceId. Sauvegarde de Map/Zone_2 et Zone_3 inutile (ajouts seulement) : seuls des objets neufs et deux attributs/tags sont poses.
local DRY_RUN = true
local DEV_PLACE_ID = 131580149465482
local STEP = "03"

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP013 %s] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(STEP, game.PlaceId, DEV_PLACE_ID))
	return fin()
end

local Workspace = game:GetService("Workspace")
local CS = game:GetService("ChangeHistoryService")
local CollectionService = game:GetService("CollectionService")
local LogService = game:GetService("LogService")
local ServerScriptService = game:GetService("ServerScriptService")
note(("[MAP013 %s] temoins, camion, controle : %s"):format(STEP, DRY_RUN and "DRY_RUN (ecriture coupee, le ContractChecker tourne quand meme)" or "ECRITURE"))

local map = Workspace:FindFirstChild("Map")
if not map then note("ARRET : Workspace/Map absent."); return fin() end

local STORE_NAMES = {
	[1] = { "STORE_Z1_Superette", "STORE_Z1_Kiosque" },
	[2] = { "STORE_Z2_NavireNord", "STORE_Z2_NavireSud" },
	[3] = { "STORE_Z3_MagasinNord", "STORE_Z3_MagasinSud" },
}
local SIDEWALK_Z = 92 -- milieu du trottoir : chaussee 64 de demi-largeur, facades a 120
local SPAN = 70 -- demi-longueur de la boucle autour des magasins

if not DRY_RUN then CS:SetWaypoint("MAP013 03 avant") end

local issues = 0
local function bad(s) issues += 1; note("  ! " .. s) end

for n = 1, 3 do
	local zf = map:FindFirstChild("Zone_" .. n)
	if not zf then
		bad(("zone %d : Map/Zone_%d absent (script 01 pas lance ?)."):format(n, n))
		continue
	end
	-- centre en x des deux magasins : moyenne des Window
	local sum, c = 0, 0
	for _, sn in STORE_NAMES[n] do
		local st = zf:FindFirstChild(sn, true)
		local w = st and st:FindFirstChild("Window", true)
		if w then
			local x = w:IsA("BasePart") and w.Position.X or w:GetPivot().Position.X
			sum += x
			c += 1
		end
	end
	if c == 0 then
		bad(("zone %d : aucune vitre trouvee, pas de circuit."):format(n))
		continue
	end
	local xc = sum / c
	note(("zone %d : centre des magasins x = %.2f"):format(n, xc))

	-- WitnessPaths
	if zf:FindFirstChild("WitnessPaths") then
		note(("  WitnessPaths deja present en zone %d, laisse tel quel."):format(n))
	else
		local pts = {
			Vector3.new(xc - SPAN, 3, SIDEWALK_Z),
			Vector3.new(xc, 3, SIDEWALK_Z),
			Vector3.new(xc + SPAN, 3, SIDEWALK_Z),
			Vector3.new(xc + SPAN, 3, -SIDEWALK_Z),
			Vector3.new(xc, 3, -SIDEWALK_Z),
			Vector3.new(xc - SPAN, 3, -SIDEWALK_Z),
		}
		note(("  + WitnessPaths : boucle de 6 points, x %.0f a %.0f, trottoirs z = +/-%d"):format(xc - SPAN, xc + SPAN, SIDEWALK_Z))
		if not DRY_RUN then
			local folder = Instance.new("Folder")
			folder.Name = "WitnessPaths"
			local anchor = Instance.new("Part")
			anchor.Name = "Ancre"
			anchor.Anchored = true
			anchor.CanCollide = false
			anchor.CanQuery = false
			anchor.CanTouch = false
			anchor.CastShadow = false
			anchor.Transparency = 1
			anchor.Size = Vector3.new(1, 1, 1)
			anchor.CFrame = CFrame.new(xc, 3, 0)
			anchor.Parent = folder
			for i, p in pts do
				local a = Instance.new("Attachment")
				a.Name = ("WitnessPath_%02d"):format(i)
				a.Visible = false
				a.Parent = anchor
				a.WorldPosition = p
			end
			folder.Parent = zf
		end
	end

	-- TruckSpawn
	local rep = zf:FindFirstChild("TruckSpawn_Repere", true)
	if rep then
		note(("  TruckSpawn : repere existant %s -> tag + Zone = %d"):format(rep:GetFullName(), n))
		if not DRY_RUN then
			CollectionService:AddTag(rep, "TruckSpawn")
			rep:SetAttribute("Zone", n)
		end
	else
		local ref = map:FindFirstChild("Zone_3") and map.Zone_3:FindFirstChild("TruckSpawn_Repere", true)
		if ref then
			note(("  + TruckSpawn : repere cree en (%.1f, 0, 0), copie de celui de la zone 3 (meme taille et meme orientation)"):format(xc))
			if not DRY_RUN then
				local c2 = ref:Clone()
				c2.Name = "TruckSpawn_Repere"
				c2.CFrame = (ref.CFrame - ref.Position) + Vector3.new(xc, ref.Position.Y, 0)
				CollectionService:AddTag(c2, "TruckSpawn")
				c2:SetAttribute("Zone", n)
				c2.Parent = zf
			end
		else
			bad(("zone %d : pas de repere de camion et pas de modele (zone 3) pour en copier un."):format(n))
		end
	end

	-- Comptes a titre d'information
	local nights, gates = 0, 0
	for _, d in zf:GetDescendants() do
		if CollectionService:HasTag(d, "NightPatrol") then nights += 1 end
		if CollectionService:HasTag(d, "ZoneGate") then gates += 1 end
	end
	note(("  NightPatrol dans la zone : %d ; ZoneGate : %d (non touches ici ; ils viennent de MAP-012)"):format(nights, gates))
	local wit = 0
	for _, d in zf:GetDescendants() do
		if d:IsA("Model") and string.sub(d.Name, 1, 11) == "NPC_Witness" then wit += 1 end
	end
	note(("  temoins NPC_Witness presents dans la zone : %d"):format(wit))
end

if not DRY_RUN then CS:SetWaypoint("MAP013 03 apres") end

-- ContractChecker (lecture seule) --------------------------------------------------------------------
note("--- ContractChecker ---")
local lines = {}
local conn = LogService.MessageOut:Connect(function(msg, kind)
	if string.find(msg, "[Contrat]", 1, true) then
		lines[#lines + 1] = { msg = msg, kind = kind }
	end
end)
local mod = ServerScriptService:FindFirstChild("ContractChecker", true)
if not mod then
	conn:Disconnect()
	bad("ContractChecker introuvable dans ServerScriptService.")
else
	local ok, err = pcall(function()
		require(mod).Start()
	end)
	task.wait(0.5)
	conn:Disconnect()
	if not ok then bad("ContractChecker : erreur d'execution : " .. tostring(err)) end
	local red, last = 0, nil
	for _, l in lines do
		local isWarn = l.kind == Enum.MessageType.MessageWarning or l.kind == Enum.MessageType.MessageError
		if isWarn then red += 1 end
		if string.find(l.msg, "Contrat :", 1, true) then last = l.msg end
		if isWarn or string.find(l.msg, "Tags", 1, true) or string.find(l.msg, "Magasin", 1, true) or string.find(l.msg, "STORE_", 1, true) then
			note((isWarn and "  ROUGE/ORANGE " or "  ") .. l.msg)
		end
	end
	note(("lignes [Contrat] lues : %d ; en rouge ou orange : %d ; derniere ligne : %s"):format(#lines, red, last or "(aucune)"))
end
note(("problemes de ce script : %d"):format(issues))
if DRY_RUN then note("DRY_RUN : rien n'a ete ecrit par ce script. Mettre DRY_RUN = false pour poser circuits et points du camion.") end
return fin()

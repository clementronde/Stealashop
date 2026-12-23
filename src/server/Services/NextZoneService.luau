--!strict
-- NextZoneService (serveur ; L-721, Clément et Cantin, 10/12 ; date par défaut : Cantin, 11/12) : lit la date du mur (clé
-- NextZone_UnixTime de ConfigService > 0 : date ponctuelle ; clé négative : « SOON » ; clé absente ou 0 : prochain rendez-vous
-- de la MAJ, Codes.NextUpdateAt, le même que UpdateCountdown) et la pose, en secondes unix, dans l'attribut NextZoneUnix du
-- Workspace (0 = « SOON ») ; NextZoneController (client) écrit le compte à rebours sur le mur NextZoneWall. Le serveur ne
-- touche à aucun texte. Relu toutes les RefreshSeconds s : la date se change sans republier.
-- Interrupteur : Features.NextZoneCountdown (partout) ou NextZoneCountdownDev (jeu DEV et TEST, Config/ProductIds.IsDev),
-- relu à chaque passage (LiveFeatures.Hot). Coupé : l'attribut est retiré, rien d'autre ne change.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Features = require(Shared:WaitForChild("Config"):WaitForChild("Features")) :: any
local ProductIds = require(Shared:WaitForChild("Config"):WaitForChild("ProductIds")) :: any
local Settings = require(Shared:WaitForChild("Config"):WaitForChild("NextZone")) :: any
local Codes = require(Shared:WaitForChild("Config"):WaitForChild("Codes")) :: any

local MAP_END_TAG = "MapEnd" -- L-771 : Contract/Tags
local MAP_END_STASH = "MapEndsOff" -- L-771 : dossier de ServerStorage des fins rangées

local NextZoneService = {}
NextZoneService.Priority = 150

local warned = false

local function enabled(): boolean
	return Features.NextZoneCountdown == true or (Features.NextZoneCountdownDev == true and ProductIds.IsDev == true)
end

-- La date en vigueur (0 = « SOON ») : clé ConfigService positive, sinon (clé absente, 0 ou illisible) le prochain
-- rendez-vous de la MAJ ; clé négative : 0. `now` : secondes unix (os.time() par défaut).
function NextZoneService.ReadUnix(now: number?): number
	local at = if now ~= nil then now else os.time()
	local value: number = Codes.NextUpdateAt(at)
	-- Cantin 17/12 tard : jamais avant Config/NextZone.NotBefore (samedi 26/12 16 h de Paris), tant que cette date n'est pas passée.
	local notBefore = (Settings :: any).NotBefore
	if type(notBefore) == "number" and notBefore > at and value < notBefore then
		value = notBefore
	end
	local ok, snapshot = pcall(function(): any
		return game:GetService("ConfigService"):GetConfigAsync()
	end)
	if ok and snapshot ~= nil then
		local okValue, raw = pcall(function(): any
			return snapshot:GetValue(Settings.ConfigKey)
		end)
		if okValue and type(raw) == "number" and raw == raw then
			if raw > 0 then
				value = raw
			elseif raw < 0 then
				value = 0
			end
		end
	elseif not warned then
		warned = true
		warn(`[NextZoneService] ConfigService illisible ({tostring(snapshot)}) : date par défaut`)
	end
	return value
end

function NextZoneService.Refresh()
	if not enabled() then
		if Workspace:GetAttribute(Settings.UnixAttribute) ~= nil then
			Workspace:SetAttribute(Settings.UnixAttribute, nil)
		end
		return
	end
	Workspace:SetAttribute(Settings.UnixAttribute, NextZoneService.ReadUnix())
end

-- L-771 (12/12, zone 7 « Japan ») : fin du couloir. Chaque fin (tag MapEnd, Contract/Tags : un Model ou un Folder avec
-- NextZoneWall, Collision_Fin et le décor qui ferme la rue, attribut Zone = la zone qu'il ferme) reste dans la map si elle
-- ferme la dernière zone allumée (#Config/Zones : 6, 7 avec Features.Zone7) ; les autres sont rangées dans ServerStorage
-- (dossier MapEndsOff, recréé à chaque serveur), avec tout ce qu'elles contiennent : la zone 7 allumée, le mur de la zone 6
-- s'ouvre et NextZoneController trouve le mur de la zone 7 (le seul NextZoneWall resté dans la map). Une fin sans Zone
-- lisible reste en place (le ContractChecker la signale). Aucune fin taguée : rien ne change (comme avant).
-- Rend le nombre de fins rangées. Modules et services chargés ici (bancs à faux arbre réduit : Start les protège).
function NextZoneService.ApplyMapEnds(lastZone: number?): number
	local CollectionService = game:GetService("CollectionService")
	local ServerStorage = game:GetService("ServerStorage")
	local Zones = require(Shared:WaitForChild("Config"):WaitForChild("Zones")) :: any
	local Attributes = require(Shared:WaitForChild("Contract"):WaitForChild("Attributes")) :: any
	local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find")) :: any
	local last = lastZone or #Zones
	local stash: Instance? = nil
	local moved = 0
	for _, instance in CollectionService:GetTagged(MAP_END_TAG) do
		if not Find.inMap(instance) then
			continue
		end
		local zone = instance:GetAttribute(Attributes.Zone.Name)
		if type(zone) ~= "number" or zone % 1 ~= 0 or zone == last then
			continue
		end
		if stash == nil then
			local existing = ServerStorage:FindFirstChild(MAP_END_STASH)
			if existing == nil then
				local folder = Instance.new("Folder")
				folder.Name = MAP_END_STASH
				folder.Parent = ServerStorage
				existing = folder
			end
			stash = existing
		end
		instance.Parent = stash
		moved += 1
	end
	return moved
end

function NextZoneService.Start()
	local ok, err = pcall(NextZoneService.ApplyMapEnds, Workspace:GetAttribute("MapLastZone") :: any) -- ZoneMapService (L-1019) : dernière zone vraiment posée ; nil : #Zones
	if not ok then
		warn(`[NextZoneService] fins du couloir (MapEnd) : {err}`)
	end
	task.spawn(function()
		while true do
			local ok, err = pcall(NextZoneService.Refresh)
			if not ok and not warned then
				warned = true
				warn(`[NextZoneService] {err}`)
			end
			task.wait(Settings.RefreshSeconds)
		end
	end)
end

return NextZoneService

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

function NextZoneService.Start()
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

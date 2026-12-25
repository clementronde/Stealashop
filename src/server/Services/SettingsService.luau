--!strict
-- SettingsService (L-095 point 2) : réglages du joueur gardés d'une session à l'autre (écran UI_Settings
-- de Clément, SettingsController ; valeurs dans Config/Settings).
--
-- Rôle :
--   - chargement du profil : les réglages sauvegardés (champ facultatif Settings du profil, sans
--     changement de version : absent = réglages par défaut ; un champ invalide reprend sa valeur par
--     défaut, Settings.Sanitize) sont posés en attributs du Player : MusicVolume (lu par
--     MusicController), SfxVolume, VfxEnabled et ClickSound (lus par SettingsController et par les
--     contrôleurs d'effets). Le profil n'est pas réécrit au chargement ;
--   - SaveSettings(music, sfx, vfx, click) : Net a déjà contrôlé la forme (volumes finis de 0 à 1,
--     booléen, texte de 16 caractères au plus) et le débit (Settings.SaveRate par seconde). Le service
--     vérifie que click est l'un des sons de Config/Settings.Clicks ; refusé, rien ne change (une ligne
--     en Studio). Accepté : profil Settings remplacé, attributs remis aux valeurs enregistrées.
-- Rien de sensible : aucune valeur de jeu (argent, stats, raretés) ne dépend des réglages.
-- Cantin 25/12 (Features.UltraPerf) : ULTRA PERFORMANCE et PERFORMANCE MODE jamais allumés ensemble, règle tenue ici aussi
-- (exclusive). Interrupteur coupé : son attribut n'est pas posé et la valeur sauvegardée est gardée.
--
-- API (côté serveur) :
--   SettingsService.Get(player) -> Values?   réglages en vigueur (défaut si rien n'est sauvegardé) ;
--                                            nil si le profil n'est pas chargé

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage.Shared
local Settings = require(Shared.Config.Settings)
local Net = require(Shared.Net.Net)
local LiveFeatures = require(Shared.LiveFeatures)

local DataService = require(script.Parent.DataService)

type Values = Settings.Values

local IS_STUDIO = RunService:IsStudio()

local SettingsService = {}

local function log(message: string)
	if IS_STUDIO then
		print(`[SettingsService] {message}`)
	end
end

-- SettingsFix (Cantin 06/12, Config/Features) : rangées de confort et de performance (Config/Settings.Toggles,
-- HudSizes). Lu à chaque chargement et à chaque sauvegarde ; coupé : ni attribut posé ni valeur changée.
local function fixOn(): boolean
	return LiveFeatures.On("SettingsFix")
end

local function ultraOn(): boolean
	return LiveFeatures.On("UltraPerf")
end

-- PERFORMANCE MODE et ULTRA PERFORMANCE demandés ensemble : celui que le joueur vient d'allumer reste (`ultra` : ce que dit
-- son message ; les deux dans le même message : ULTRA).
local function exclusive(values: Values, ultra: boolean?)
	if values.Perf == true and values.Ultra == true then
		if ultra == true then
			values.Perf = false
		else
			values.Ultra = false
		end
	end
end

local function publish(player: Player, values: Values)
	player:SetAttribute(Settings.MusicAttribute, values.Music)
	player:SetAttribute(Settings.SfxAttribute, values.Sfx)
	player:SetAttribute(Settings.VfxAttribute, values.Vfx)
	player:SetAttribute(Settings.ClickAttribute, values.Click)
	if not fixOn() then
		return
	end
	-- Une rangée jamais réglée n'a pas d'attribut : les lecteurs prennent sa valeur par défaut (Settings.Flag).
	for _, toggle in Settings.Toggles do
		local value = (values :: any)[toggle.Key]
		if value ~= nil and (toggle.Key ~= "Ultra" or ultraOn()) then
			player:SetAttribute(toggle.Attribute, value)
		end
	end
	if values.Hud ~= nil then
		player:SetAttribute(Settings.HudAttribute, values.Hud)
	end
end

function SettingsService.Get(player: Player): Values?
	local data = DataService.Get(player)
	if data == nil then
		return nil
	end
	return Settings.Sanitize(data.Settings)
end

local function onProfileLoaded(player: Player)
	local values = SettingsService.Get(player)
	if values ~= nil and player.Parent ~= nil then
		publish(player, values)
	end
end

local function onSave(
	player: Player,
	music: number,
	sfx: number,
	vfx: boolean,
	click: string,
	perf: boolean?,
	others: boolean?,
	shake: boolean?,
	fov: boolean?,
	flash: boolean?,
	hud: string?,
	ultra: boolean?
)
	if not Settings.IsClick(click) then
		log(`{player.Name} : son de clic « {click} » inconnu, réglages refusés`)
		return
	end
	if hud ~= nil and not Settings.IsHudSize(hud) then
		log(`{player.Name} : taille du HUD « {hud} » inconnue, réglages refusés`)
		return
	end
	local data = DataService.Get(player)
	if data == nil then
		return
	end
	-- SettingsFix : les rangées de confort et de performance déjà enregistrées sont gardées ; elles ne changent que
	-- si l'interrupteur est allumé et que le client les envoie.
	local old = Settings.Sanitize(data.Settings)
	local on = fixOn()
	local function pick(new: any, kept: any): any
		return if on and new ~= nil then new else kept
	end
	local wantedUltra = if on and ultraOn() then ultra else nil
	local values: Values = {
		Music = music,
		Sfx = sfx,
		Vfx = vfx,
		Click = click,
		Perf = pick(perf, old.Perf),
		Others = pick(others, old.Others),
		Shake = pick(shake, old.Shake),
		Fov = pick(fov, old.Fov),
		Flash = pick(flash, old.Flash),
		Hud = pick(hud, old.Hud),
		Ultra = pick(wantedUltra, old.Ultra),
	}
	exclusive(values, wantedUltra)
	data.Settings = values
	publish(player, values)
end

function SettingsService.Init()
	Net.Server.SaveSettings:Connect(onSave)
	DataService.OnProfileLoaded(onProfileLoaded)
end

return SettingsService

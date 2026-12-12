--!strict
-- AdvicePanel (DEV-030 ; liaison L-044 et L-071, point 9) : ce qui est commun aux deux panneaux de
-- conseils, côté client : BB_StoreInfo au-dessus de chaque vitrine (StoreInfoController) et
-- UI_ZoneBanner au passage d'une arche (ZoneBannerController, L-110 ; avant : BB_ZoneGate). Mêmes textes, mêmes nombres (Shared/Format)
-- et mêmes couleurs, pour les mêmes valeurs de Config/Zones (section 4).
--
-- Couleur du texte des dégâts et de la vitesse conseillés, chez le joueur local (5.3 : « verts si le
-- joueur les atteint, orange entre 50 et 99 %, rouges en dessous ») :
--   valeur du joueur ≥ valeur conseillée                                       vert
--   valeur du joueur ≥ Balance.StorePanel.OrangeFrom (50 %) de la conseillée    orange
--   en dessous                                                                 rouge
-- Valeurs du joueur, attributs du Player posés par le serveur :
--   Damage      dégâts d'un coup = arme équipée × aura (ToolService ; rééquilibrage v2, sans la potion) :
--               la « Strength » des panneaux, comparée à Zones[n].AdvisedDamage ;
--   ShownSpeed  Speed affichée = Vitesse × trail (StatsService ; v2), comparée à Zones[n].SpeedRequired
--               (0 en zone 1 : toujours vert). Ce n'est plus une WalkSpeed : la marche en sort par un log
--               (Formulas.WalkSpeed), et un panneau ne change pas de couleur pendant une fuite.
--   Attribut absent (profil pas encore chargé) : 0, donc rouge.
--
-- API (client et serveur : rien n'y dépend du joueur local) :
--   AdvicePanel.template(name) -> BillboardGui?     billboard modèle de Clément, dans
--                                                   ReplicatedStorage/Assets/UI ou un sous-dossier (2.2)
--   AdvicePanel.speedText(zone)                     « Speed 100K » (Format.short ; SpeedRequired)
--   AdvicePanel.strengthText(zone)                  « Strength 120 » : AdvisedDamage, BB_StoreInfo et StoreReqSign (L-108)
--   AdvicePanel.levelOf(value, advised) -> Level    "Green", "Orange" ou "Red"
--   AdvicePanel.levels(player, zone) -> (Level, Level)  dégâts puis vitesse de `player` face à `zone`
--   AdvicePanel.Colors[level] -> Color3
--   AdvicePanel.DamageAttribute, SpeedAttribute  les attributs du Player à suivre (recolorer)
--   AdvicePanel.verticalSpan(object) -> (bas?, haut?)  Y du monde de la boîte d'une pièce ou d'un Model

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = script.Parent:WaitForChild("Config")
local Balance = require(Config:WaitForChild("Balance"))
local Zones = require(Config:WaitForChild("Zones"))
local UI = require(script.Parent:WaitForChild("Contract"):WaitForChild("UI"))
local Format = require(script.Parent:WaitForChild("Format"))

export type Level = "Green" | "Orange" | "Red"

local AdvicePanel = {}

-- Attributs du Player posés par le serveur (mêmes noms dans ToolService et StatsService).
AdvicePanel.DamageAttribute = "Damage"
AdvicePanel.SpeedAttribute = "ShownSpeed"

-- Textes de L-044 (exemples de Clément sur BB_StoreInfo : « Damage 1 », « Speed 16 »).
local SPEED_TEXT = "Speed %s"
-- L-108 point 5 (Clément, 2026-11-12) : sur BB_StoreInfo et StoreReqSign, la même valeur se lit
-- « Strength 1 » (la force requise), et sur UI_ZoneBanner aussi (L-110). (a412 : damageText retiré, plus personne ne dit « Damage »).
local STRENGTH_TEXT = "Strength %s"

-- V0 proposé, absent du doc : couleurs prises dans la planche de style (10.6), à valider par Clément.
-- Vert = celui de l'exemple de Clément sur BB_StoreInfo (#91F630, le vert des prix) ; orange =
-- « améliorations » (#FF8C1A) ; rouge = « fermer » (#E8413C).
AdvicePanel.Colors = {
	Green = Color3.fromHex("#91F630"),
	Orange = Color3.fromHex("#FF8C1A"),
	Red = Color3.fromHex("#E8413C"),
} :: { [Level]: Color3 }

local ORANGE_FROM: number = Balance.StorePanel.OrangeFrom -- 50 % (5.3)

-- Vague 68 (a226, Cantin : « 2M × 2 joueurs ») : la dernière zone se casse à Balance.WindowHP.LastZoneTeamSize
-- joueurs. Son panneau écrit la force d'un joueur suivie de « ×2 players » (texte V0, anglais comme l'UI), et la
-- couleur compare les dégâts du joueur à ceux de l'équipe (force × 2) : un joueur seul au niveau du panneau est
-- orange, jamais vert (vert seulement s'il casse seul, avec Hydraulic Gloves par exemple).
local TEAM_TEXT = " ×%d players"
-- L-771 : la zone 6 garde sa règle à deux quand la zone 7 s'ajoute (Features.Zone7) ; même borne que Config/Zones.
local TEAM_FROM_ZONE = 6
local function teamSize(zone: Zones.Zone): number
	return if zone.Index == #Zones or zone.Index >= TEAM_FROM_ZONE then math.max(1, Balance.WindowHP.LastZoneTeamSize) else 1
end
local function teamSuffix(zone: Zones.Zone): string
	local players = teamSize(zone)
	return if players > 1 then string.format(TEAM_TEXT, players) else ""
end
-- Marge contre les erreurs d'arrondi des nombres à virgule (10 × 1,07 ne donne pas exactement 10,7).
local EPSILON = 1e-9

function AdvicePanel.template(name: string): BillboardGui?
	local current: Instance? = ReplicatedStorage
	for _, segment in UI.BillboardFolder do
		current = if current then current:FindFirstChild(segment) else nil
	end
	local found = if current then current:FindFirstChild(name, true) else nil
	if found and found:IsA("BillboardGui") then
		return found
	end
	return nil
end

-- 03/12 (Cantin : « enlever 2 fois 2 millions, mettre directement 4 millions ») : la dernière zone écrit la force de
-- l'équipe d'un seul nombre (« Strength 4M »), sans « ×2 players » ; les PV de la vitrine et la couleur (comparée à
-- force × LastZoneTeamSize) ne changent pas. teamSuffix reste pour revenir à l'ancien texte.
local _ = teamSuffix
function AdvicePanel.strengthText(zone: Zones.Zone): string
	return string.format(STRENGTH_TEXT, Format.short(zone.AdvisedDamage * teamSize(zone)))
end

function AdvicePanel.speedText(zone: Zones.Zone): string
	return string.format(SPEED_TEXT, Format.short(zone.SpeedRequired))
end

local function levelOf(value: number, advised: number): Level
	if advised <= 0 or value >= advised * (1 - EPSILON) then
		return "Green"
	elseif value >= advised * (ORANGE_FROM - EPSILON) then
		return "Orange"
	end
	return "Red"
end
AdvicePanel.levelOf = levelOf

-- Valeur d'un attribut de `player` ; 0 s'il n'est pas encore posé.
local function playerValue(player: Player, attribute: string): number
	local value = player:GetAttribute(attribute)
	return if type(value) == "number" and value == value then value else 0
end

function AdvicePanel.levels(player: Player, zone: Zones.Zone): (Level, Level)
	local damage: Level = levelOf(playerValue(player, AdvicePanel.DamageAttribute), zone.AdvisedDamage * teamSize(zone))
	local speed: Level = levelOf(playerValue(player, AdvicePanel.SpeedAttribute), zone.SpeedRequired)
	return damage, speed
end

local function boxOf(object: Instance?): (CFrame?, Vector3?)
	if object and object:IsA("BasePart") then
		return object.CFrame, object.Size
	elseif object and object:IsA("Model") then
		return object:GetBoundingBox()
	end
	return nil, nil
end

function AdvicePanel.verticalSpan(object: Instance?): (number?, number?)
	local frame, size = boxOf(object)
	if frame == nil or size == nil then
		return nil, nil
	end
	local half = (
		math.abs(frame.RightVector.Y) * size.X
		+ math.abs(frame.UpVector.Y) * size.Y
		+ math.abs(frame.LookVector.Y) * size.Z
	) / 2
	return frame.Position.Y - half, frame.Position.Y + half
end

return AdvicePanel

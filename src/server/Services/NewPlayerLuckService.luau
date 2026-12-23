--!strict
-- NewPlayerLuckService (L-1021 : Clément, oui de Cantin, 23/12 ; Features.NewPlayerLuck / NewPlayerLuckDev ; valeurs :
-- Config/NewPlayerLuck) : un nouveau joueur a plus de chance sur les colis des rayons de magasin PNJ pendant ses premières
-- minutes de JEU, une seule fois. Rien n'est envoyé au client (ni attribut, ni remote).
--
--   Nouveau : à la première arrivée d'un profil vierge (ni temps de jeu, ni braquage, ni vol), Data.NewPlayerLuck = true. Un
--        profil qui a déjà joué n'est ni marqué ni modifié. RESET d'un admin : la marque part et le temps de la partie en cours
--        est ajouté au profil neuf (DataService.runReleasing) : il n'est plus vierge, la chance ne revient pas.
--   Durée : Lifetime.PlaySeconds + la partie en cours (TelemetryService.GetPlaySeconds) : une reconnexion ne remet rien à zéro et
--        le temps hors du jeu ne compte pas.
--   Où : OpenLuck.NewPlayer, un ×N de plus dans la somme de Shared/LuckP3, lu une fois au début de l'ouverture. Les colis du tuto à
--        contenu ou chance imposés (premier colis, Tutorial.SecondBoxLuck) la remplacent, comme toute autre source.
-- Coupé : ×1, rien d'écrit.
-- Essai (Studio, DEV, TEST) : workspace:SetAttribute("NewPlayerLuckTest", "<joueur>"), barre de commande ou console du serveur :
-- la même chance pendant Seconds s à partir de maintenant, même sur un vieux compte ; profil pas touché.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config.NewPlayerLuck)
local ProductIds = require(Shared.Config.ProductIds)
local LiveFeatures = require(Shared.LiveFeatures)
local OpenLuck = require(Shared.OpenLuck)

local DataService = require(script.Parent.DataService)
local TelemetryService = require(script.Parent.TelemetryService)

local FEATURE = "NewPlayerLuck"

local NewPlayerLuckService = {}

local testUntil: { [Player]: number } = {} -- os.clock() de fin d'un essai

local function onProfileLoaded(player: Player)
	local data = DataService.Get(player)
	if data == nil or not LiveFeatures.On(FEATURE) then
		return
	end
	local lifetime = data.Lifetime
	if lifetime.PlaySeconds == 0 and lifetime.Heists == 0 and lifetime.Steals == 0 then
		data.NewPlayerLuck = true
	end
end

local function factorOf(player: Player): number
	if not LiveFeatures.On(FEATURE) then
		return 1
	end
	local test = testUntil[player]
	if test ~= nil and os.clock() < test then
		return Config.Factor
	end
	local data = DataService.Get(player)
	if data == nil or data.NewPlayerLuck ~= true then
		return 1
	end
	local played = TelemetryService.GetPlaySeconds(player)
	return if played ~= nil and played < Config.Seconds then Config.Factor else 1
end

local function onTestAttribute()
	local value = Workspace:GetAttribute(Config.TestAttribute)
	if value == nil then
		return
	end
	Workspace:SetAttribute(Config.TestAttribute, nil)
	local player = Players:FindFirstChild(tostring(value))
	if player and player:IsA("Player") then
		testUntil[player] = os.clock() + Config.Seconds
		print(`[NewPlayerLuckService] essai : {player.Name}, chance ×{Config.Factor} sur les rayons pendant {Config.Seconds} s`)
	else
		warn(`[NewPlayerLuckService] essai : « {tostring(value)} » : nom d'un joueur présent attendu`)
	end
end

function NewPlayerLuckService.Init()
	OpenLuck.NewPlayer = factorOf
	DataService.OnProfileLoaded(onProfileLoaded)
	Players.PlayerRemoving:Connect(function(player: Player)
		testUntil[player] = nil
	end)
	if RunService:IsStudio() or ProductIds.IsDev then
		Workspace:GetAttributeChangedSignal(Config.TestAttribute):Connect(onTestAttribute)
	end
end

return NewPlayerLuckService

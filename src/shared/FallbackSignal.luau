--!strict
-- FallbackSignal (F-048, chantier de fidélité du 16/12, lot L ; Features.FallbackSignal / FallbackSignalDev) : un repli du
-- code (écran, billboard, modèle ou élément gris construit parce que celui de Clément manque ou est incomplet) se signale
-- dans la sortie, UNE fois par repli et par session, avec la cause et le chemin, sous le préfixe du ContractChecker
-- (« [Contrat] Replis · » : le filtre « [Contrat] » de la sortie les montre avec le rapport). Rien d'affiché à l'écran :
-- aucune interface ne masque le défaut. Un repli retiré parce que l'écran de Clément est arrivé ensuite (rattachement
-- tardif, F-047) se dit aussi, une fois.
-- Interrupteur coupé (PROD) : chaque fonction ne fait rien, les contrôleurs se comportent exactement comme avant.
-- Le ContractChecker lit Known au début d'un Play (Studio) : un écran ou un billboard de la liste absent, ou présent sans
-- ses éléments indispensables (Need), est annoncé avant même que le repli s'affiche.
--
-- API
--   FallbackSignal.On() -> boolean                       l'interrupteur (LiveFeatures.On("FallbackSignal"))
--   FallbackSignal.Report(id, cause, path)               le repli `id` (une ligne de Known) remplace l'asset `path`
--   FallbackSignal.Withdraw(id, path)                    l'asset de Clément `path` est arrivé : le repli `id` est retiré
--   FallbackSignal.Shown() -> { [string]: string }       replis signalés et pas retirés (id → chemin), copie
--   FallbackSignal.Known                                 la liste des replis connus (bancs, ContractChecker)

local FallbackSignal = {}

export type Entry = {
	Id: string, -- clé passée à Report / Withdraw
	File: string, -- fichier qui construit le repli (sous src/)
	Asset: string, -- ce que le code cherche de Clément
	-- Où le chercher : "StarterGui" (écran), "Billboards" (Assets/UI, sous-dossiers compris), "Assets" (modèle ou texture
	-- ailleurs dans ReplicatedStorage), "Element" (élément d'un écran : le ContractChecker ne le contrôle pas seul).
	Where: string,
	Class: string?, -- classe attendue de l'asset (StarterGui, Billboards)
	Need: { string }?, -- éléments sans lesquels le code remplace l'écran entier par son repli (chemins Find.path)
	-- Repli pas encore branché sur ce module, avec la raison (fichier réservé à un autre lot) : le banc lotl1612 l'accepte
	-- sans appel à Report ; à retirer quand le fichier est branché.
	Later: string?,
}

local RESERVED_SHOP = "fichier réservé au lot boutique Robux du 16/12 (à brancher après sa fusion)"
local RESERVED_REWARDS = "fichier réservé au lot Récompenses du 16/12 (à brancher après sa fusion)"
local RESERVED_REVEAL = "fichier réservé au lot ouverture du 16/12 (à brancher après sa fusion)"

local C = "client/Controllers/"

FallbackSignal.Known = {
	-- Écrans (StarterGui, copiés dans le PlayerGui)
	{ Id = "Feedback", File = C .. "FeedbackController.luau", Asset = "UI_Feedback", Where = "StarterGui", Class = "ScreenGui" },
	{
		Id = "Lockpick",
		File = C .. "LockpickController.luau",
		Asset = "UI_Lockpick",
		Where = "StarterGui",
		Class = "ScreenGui",
		Need = { "Dial.Needle", "Dial.Zone", "PressButton" },
	},
	-- Messages : le bandeau gris seulement sans UI_Toast.Stack.Template ni UI_Notify.Template (un seul des deux suffit).
	{ Id = "Notify", File = C .. "NotifyController.luau", Asset = "UI_Toast.Stack.Template ou UI_Notify.Template", Where = "Element" },
	{
		Id = "AdminAnnouncement",
		File = C .. "AdminAnnouncementController.luau",
		Asset = "UI_Announcement",
		Where = "StarterGui",
		Class = "ScreenGui",
		Need = { "Banner.Message" },
	},
	{
		Id = "AnnounceChat",
		File = C .. "AdminAnnouncementController.luau",
		Asset = "UI_AnnounceChat",
		Where = "StarterGui",
		Class = "ScreenGui",
		Need = { "Root", "Root.Line" },
	},
	{ Id = "Announce", File = C .. "AnnounceController.luau", Asset = "UI_Announce", Where = "StarterGui", Class = "ScreenGui", Need = { "Banner.Message" } },
	{ Id = "EventBannerRow", File = C .. "EventBannerController.luau", Asset = "UI_EventBanner.List.Template", Where = "Element" },
	{ Id = "DisguisePicker", File = C .. "DisguiseController.luau", Asset = "UI_FittingRoom", Where = "StarterGui", Class = "ScreenGui" },
	{ Id = "DisguiseTimer", File = C .. "DisguiseController.luau", Asset = "UI_Disguise", Where = "StarterGui", Class = "ScreenGui" },
	{ Id = "TheftAlert", File = C .. "TheftAlertController.luau", Asset = "UI_TheftAlert", Where = "StarterGui", Class = "ScreenGui" },
	{ Id = "Tutorial", File = C .. "TutorialController.luau", Asset = "UI_Tutorial", Where = "StarterGui", Class = "ScreenGui" },
	{ Id = "TutorialInvite", File = C .. "TutorialGuideController.luau", Asset = "UI_PlaceHint", Where = "StarterGui", Class = "ScreenGui" },
	{ Id = "TutorialObjective", File = C .. "TutorialV4Controller.luau", Asset = "UI_TutorialObjective", Where = "StarterGui", Class = "ScreenGui" },
	{ Id = "TutorialGesture", File = C .. "TutorialV4Controller.luau", Asset = "UI_TutorialGesture", Where = "StarterGui", Class = "ScreenGui" },
	{
		Id = "UpgradesList",
		File = C .. "UpgradesListController.luau",
		Asset = "UI_Upgrades",
		Where = "StarterGui",
		Class = "ScreenGui",
		Need = { "List.Template" },
	},
	{ Id = "Offline", File = C .. "OfflineController.luau", Asset = "UI_Offline", Where = "StarterGui", Class = "ScreenGui" },
	{ Id = "Invisible", File = C .. "InvisibleController.luau", Asset = "UI_Invisible", Where = "StarterGui", Class = "ScreenGui" },
	{ Id = "LockTrap", File = C .. "LockTrapController.luau", Asset = "UI_LockTrap", Where = "StarterGui", Class = "ScreenGui", Need = { "Message" } },
	{ Id = "Caught", File = C .. "CatchSceneController.luau", Asset = "UI_Caught", Where = "StarterGui", Class = "ScreenGui" },
	{ Id = "Shatter", File = C .. "ShatterController.luau", Asset = "UI_Shatter", Where = "StarterGui", Class = "ScreenGui" },
	{ Id = "InventoryPotions", File = C .. "InventoryController.luau", Asset = "UI_Inventory.PotionsSection.Cards.Template", Where = "Element" },
	{ Id = "TreadmillTierButton", File = C .. "TreadmillTierButtonController.luau", Asset = "UI_HUD.SpeedBoostButton (et son Label)", Where = "Element" },
	{ Id = "EventPills", File = C .. "EventPillsController.luau", Asset = "UI_EventPills_F2R", Where = "StarterGui", Class = "ScreenGui", Need = { "Pills" } },
	-- Panneau d'administration (ancien écran seulement : rien n'est construit sur l'écran F2R)
	{ Id = "AdminAbuseSection", File = C .. "AdminController.luau", Asset = "UI_Admin.AdminAbuseSection", Where = "Element" },
	{ Id = "AdminAnnounceSection", File = C .. "AdminController.luau", Asset = "UI_Admin.AnnounceSection", Where = "Element" },
	-- Cantin 17/12 tard (AdminAnnounceClear) : bouton de retrait de l'annonce en cours, à poser par Clément (L-963).
	{ Id = "AdminAnnounceClear", File = C .. "AdminController.luau", Asset = "UI_Admin.AnnounceSection.ClearAnnounceButton", Where = "Element" },
	{ Id = "AdminForceSection", File = C .. "AdminController.luau", Asset = "UI_Admin.ForceSection", Where = "Element" },
	{ Id = "AdminRollSection", File = C .. "AdminController.luau", Asset = "UI_Admin.RollSection", Where = "Element" },
	-- Billboards (ReplicatedStorage/Assets/UI)
	{ Id = "HeldIncome", File = C .. "HeldIncomeController.luau", Asset = "BB_HeldIncome", Where = "Billboards", Class = "BillboardGui" },
	{ Id = "WindowHP", File = C .. "NpcGlassController.luau", Asset = "BB_WindowHP", Where = "Billboards", Class = "BillboardGui" },
	{ Id = "DamageNumber", File = C .. "DamageNumberController.luau", Asset = "BB_Damage", Where = "Billboards", Class = "BillboardGui" },
	{ Id = "ShopLockLabel", File = C .. "ShopLockController.luau", Asset = "BB_ShopLock", Where = "Assets", Class = "BillboardGui" },
	{ Id = "AntiTheft", File = C .. "UnboxController.luau", Asset = "BB_AntiTheft", Where = "Billboards", Class = "BillboardGui" },
	{ Id = "TrainBubble", File = C .. "BubbleController.luau", Asset = "BB_TrainBubble", Where = "Billboards", Class = "BillboardGui" },
	{ Id = "TrainBubblePaid", File = C .. "BubbleController.luau", Asset = "BB_TrainBubblePaid", Where = "Billboards", Class = "BillboardGui" },
	{ Id = "ShopInfo", File = C .. "PvPController.luau", Asset = "BB_ShopInfo", Where = "Billboards", Class = "BillboardGui" },
	{ Id = "TruckHP", File = C .. "TruckController.luau", Asset = "BB_TruckHP", Where = "Billboards", Class = "BillboardGui" },
	-- La vitrine de la Fortune prend BB_FortuneHP, sinon BB_TruckHP, sinon une copie de BB_WindowHP.
	{ Id = "FortuneHP", File = C .. "FortuneTowerController.luau", Asset = "BB_FortuneHP", Where = "Element" },
	{ Id = "TutorialTarget", File = C .. "TutorialV4Controller.luau", Asset = "BB_TutorialTarget", Where = "Billboards", Class = "BillboardGui" },
	{ Id = "YourShop", File = C .. "TutorialV4Controller.luau", Asset = "BB_YourShop", Where = "Billboards", Class = "BillboardGui" },
	{ Id = "TutorialSmash", File = C .. "TutorialGuideController.luau", Asset = "BB_SmashHint", Where = "Billboards", Class = "BillboardGui" },
	{ Id = "StoreReqSign", File = C .. "StoreReqSignController.luau", Asset = "StoreReqSign", Where = "Billboards", Class = "Model" },
	-- Modèles et textures
	{ Id = "LockGate", File = C .. "ShopLockGateController.luau", Asset = "WIN_Plot_LockGate", Where = "Assets", Class = "Model" },
	-- Cantin 21/12 (Features.DisplayGlass) : « Element » = dit seulement en jeu, donc jamais tant que l'interrupteur est coupé.
	{ Id = "DisplayGlass", File = "server/Services/DisplayGlassService.luau", Asset = "WIN_Plot_DisplayGlass", Where = "Element" },
	{ Id = "BoxTrail", File = C .. "TruckController.luau", Asset = "FX_BoxTrail", Where = "Assets" },
	{ Id = "WitnessSearchIcon", File = C .. "WitnessController.luau", Asset = "bulle du vigile, icône de recherche", Where = "Element" },
	-- Une ligne par texture : Report("CosmeticTexture:<nom>").
	{ Id = "CosmeticTexture", File = "shared/CosmeticFx.luau", Asset = "Decal FX_Aura_* et FX_Trail_* (Config/Cosmetics)", Where = "Element" },
	-- Pas encore branchés (fichiers réservés à d'autres lots le 16/12)
	{ Id = "ChanceDetails", File = C .. "RobuxShop/ChanceView.luau", Asset = "UI_ChanceDetails", Where = "StarterGui", Later = RESERVED_SHOP },
	{ Id = "TrainingTiers", File = C .. "RobuxShop/TrainingTiers.luau", Asset = "UI_TrainingTiers", Where = "StarterGui", Later = RESERVED_SHOP },
	{ Id = "RobuxSpeedSection", File = C .. "RobuxShopController.luau", Asset = "UI_RobuxShop_v2 (section vitesse)", Where = "Element", Later = RESERVED_SHOP },
	{ Id = "RewardsGift", File = C .. "RewardsController.luau", Asset = "UI_Rewards.GiftPage", Where = "Element", Later = RESERVED_REWARDS },
	{ Id = "RewardsFavorite", File = C .. "RewardsController.luau", Asset = "UI_Rewards (favori)", Where = "Element", Later = RESERVED_REWARDS },
	{ Id = "RevealItem", File = C .. "RevealController.luau", Asset = "Assets/Items/ITM_<Id>", Where = "Assets", Later = RESERVED_REVEAL },
	{ Id = "RevealRig", File = C .. "RevealController.luau", Asset = "rig de la cinématique (Reveal.RigPath)", Where = "Assets", Later = RESERVED_REVEAL },
	{ Id = "UnboxCinemaScreen", File = C .. "Reveal/UnboxCinema.luau", Asset = "écran de l'ouverture (flash, barres)", Where = "Element", Later = RESERVED_REVEAL },
	{ Id = "ChestScreen", File = C .. "Reveal/Chest.luau", Asset = "écran de Chest v5", Where = "Element", Later = RESERVED_REVEAL },
} :: { Entry }

local PREFIX = "[Contrat] Replis ·"

local reported: { [string]: boolean } = {}
local withdrawn: { [string]: boolean } = {}
local shown: { [string]: string } = {}

local function on(): boolean
	local ok, result = pcall(function(): any
		local module = script.Parent:FindFirstChild("LiveFeatures")
		if module == nil then
			return false
		end
		return (require(module :: any) :: any).On("FallbackSignal")
	end)
	return ok and result == true
end

function FallbackSignal.On(): boolean
	return on()
end

-- Une seule ligne par repli et par session, même si le repli est reconstruit (réapparition, nouvelle copie).
function FallbackSignal.Report(id: string, cause: string, path: string)
	if reported[id] or not on() then
		return
	end
	reported[id] = true
	shown[id] = path
	warn(`{PREFIX} {id} : {cause} ({path}) ; le code affiche son repli gris à la place (F-048)`)
end

function FallbackSignal.Withdraw(id: string, path: string)
	if shown[id] == nil or withdrawn[id] or not on() then
		return
	end
	withdrawn[id] = true
	shown[id] = nil
	print(`{PREFIX} {id} : {path} de Clément arrivé, repli du code retiré et écran rebranché`)
end

function FallbackSignal.Shown(): { [string]: string }
	return table.clone(shown)
end

return FallbackSignal

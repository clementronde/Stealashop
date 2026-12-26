--!strict
-- AdminController (vague 29, liaison L-108 point 4 ; client) : le panel admin, écran UI_Admin et bouton
-- UI_HUD.AdminButton de Clément (docs/claude/notes/ui-admin.md). Le serveur (AdminService) décide de tout : qui est
-- admin, chaque commande et chaque argument. Ce contrôleur n'envoie que des Id et des nombres (remote
-- AdminCommand, Config/Admin) et affiche la réponse (AdminResult) dans Root.StatusLabel.
--
--   - AdminButton (caché par Clément) : montré seulement quand le serveur a posé l'attribut IsAdmin = true sur le
--     joueur ; il ouvre et ferme UI_Admin (UI/Motion, groupe ScreenGroup « Menu », Motion.SetCloser). Attribut
--     retiré : bouton caché, écran fermé. Vague 38 (L-135 point 3) : caché aussi tant qu'un autre écran le demande
--     (SetHidden ; PawnShopController pendant le dialogue UI_PawnShop.Dialog, qui passait dessus), remontré ensuite.
--   - Listes (PlayerList, ChoiceList, MutationList, EventList, ZoneList) : une copie du Template caché par entrée,
--     EntryName = le texte, Selected allumé sur l'entrée choisie ; entrées de Shared/AdminLists (Config), joueurs
--     de Players (tenus à jour pendant que l'écran existe).
--   - TargetSection : le joueur choisi est la cible de toutes les actions ; soi-même par défaut (TargetLabel
--     « Target: you »). Joueur parti : retour à soi.
--   - StatsSection et BaseSection : le nombre tapé dans la boîte (« 1.5M », « 2B », « 10,000 » acceptés) part
--     avec la commande du bouton (GiveCash, GiveSpeed, SetTreadmill, SetShopLevel, SetRayons ; GiveStrength et SetBench
--     retirés avec le banc, rééquilibrage v2).
--   - GiveSection : KindRow choisit la sorte (Selected allumé), SearchBox filtre ChoiceList, MutationTitle et
--     MutationList ne sont montrés que pour un objet ; GiveButton envoie GiveItem, GiveBox, GiveAura, GiveTrail,
--     GivePotion ou GiveGamepass.
--   - EventList : un clic lance l'événement (StartEvent) ; ZoneList : un clic téléporte la cible (Teleport).
--   - ResetProfileButton : premier clic, StatusLabel « Click again to confirm » ; second clic dans les
--     RESET_WINDOW s, ResetProfile part avec le mot de confirmation.
--   - ForceSection (a527, Cantin 28/11) : ForceButton envoie ForceNextUnbox avec l'objet et la mutation choisis dans
--     GiveSection (sorte Item) et le poids tapé dans WeightBox (« 10000 », « 10K ») ; ClearButton efface le choix.
--     Absente de l'écran : un repli gris est construit sous GiveSection (seul ajout du code dans l'écran de Clément).
--   - RollSection (Cantin 06/12, Features.UnboxItemRoll ; jeu DEV ou Studio seulement) : RollNaturalButton,
--     RollNormalButton, RollFeintButton posent la variante du défilement d'objets de tes ouvertures (Reveal/RollChoice,
--     local, décoratif, rien n'est envoyé au serveur). Absente : un repli gris construit sous ForceSection.
--   - ContextBar (Cantin 10/12, Features.AdminProdSafety ; attributs AdminEnv et AdminProdRules posés par le serveur) :
--     EnvLabel (« Game: PROD », dit par le serveur), ScopeLabel (« This server · N players »), TargetNameLabel
--     (« Target: @pseudo ») et TargetAvatar (Players:GetUserThumbnailAsync). Absent : un repli gris construit ici, en
--     bas de l'écran. Règles de la PROD en vigueur : les boutons des commandes que le serveur refuserait sont cachés
--     (Visible rendu quand les règles tombent). Attributs absents (interrupteur coupé) : rien ne change.
--   - AdminAbuseSection (Clément et Cantin 11/12, Features.AdminAbuse ; Config/AdminAbuse) : onglet ADMIN ABUSE (bouton de
--     Root.Tabs d'attribut Page = « AdminAbuseSection »). BoostList (un boost par copie du Template), FactorList (×2, ×3,
--     ×5) ou FactorBox (valeur libre), MinutesBox (durée, AdminAbuse.DefaultMinutes si vide), LaunchAllButton (commande
--     AdminAbuse pour TOUS les serveurs), StopAllButton (AdminAbuse.StopId), AbuseStatus (boost en cours, lu dans les
--     attributs du Workspace). Montré seulement quand le serveur a posé AdminAbuseOn = true sur l'admin. Absents : un
--     repli construit ici au style du panneau (copies d'EventList.Template, de CashBox, de GiveButton et de
--     ResetProfileButton), et un onglet copié du premier de Root.Tabs. 12/12 (Cantin : « hyper libre ») : FactorBox
--     accepte n'importe quel facteur permis (« 2.5 », « ×0,5 » ; AdminAbuse.ParseFactor, de MinFactor à MaxFactor),
--     MinutesBox une durée tapée (« 2.5 », « 90m », « 2h », « 1h30 » ; AdminAbuse.ParseMinutes), envoyée telle quelle
--     (le serveur la relit) ; plusieurs boosts à la fois : RunningList (une copie du Template par boost en cours,
--     EntryName « ×3 LUCK · 12:34 left », StopButton = commande AdminAbuse StopOneId de ce seul boost), absente : un repli
--     construit ici dans la section (même de Clément). L-791 (Features.AdminAbuseThemes, attribut AdminAbuseThemesOn posé
--     par le serveur) : ThemeList (un bouton par thème de Config/AdminAbuse.Themes : commande AdminAbuse, text =
--     ThemePrefix .. Id, text2 = MinutesBox ou rien), absente : un repli copié de BoostList.Template en haut de la
--     section ; le thème en cours a son rang dans RunningList (STOP = StopOneId avec ThemeStopId).
--   - AnnounceSection (Cantin 11/12, Features.AdminAnnounce ; Config/AdminAnnounce) : onglet ANNOUNCE (Page =
--     « AnnounceSection »). AnnounceBox (message, 150 caractères), AnnounceCount (« 12 / 150 »), SecondsBox (durée,
--     AdminAnnounce.DefaultSeconds si vide), SendAllButton (remote AdminAnnounce : le serveur filtre et l'envoie à TOUS
--     les serveurs). Montré seulement quand le serveur a posé AdminAnnounceOn = true sur l'admin. Absents : un repli
--     construit ici (copies de CashBox et de GiveButton) et un onglet copié du premier de Root.Tabs.
--   - TargetBoostSection (L-797, Clément 12/12, Features.AdminTargetBoosts ; Config/AdminTarget) : onglet TARGET BOOSTS
--     (Page = « TargetBoostSection »), boosts du joueur ciblé (méga tirage, méga lock, méga force, titre) ; branchée par le
--     module Admin/TargetBoosts (noms, repli gris et onglet de repli : son en-tête). Montrée seulement quand le serveur a
--     posé AdminTargetOn = true sur l'admin.
--   - Panneau v5 (L-856, Clément ; accord de Cantin 14/12 ; Features.AdminPanelV5 / AdminPanelV5Dev ; module Admin/PanelV5) :
--     ABUSE en lignes avec portée THIS SERVER / ALL SERVERS (commande AdminAbuseHere), THEMES en onglet à part, STATS avec les
--     niveaux de base en − / + (BaseSection suit la page de StatsSection, l'onglet de BaseSection est caché), GIVE en un appui
--     sur une carte (avec la mutation choisie ; plus de sorte Aura), état des cartes d'EVENTS, RESET par poste (ResetStat,
--     confirmation en tapant RESET), portée de l'annonce. Bug des deux onglets entourés : l'anneau TabSelected des onglets de
--     Clément suit maintenant l'onglet choisi (avant : seul Selected était allumé ou éteint). Coupé : le panneau d'avant.
--   - Panneau v6 (L-892 point 7 / L-857, Clément 13/12 ; module Admin/PanelV6, panneau v5 allumé) : onglets permis par le serveur
--     (attribut Config/Admin.PanelV6.TabsAttribute), demandes par le remote AdminPanel, réponses AdminPanelData. Sans l'attribut
--     (interrupteurs coupés, pas admin de la liste) : rien de plus.
--   - L-901 (Clément 13/12) : point 1 (Features.AdminEventsTab, module Admin/PanelV7) : onglet unique BoostEventsSection de
--     Clément à la place d'ABUSE, EVENTS et THEMES (leurs onglets cachés) ; sans cette section, rien ne change. Point 3
--     (Features.AdminEventsAllServers) : portée THIS SERVER / ALL SERVERS dans EventsSection, ALL = commande StartEventAll.
--   - L-910 point 8 / L-918 (Features.AdminF2R / AdminF2RDev ; module Admin/PanelF2R) : écran F2R de Clément (v10 : PLAYERS,
--     ANNOUNCE, RESET avec ResetConfirm, STOP, MEGA dans GIVE, sondage en cours) ; rien n'y est construit. ResetProfileButton y
--     ouvre ResetConfirm (Admin/PanelV5) ; un rang de RunningList à StateLabel reçoit le nom et « RUNNING 5:12 » à part.
--   - Lot D du 16/12 (Features.AdminFixes1612 / …Dev ; coupé : comme avant) : ParseNumber lit toutes les lettres de
--     Shared/Format (« 2Qa ») et « 2e15 » ; sorte WEAPON de GIVE (WeaponKindButton, commande GiveWeapon) ; image ItemIcon de
--     chaque carte de GIVE (objets, raretés, armes, trails, gamepasses) ; RunningList : un rang STOP par événement en cours
--     (live, camion, fourgon, Fortune Vault) et STOP d'un thème qui arrête aussi ses boosts.
--   - L-1055 (Features.AdminV16 / AdminV16Dev ; module Admin/PanelV16) : panneau v16 de Clément, UI_Admin_V16 sur ordinateur et
--     UI_Admin_V16_Phone sur téléphone, choisi à chaque ouverture ; coupé, absent ou incomplet : le panneau d'avant.
-- Ce qui est touché dans l'écran de Clément : Enabled, Visible de AdminButton, des Selected, de MutationTitle /
-- MutationList et des copies de Template, les textes de StatusLabel, TargetLabel et EntryName. Écran recréé
-- (ResetOnSpawn) : rebranché, fermé.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Admin = require(Shared:WaitForChild("Config"):WaitForChild("Admin"))
local AdminLists = require(Shared:WaitForChild("AdminLists"))
local LiveEvents = require(Shared:WaitForChild("Config"):WaitForChild("LiveEvents")) -- 10/12 : événements permis en PROD
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
-- F-048 : repli signalé en DEV (Shared/FallbackSignal) ; module absent (faux arbres des bancs) : rien.
local FallbackSignal: any = (function(): any
	local module = Shared:FindFirstChild("FallbackSignal")
	return if module then (require :: any)(module) else { On = function() return false end, Report = function() end, Withdraw = function() end }
end)()
local Motion = require(script.Parent:WaitForChild("UI"):WaitForChild("Motion"))

-- 11/12 : Config/AdminAbuse, protégée (absente d'un faux arbre de banc : pas d'onglet ADMIN ABUSE).
local AdminAbuse: any = (function(): any
	local ok, value = pcall(function(): any
		local module = Shared:WaitForChild("Config"):FindFirstChild("AdminAbuse")
		return if module then (require :: any)(module) else nil
	end)
	return if ok and type(value) == "table" and type(value.Boosts) == "table" then value else nil
end)()

-- 11/12 (Cantin) : Config/AdminAnnounce, protégée (absente d'un faux arbre de banc : pas d'onglet ANNOUNCE).
local AdminAnnounce: any = (function(): any
	local ok, value = pcall(function(): any
		local module = Shared:WaitForChild("Config"):FindFirstChild("AdminAnnounce")
		return if module then (require :: any)(module) else nil
	end)
	return if ok and type(value) == "table" and type(value.Messages) == "table" then value else nil
end)()

-- L-895 : longueur permise d'une annonce = AdminAnnounce.MaxLengthBig allumé (Features.AdminAnnounceBig, ou …Dev dans le jeu DEV,
-- TEST, LAB), MaxLength coupé (comme AdminAnnounceService.MaxLength, lu à chaque appel) ; sans les modules : MaxLength.
local function announceMaxLength(): number
	local base: number = AdminAnnounce.MaxLength
	local ok, big = pcall(function(): boolean
		local config = Shared:WaitForChild("Config")
		local flags = require(config:WaitForChild("Features")) :: any
		if flags.AdminAnnounceBig == true then
			return true
		end
		return flags.AdminAnnounceBigDev == true and (require(config:WaitForChild("ProductIds")) :: any).IsDev == true
	end)
	if ok and big and type(AdminAnnounce.MaxLengthBig) == "number" then
		return AdminAnnounce.MaxLengthBig
	end
	return base
end

-- L-797 (Clément 12/12) : section TargetBoostSection (boosts du joueur ciblé), module Admin/TargetBoosts, protégé (absent
-- d'un faux arbre de banc : pas de section).
local TargetBoosts: any = (function(): any
	local ok, value = pcall(function(): any
		local folder = script.Parent:FindFirstChild("Admin")
		local module = if folder then folder:FindFirstChild("TargetBoosts") else nil
		return if module then (require :: any)(module) else nil
	end)
	return if ok and type(value) == "table" and type(value.Bind) == "function" then value else nil
end)()

-- L-856 : panneau v5 (module Admin/PanelV5), protégé (absent d'un faux arbre de banc : panneau d'avant).
local PanelV5: any = (function(): any
	local ok, value = pcall(function(): any
		local folder = script.Parent:FindFirstChild("Admin")
		local module = if folder then folder:FindFirstChild("PanelV5") else nil
		return if module then (require :: any)(module) else nil
	end)
	return if ok and type(value) == "table" and type(value.On) == "function" then value else nil
end)()

-- L-857 (panneau v6, L-892 point 7) : onglets v6 (module Admin/PanelV6), protégé (absent d'un faux arbre de banc : rien).
local PanelV6: any = (function(): any
	local ok, value = pcall(function(): any
		local folder = script.Parent:FindFirstChild("Admin")
		local module = if folder then folder:FindFirstChild("PanelV6") else nil
		return if module then (require :: any)(module) else nil
	end)
	return if ok and type(value) == "table" and type(value.Bind) == "function" then value else nil
end)()

-- L-901 point 1 : onglet unique des boosts et des événements (module Admin/PanelV7), protégé (absent : onglets d'aujourd'hui).
local PanelV7: any = (function(): any
	local ok, value = pcall(function(): any
		local folder = script.Parent:FindFirstChild("Admin")
		local module = if folder then folder:FindFirstChild("PanelV7") else nil
		return if module then (require :: any)(module) else nil
	end)
	return if ok and type(value) == "table" and type(value.Bind) == "function" then value else nil
end)()

-- L-910 point 8 : écran F2R validé de Clément (module Admin/PanelF2R), protégé (absent : l'ancien écran seul).
local PanelF2R: any = (function(): any
	local ok, value = pcall(function(): any
		local folder = script.Parent:FindFirstChild("Admin")
		local module = if folder then folder:FindFirstChild("PanelF2R") else nil
		return if module then (require :: any)(module) else nil
	end)
	return if ok and type(value) == "table" and type(value.Is) == "function" then value else nil
end)()

-- L-1055 : panneau v16 (module Admin/PanelV16), protégé (absent d'un faux arbre de banc : le panneau d'avant).
local PanelV16: any = (function(): any
	local ok, value = pcall(function(): any
		local folder = script.Parent:FindFirstChild("Admin")
		local module = if folder then folder:FindFirstChild("PanelV16") else nil
		return if module then (require :: any)(module) else nil
	end)
	return if ok and type(value) == "table" and type(value.Pick) == "function" then value else nil
end)()

local function f2rOn(): boolean
	if PanelF2R == nil then
		return false
	end
	local ok, on = pcall(PanelF2R.On)
	return ok and on == true
end

-- L-901 point 1 : pages remplacées par l'onglet unique (AdminAbuseSection, EventsSection, ThemesSection) sur l'écran en cours ;
-- vide sans lui : rien ne change.
local mergedAway: { [string]: boolean } = {}

-- L-856 : interrupteur du panneau v5, lu à chaque appel.
local function v5On(): boolean
	if PanelV5 == nil then
		return false
	end
	local ok, on = pcall(PanelV5.On)
	return ok and on == true
end

-- N9 (Cantin 21/12) : un interrupteur X / XDev lu par PanelV5.FlagOn ; sans le module : coupé.
local function v5Flag(name: string): boolean
	if PanelV5 == nil then
		return false
	end
	local ok, on = pcall(PanelV5.FlagOn, name)
	return ok and on == true
end

-- L-880 : Features.AdminL880 (partout) ou AdminL880Dev (jeu DEV, TEST, LAB), lus à chaque construction ; sans les modules : coupé.
local function l880On(): boolean
	local ok, on = pcall(function(): boolean
		local config = Shared:WaitForChild("Config")
		local flags = require(config:WaitForChild("Features")) :: any
		if flags.AdminL880 == true then
			return true
		end
		return flags.AdminL880Dev == true and (require(config:WaitForChild("ProductIds")) :: any).IsDev == true
	end)
	return ok and on == true
end

-- Lot D du 16/12 : Features.AdminFixes1612 (partout) ou AdminFixes1612Dev (jeu DEV, TEST, LAB), lus à chaque appel ; sans les
-- modules : coupé.
local function fixesOn(): boolean
	local ok, on = pcall(function(): boolean
		local config = Shared:WaitForChild("Config")
		local flags = require(config:WaitForChild("Features")) :: any
		if flags.AdminFixes1612 == true then
			return true
		end
		return flags.AdminFixes1612Dev == true and (require(config:WaitForChild("ProductIds")) :: any).IsDev == true
	end)
	return ok and on == true
end

-- L-880 : vrai si Features.Potions est éteint (seul false éteint, comme Config/Potions.On).
local function potionsOff(): boolean
	local ok, value = pcall(function(): any
		return (require(Shared:WaitForChild("Config"):WaitForChild("Features")) :: any).Potions
	end)
	return ok and value == false
end

type Entry = AdminLists.Entry

-- Une liste de l'écran : son Template et les copies posées.
type List = {
	template: GuiButton,
	copies: { GuiButton },
}

type Screen = {
	gui: ScreenGui,
	connections: { RBXScriptConnection },
	status: TextLabel?,
	targetLabel: TextLabel?,
	chipLabel: TextLabel?, -- 11/12 : pastille de l'en-tête (Header.TargetChip.TargetChipLabel), visible sur tous les onglets
	players: List?,
	choices: List?,
	mutations: List?,
	mutationTitle: GuiObject?,
	search: TextBox?,
	kindButtons: { [string]: GuiButton },
	resetLabel: TextLabel?,
	resetText: string?,
	-- Cantin (10/12, AdminProdSafety) : bandeau de contexte, liste des événements, éléments cachés par les règles de la
	-- PROD (avec leur Visible d'avant, rendu quand les règles tombent).
	bar: Bar?,
	events: List?,
	ruleHidden: { [GuiObject]: boolean },
	targetBoosts: any?, -- L-797 : contexte de la section TargetBoostSection (Admin/TargetBoosts)
	v5: any?, -- L-856 : contexte du panneau v5 (Admin/PanelV5) ; nil coupé
	f2r: boolean, -- L-910 point 8 : écran F2R de Clément (Admin/PanelF2R) : rien n'y est construit
	showTab: ((string) -> ())?, -- L-910 : page d'un onglet (bindTabs)
	mutationButton: GuiObject?, -- L-910 : MutationButton de la maquette (à la place de MutationList)
	v16: any?, -- L-1055 : état du panneau v16 (Admin/PanelV16) ; nil : un autre écran
}

-- Bandeau de contexte (ContextBar de Clément, sinon le repli gris construit ici).
type Bar = {
	frame: GuiObject,
	env: TextLabel?,
	scope: TextLabel?,
	target: TextLabel?,
	avatar: ImageLabel?,
	short: boolean?, -- L-910 : EnvChip de la maquette F2R : l'environnement seul (« DEV »)
}

local SCREEN = "UI_Admin"
local HUD = "UI_HUD"
local HUD_BUTTON = "AdminButton"
local ADMIN_ATTRIBUTE = "IsAdmin"
local RESET_WINDOW = 5 -- V0 : secondes pour le second clic de ResetProfileButton

-- Sortes de GiveSection : bouton de KindRow, liste de AdminLists, commande.
local KINDS: { { button: string, list: string, command: string } } = {
	{ button = "ItemKindButton", list = "Items", command = "GiveItem" },
	-- Vague 52 (a170) : GiveBox donne un objet de la rareté choisie, libre (a158 : plus de colis) ; nom du bouton gardé.
	{ button = "BoxKindButton", list = "Boxes", command = "GiveBox" },
	{ button = "AuraKindButton", list = "Auras", command = "GiveAura" },
	{ button = "TrailKindButton", list = "Trails", command = "GiveTrail" },
	{ button = "PotionKindButton", list = "Potions", command = "GivePotion" },
	{ button = "GamepassKindButton", list = "Gamepasses", command = "GiveGamepass" },
}

-- Lot D du 16/12 (L-935 point 3, Features.AdminFixes1612) : sorte WEAPON de GIVE (commande GiveWeapon), ajoutée à KINDS au
-- branchement de l'écran quand l'interrupteur est allumé ; bouton de Clément GiveSection.KindRow.WeaponKindButton (absent :
-- une ligne dans la sortie, comme les autres sortes). Entrées : les armes de Config/Tools sauf les poings (Fists).
local WEAPON_KIND = { button = "WeaponKindButton", list = "Weapons", command = "GiveWeapon" }

local function optionalShared(path: { string }): any
	local ok, value = pcall(function(): any
		local current: Instance? = Shared
		for _, name in path do
			current = if current then current:FindFirstChild(name) else nil
		end
		return if current and current:IsA("ModuleScript") then (require :: any)(current) else nil
	end)
	return if ok and type(value) == "table" then value else nil
end

local function entriesFor(list: string): { { Id: string, Label: string } }
	if list ~= WEAPON_KIND.list then
		return AdminLists.Entries(list)
	end
	local tools = optionalShared({ "Config", "Tools" })
	local entries: { { Id: string, Label: string } } = {}
	for _, tool in (if tools and type(tools.List) == "table" then tools.List else {}) :: { any } do
		if tool.Id ~= "Fists" then
			table.insert(entries, { Id = tool.Id, Label = tool.DisplayName })
		end
	end
	return entries
end

-- Lot D (L-929 point 1, Clément : « GIVE sans icône d'objet ») : image de la carte de GIVE (ChoiceList.Template.ItemIcon), par
-- les mêmes noms que le reste du jeu : objet ICON_<ItemId>, rareté ICON_BOX_<Rareté>, arme ICON_TOOL_<Id> (Contract/Icons) ;
-- trail = Decal Texture de Config/Cosmetics, gamepass = Decal Icon de Config/Monetization (cherchés dans Assets). nil : rien.
local decalByName: { [string]: string }? = nil
local function decalTexture(name: string): string?
	local known = decalByName
	if known == nil then
		local read: { [string]: string } = {}
		local assets = ReplicatedStorage:FindFirstChild("Assets")
		if assets then
			for _, found in assets:GetDescendants() do
				if found:IsA("Decal") and read[found.Name] == nil and found.Texture ~= "" then
					read[found.Name] = found.Texture
				end
			end
		end
		decalByName = read
		known = read
	end
	return (known :: { [string]: string })[name]
end

local function iconFor(list: string, id: string): string?
	local icons = optionalShared({ "Contract", "Icons" })
	if list == "Items" then
		return if icons then icons.get(id) else nil
	elseif list == "Boxes" then
		return if icons then icons.get("BOX_" .. id) else nil
	elseif list == WEAPON_KIND.list then
		return if icons then icons.get("TOOL_" .. id) else nil
	elseif list == "Trails" or list == "Auras" then
		local cosmetics = optionalShared({ "Config", "Cosmetics" })
		local cosmetic = if cosmetics and type(cosmetics.ById) == "table" then cosmetics.ById[id] else nil
		return if cosmetic and type(cosmetic.Texture) == "string" then decalTexture(cosmetic.Texture) else nil
	elseif list == "Gamepasses" then
		local monetization = optionalShared({ "Config", "Monetization" })
		local pass = if monetization and type(monetization.PassByKey) == "table" then monetization.PassByKey[id] else nil
		return if pass and type(pass.Icon) == "string" then decalTexture(pass.Icon) else nil
	end
	return nil
end

-- Boutons des lignes : boîte lue, commande envoyée.
local ROWS: { { button: string, box: string, command: string } } = {
	{ button = "GiveCashButton", box = "CashBox", command = "GiveCash" },
	{ button = "GiveSpeedButton", box = "SpeedBox", command = "GiveSpeed" },
	{ button = "SetTreadmillButton", box = "TreadmillBox", command = "SetTreadmill" },
	{ button = "SetShopLevelButton", box = "ShopLevelBox", command = "SetShopLevel" },
	{ button = "SetRayonsButton", box = "RayonsBox", command = "SetRayons" },
}

local SUFFIXES: { [string]: number } = { k = 1e3, m = 1e6, b = 1e9, t = 1e12 }

local IS_STUDIO = RunService:IsStudio()

local AdminController = {}

local localPlayer = Players.LocalPlayer
local net: any = nil
local screen: Screen? = nil
local isOpen = false
local target: Player? = nil -- nil = soi
local kindIndex = 1
local choiceId: string? = nil
local mutationId = ""
local resetArmedAt: number? = nil
local nextBox: string? = nil -- L-1055 : dernier « My next box » envoyé de la v16 (objet, mutation, poids tapé)
local hudButton: GuiButton? = nil
local hiddenBy: { [string]: boolean } = {} -- vague 38 : écrans qui cachent AdminButton (SetHidden)
local reported: { [string]: boolean } = {}

local function reportOnce(key: string, message: string)
	if IS_STUDIO and not reported[key] then
		reported[key] = true
		warn(message)
	end
end

-- Nom de l'écran d'un élément, pour ces lignes (L-1055 : UI_Admin, ou un écran de la v16).
local function screenName(object: Instance): string
	local found: Instance? = object
	while found ~= nil and not found:IsA("ScreenGui") do
		found = found.Parent
	end
	return if found then found.Name else SCREEN
end

local function isAdmin(): boolean
	return localPlayer:GetAttribute(ADMIN_ATTRIBUTE) == true
end

-- L-910 point 8 : écran F2R branché, rien n'y est construit (repli gris, onglet copié).
local function noFallback(): boolean
	return screen ~= nil and (screen :: Screen).f2r
end

-- L-910 : un onglet de Root.Tabs (bouton ; Frame aussi sur l'écran F2R, où cinq onglets en sont).
local function isTab(child: Instance): boolean
	return child:IsA("GuiButton") or (noFallback() and child:IsA("GuiObject"))
end

-- L-910 : appui sur un bouton (Motion), ou sur un Frame de l'écran F2R (InputBegan, souris ou doigt).
local frameClicks: { [Instance]: BindableEvent } = setmetatable({}, { __mode = "k" }) :: any
local function pressed(object: GuiObject): RBXScriptSignal
	if object:IsA("GuiButton") then
		return Motion.Activated(object :: GuiButton)
	end
	local known: BindableEvent? = frameClicks[object]
	if known then
		return known.Event
	end
	local made = Instance.new("BindableEvent")
	frameClicks[object] = made
	object.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			made:Fire()
		end
	end)
	return made.Event
end

-- Lot D du 16/12 (L-935 point 3, Clément : « tap a number first » pour 2 Qa) : allumé, toutes les lettres de Shared/Format (K, M,
-- B, T, Qa, Qi, Sx, Sp, Oc, No, Dc, majuscules ou non) et l'écriture scientifique (« 2e15 ») ; le serveur revalide le montant.
local BIG_SUFFIXES: { [string]: number } = {
	k = 1e3, m = 1e6, b = 1e9, t = 1e12, qa = 1e15, qi = 1e18, sx = 1e21, sp = 1e24, oc = 1e27, no = 1e30, dc = 1e33,
}
local function parseBig(clean: string): number?
	local value: number? = nil
	if string.match(clean, "^%d+%.?%d*e%+?%d+$") or string.match(clean, "^%.%d+e%+?%d+$") then
		value = tonumber(clean)
	else
		local digits, suffix = string.match(clean, "^([%d%.]+)(%a*)$")
		local base = if digits then tonumber(digits) else nil
		local factor = if suffix == "" then 1 elseif suffix ~= nil then BIG_SUFFIXES[suffix] else nil
		value = if base ~= nil and factor ~= nil then base * factor else nil
	end
	if value == nil or value ~= value or value >= math.huge then
		return nil
	end
	return value
end

-- « 1.5M » → 1 500 000 ; nil si illisible.
function AdminController.ParseNumber(text: string): number?
	local clean = string.lower((string.gsub(text, "[%s,_%$]", "")))
	if fixesOn() then
		return parseBig(clean)
	end
	local digits, suffix = string.match(clean, "^([%d%.]+)(%a?)$")
	local value = if digits then tonumber(digits) else nil
	if value == nil then
		return nil
	end
	if suffix ~= nil and suffix ~= "" then
		local factor = SUFFIXES[suffix]
		if factor == nil then
			return nil
		end
		value *= factor
	end
	return value
end

------------------------------------------------------------------------------
-- Statut et envoi
------------------------------------------------------------------------------

local function setStatus(text: string)
	local current = screen
	local label = if current then current.status else nil
	if label then
		label.Text = text
	end
end

-- 11/12 (bug Cantin : la pastille du haut restait sur « Target: You ») : le texte de la cible, le même partout
-- (TargetLabel, pastille d'en-tête). Soi : « Target: You » ; sinon « Target: <DisplayName> (@Name) ».
local function targetText(chosen: Player?): string
	if chosen == nil or chosen == localPlayer then
		return "Target: You"
	end
	return `Target: {chosen.DisplayName} (@{chosen.Name})`
end

-- L-918 (v10) : un texte variable inséré dans un RichText ne porte jamais de balise (&, < et > échappés ; & d'abord).
local function richEscape(text: string): string
	local amp = string.gsub(text, "&", "&amp;")
	local lt = string.gsub(amp, "<", "&lt;")
	local gt = string.gsub(lt, ">", "&gt;")
	return gt
end

local refreshPlayers: (Screen) -> ()

local function targetOrNil(): Player?
	local chosen = target
	if chosen ~= nil and chosen.Parent == Players and chosen ~= localPlayer then
		return chosen
	end
	return nil
end

------------------------------------------------------------------------------
-- Sûreté en PROD (Cantin, 10/12 ; Features.AdminProdSafety, Config/Admin.ProdSafety) : le serveur pose sur l'admin
-- l'environnement (EnvAttribute, texte) et les règles de la PROD (RulesAttribute) ; le client ne fait que les montrer
-- (bandeau) et cacher les boutons que le serveur refuserait. Attributs absents (interrupteur coupé) : rien ne change.
------------------------------------------------------------------------------

local SAFETY = Admin.ProdSafety
local BAR_HEIGHT = 40 -- V0 : hauteur du repli gris du bandeau (px)
local AVATAR_SIZE = 36 -- V0 : côté de l'avatar du repli (px)

local function contextEnv(): string?
	local env = localPlayer:GetAttribute(SAFETY.EnvAttribute)
	return if type(env) == "string" then env else nil
end

local function prodRules(): boolean
	return localPlayer:GetAttribute(SAFETY.RulesAttribute) == true
end

-- Ce que le serveur permettrait en PROD (pour l'affichage seulement : le serveur reste seul juge).
local function prodAllows(commandId: string, text: string?): boolean
	local v5 = (Admin :: any).PanelV5
	if v5 ~= nil and table.find(v5.ProdGive, commandId) ~= nil and v5On() then
		return table.find(Admin.UserIds, localPlayer.UserId) ~= nil -- Cantin 14/12 : dons permis en PROD aux admins de la liste
	end
	if commandId == "ResetProfile" and v5Flag("ProdProfileReset") then
		return table.find(Admin.UserIds, localPlayer.UserId) ~= nil -- N9 (Cantin 21/12) : RESET permis en PROD, copie d'abord
	end
	if table.find(SAFETY.Allowed, commandId) == nil then
		return false
	end
	if commandId == "StartEvent" then
		-- 11/12 (AdminWorldEventsOnline) : événements du monde permis, liste posée par le serveur sur l admin.
		local online = localPlayer:GetAttribute((Admin :: any).OnlineEventsAttribute or "AdminOnlineEvents")
		local listed = text ~= nil and type(online) == "string" and table.find(string.split(online, ","), text) ~= nil
		return text ~= nil and (text == Admin.StopLiveEvent or LiveEvents.ById[text] ~= nil or listed)
	end
	return true
end

-- L-1055 point 3 du 26/12 : le serveur accepterait-il cet événement, ici ou (`all`) sur tous les serveurs ? Mêmes règles qu'AdminService :
-- événement live partout ; événement du monde en Studio, sinon s'il est dans la liste que le serveur pose sur l'admin ; à tous les
-- serveurs, seulement Admin.OnlineEvents. Affichage seulement : le serveur reste seul juge.
local function eventShown(id: string, all: boolean): boolean
	if prodRules() and not prodAllows("StartEvent", id) then
		return false
	elseif LiveEvents.ById[id] ~= nil then
		return true
	end
	local online = localPlayer:GetAttribute(Admin.OnlineEventsAttribute)
	local listed = type(online) == "string" and table.find(string.split(online, ","), id) ~= nil
	if all then
		return listed and table.find(Admin.OnlineEvents, id) ~= nil
	end
	return IS_STUDIO or listed
end

local function labelIn(root: Instance, name: string): TextLabel?
	local found = Find.path(root, name)
	return if found and found:IsA("TextLabel") then found :: TextLabel else nil
end

-- ContextBar de Clément (EnvLabel, ScopeLabel, TargetNameLabel, TargetAvatar), sinon un repli gris construit ici, en bas
-- de l'écran (au-dessus du reste de UI_Admin), aux mêmes noms.
local function contextBar(gui: ScreenGui): Bar
	local existing = Find.path(gui, "ContextBar")
	if existing and existing:IsA("GuiObject") then
		local avatar = Find.path(existing, "TargetAvatar")
		local env = labelIn(existing, "EnvLabel")
		local short = false
		if env == nil and noFallback() then
			env = labelIn(existing, "EnvChip") -- L-910 : maquette F2R
			short = env ~= nil
		end
		return {
			frame = existing :: GuiObject,
			short = short,
			env = env,
			scope = labelIn(existing, "ScopeLabel"),
			target = labelIn(existing, "TargetNameLabel"),
			avatar = if avatar and avatar:IsA("ImageLabel") then avatar :: ImageLabel else nil,
		}
	end
	local frame = Instance.new("Frame")
	frame.Name = "ContextBar"
	frame.AnchorPoint = Vector2.new(0.5, 1)
	frame.Position = UDim2.new(0.5, 0, 1, -8)
	frame.Size = UDim2.new(0.6, 0, 0, BAR_HEIGHT)
	frame.ZIndex = 10
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Padding = UDim.new(0.01, 0)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = frame
	local avatar = Instance.new("ImageLabel")
	avatar.Name = "TargetAvatar"
	avatar.Size = UDim2.new(0, AVATAR_SIZE, 0, AVATAR_SIZE)
	avatar.LayoutOrder = 1
	avatar.ZIndex = 10
	avatar.Parent = frame
	local function label(name: string, order: number): TextLabel
		local made = Instance.new("TextLabel")
		made.Name = name
		made.Size = UDim2.new(0.3, 0, 1, 0)
		made.LayoutOrder = order
		made.TextScaled = true
		made.BackgroundTransparency = 1
		made.ZIndex = 10
		made.Text = ""
		made.Parent = frame
		return made
	end
	local bar: Bar = {
		frame = frame,
		env = label("EnvLabel", 2),
		scope = label("ScopeLabel", 3),
		target = label("TargetNameLabel", 4),
		avatar = avatar,
	}
	frame.Parent = gui
	return bar
end

local thumbnails: { [number]: string } = {}

local function updateBar(current: Screen)
	local env = contextEnv()
	local bar = current.bar
	if env == nil then
		-- Interrupteur coupé : pas de bandeau (celui de Clément, s'il existe, est caché).
		local frame = if bar then bar.frame else Find.path(current.gui, "ContextBar")
		if frame and frame:IsA("GuiObject") then
			frame.Visible = false
		end
		return
	end
	if bar == nil then
		if current.v16 ~= nil and Find.path(current.gui, "ContextBar") == nil then
			return -- L-1055 : rien n'est construit dans l'écran v16
		end
		bar = contextBar(current.gui)
		current.bar = bar
	end
	local shown = bar :: Bar
	shown.frame.Visible = true
	if shown.env then
		shown.env.Text = if shown.short then env else `Game: {env}`
	end
	local count = #Players:GetPlayers()
	if shown.scope then
		shown.scope.Text = `This server · {count} player{if count == 1 then "" else "s"}`
	end
	local chosen = targetOrNil() or localPlayer
	if shown.target then
		shown.target.Text = targetText(chosen)
	end
	local avatar = shown.avatar
	if avatar then
		local userId = chosen.UserId
		local cached = thumbnails[userId]
		avatar.Image = cached or ""
		if cached == nil then
			task.spawn(function()
				local ok, image = pcall(function(): any
					return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
				end)
				if ok and type(image) == "string" then
					thumbnails[userId] = image
					if (targetOrNil() or localPlayer).UserId == userId then
						avatar.Image = image
					end
				end
			end)
		end
	end
end

local refreshChoices: (Screen) -> ()
local giveChosen: () -> ()

-- Cache (PROD) ou rend (sinon) un élément selon les règles ; garde son Visible d'avant.
local function ruleHide(current: Screen, object: Instance?, hide: boolean)
	if object == nil or not object:IsA("GuiObject") then
		return
	end
	local gui = object :: GuiObject
	local saved = current.ruleHidden[gui]
	if hide then
		if saved == nil then
			current.ruleHidden[gui] = gui.Visible
		end
		gui.Visible = false
	elseif saved ~= nil then
		current.ruleHidden[gui] = nil
		gui.Visible = saved
	end
end

local function applyRules(current: Screen)
	local rules = prodRules()
	local gui = current.gui
	for _, row in ROWS do
		ruleHide(current, Find.path(gui, row.button), rules and not prodAllows(row.command))
	end
	for _, info in KINDS do
		ruleHide(current, current.kindButtons[info.button], rules and not prodAllows(info.command))
	end
	ruleHide(current, Find.path(gui, "ResetProfileButton"), rules and not prodAllows("ResetProfile"))
	-- Cantin (13/12) : en PROD, plus d'onglet RESET non plus (sa section n'a plus rien à montrer).
	ruleHide(current, Find.path(gui, "Tabs.ResetTab"), rules and not prodAllows("ResetProfile"))
	ruleHide(current, Find.path(gui, "DangerSection.ResetList"), rules and not prodAllows("ResetStat")) -- L-856
	ruleHide(current, Find.path(gui, "ForceSection.ForceButton"), rules and not prodAllows("ForceNextUnbox"))
	ruleHide(current, Find.path(gui, "ForceSection.ClearButton"), rules and not prodAllows("ForceNextUnbox"))
	local events = current.events
	if events then
		for _, copy in events.copies do
			local id = copy:GetAttribute("EntryId")
			ruleHide(current, copy, rules and not prodAllows("StartEvent", if type(id) == "string" then id else nil))
		end
	end
	-- Sorte de GiveSection refusée en PROD : retour à la première sorte permise.
	if rules and not prodAllows(KINDS[kindIndex].command) then
		for index, info in KINDS do
			if prodAllows(info.command) then
				kindIndex = index
				choiceId = nil
				refreshChoices(current)
				break
			end
		end
	end
end

local function send(commandId: string, value: number?, text: string?, text2: string?)
	if net == nil then
		setStatus("Admin remote unavailable.")
		return
	end
	local command = Admin.ById[commandId]
	local who = if command and command.Target then targetOrNil() else nil
	if command and command.Target and target ~= nil and who == nil then
		-- Cible choisie mais partie : ne jamais retomber sur soi sans le dire.
		target = nil
		if screen then
			refreshPlayers(screen)
		end
		setStatus("Target left the server. Back to You.")
		return
	end
	setStatus(Admin.Messages.Sent)
	net.Client.AdminCommand:Fire(commandId, who, value, text, text2)
end

-- Ce qui est choisi dans GiveSection, donné à la cible (GiveButton ; L-856 : aussi un appui sur une carte, panneau v5).
giveChosen = function()
	local kind = KINDS[kindIndex]
	local chosen = choiceId
	if chosen == nil then
		setStatus("Pick something to give first.")
		return
	end
	if kind.list == "Items" and mutationId ~= "" then
		send(kind.command, nil, chosen, mutationId)
	else
		send(kind.command, nil, chosen)
	end
end

------------------------------------------------------------------------------
-- Listes
------------------------------------------------------------------------------

local function listOf(gui: Instance, path: string): List?
	local found = Find.path(gui, path)
	if found == nil or not found:IsA("GuiButton") then
		local name = screenName(gui)
		reportOnce(`list:{name}.{path}`, `[Admin] {name}.{path} introuvable ou pas un bouton : liste vide`)
		return nil
	end
	local template = found :: GuiButton
	template.Visible = false
	return { template = template, copies = {} }
end

local function setSelected(button: GuiObject, on: boolean)
	local selected = button:FindFirstChild("Selected", true)
	if selected and selected:IsA("GuiObject") then
		(selected :: GuiObject).Visible = on
	end
end

-- Remplace les copies de `list` par une par entrée ; `isChosen(id)` allume Selected ; `onClick(id)`.
local function fill(current: Screen, list: List?, entries: { Entry }, isChosen: (string) -> boolean, onClick: (string) -> ())
	if list == nil then
		return
	end
	for _, copy in list.copies do
		copy:Destroy()
	end
	table.clear(list.copies)
	for index, entry in entries do
		local copy = list.template:Clone()
		copy.Name = `Entry_{index}`
		copy.LayoutOrder = index
		local label = copy:FindFirstChild("EntryName", true)
		if label == nil and current.f2r then
			label = copy:FindFirstChild("ItemName", true) -- L-910 : ChoiceList de la maquette F2R
		end
		if label and (label:IsA("TextLabel") or label:IsA("TextButton")) then
			(label :: any).Text = entry.Label
		end
		setSelected(copy, isChosen(entry.Id))
		copy:SetAttribute("EntryId", entry.Id)
		copy.Visible = true
		copy.Parent = list.template.Parent
		table.insert(current.connections, Motion.Activated(copy):Connect(function()
			onClick(entry.Id)
		end))
		table.insert(list.copies, copy)
	end
end

local function repaintSelection(list: List?, isChosen: (string) -> boolean)
	if list == nil then
		return
	end
	for _, copy in list.copies do
		local id = copy:GetAttribute("EntryId")
		setSelected(copy, type(id) == "string" and isChosen(id))
	end
end

-- L-927 (Clément 16/12 : « afficher le nom entier sur deux lignes » ; Features.SmallScreens2212 / …Dev, lu à chaque liste) : sur
-- téléphone, EntryName des cartes de GIVE est trop bas pour deux lignes et le nom était coupé au premier mot. Sur les copies
-- d'un nom de plusieurs mots seulement : l'étiquette monte jusque sous ItemIcon (bas inchangé), interligne 1, texte jusqu'à
-- FULL_NAME_MIN_TEXT px. Le Template de Clément n'est pas touché. Pas d'ItemIcon, ou pas de place dessous : rien.
local FULL_NAME_MIN_TEXT = 6 -- px, V0 (8 dans l'écran : « CHOCOLATE » ne tient pas à 667 px de large)

local function showFullNames(list: List)
	local ok, on = pcall(function(): any
		return (require(Shared:WaitForChild("LiveFeatures")) :: any).On("SmallScreens2212")
	end)
	if not ok or on ~= true then
		return
	end
	for _, copy in list.copies do
		local label = Find.path(copy, "EntryName")
		local icon = Find.path(copy, "ItemIcon")
		if label and label:IsA("TextLabel") and icon and icon:IsA("GuiObject") and string.find(label.Text, "%S%s+%S") then
			local position, size = label.Position, label.Size
			local top = icon.Position.Y.Scale + (1 - icon.AnchorPoint.Y) * icon.Size.Y.Scale
			local anchor = label.AnchorPoint.Y
			local bottom = position.Y.Scale + (1 - anchor) * size.Y.Scale
			local height = bottom - top
			if height > size.Y.Scale then
				label.Size = UDim2.new(size.X.Scale, size.X.Offset, height, size.Y.Offset)
				label.Position = UDim2.new(position.X.Scale, position.X.Offset, top + anchor * height, position.Y.Offset)
				label.TextWrapped = true
				label.LineHeight = 1
				local limit = label:FindFirstChildOfClass("UITextSizeConstraint")
				if limit and limit.MinTextSize > FULL_NAME_MIN_TEXT then
					limit.MinTextSize = FULL_NAME_MIN_TEXT
				end
			end
		end
	end
end

local function chooseTarget(current: Screen, id: string)
	local userId = tonumber(id)
	local chosen: Player? = nil
	for _, player in Players:GetPlayers() do
		if player.UserId == userId then
			chosen = player
		end
	end
	target = if chosen == localPlayer then nil else chosen
	refreshPlayers(current)
end

refreshPlayers = function(current: Screen)
	local chosen = targetOrNil()
	target = chosen
	local text = targetText(chosen)
	if current.targetLabel then
		if current.f2r then
			-- L-918 (v10) : « TARGET : » en vert, le pseudo en blanc (RichText de l'écran)
			local name = richEscape((chosen or localPlayer).Name)
			current.targetLabel.Text = `TARGET :<font color="#FFFFFF"> {name}{if chosen == nil then " (you)" else ""}</font>`
		else
			current.targetLabel.Text = text
		end
	end
	if current.v16 ~= nil then
		PanelV16.PaintTarget(current.v5) -- L-1055 : la v16 n'écrit que le nom de la cible
	elseif current.chipLabel then
		current.chipLabel.Text = text
	end
	local entries: { Entry } = { { Id = tostring(localPlayer.UserId), Label = `{localPlayer.Name} (you)` } }
	for _, player in Players:GetPlayers() do
		if player ~= localPlayer then
			table.insert(entries, { Id = tostring(player.UserId), Label = player.Name })
		end
	end
	local selectedId = tostring(if chosen then chosen.UserId else localPlayer.UserId)
	if current.v16 ~= nil then
		entries = PanelV16.PlayerEntries(current.v5) -- L-1055 : PlayerSearchBox
	end
	fill(current, current.players, entries, function(id: string): boolean
		return id == selectedId
	end, function(id: string)
		chooseTarget(current, id)
		if current.v16 ~= nil then
			PanelV16.CloseDrawers(current.v5)
		end
	end)
	if current.v16 ~= nil and current.players then
		PanelV16.PaintPlayers(current.players.copies)
	end
	updateBar(current) -- 10/12 : cible et nombre de joueurs du bandeau
end

refreshChoices = function(current: Screen)
	local kind = KINDS[kindIndex]
	for index, info in KINDS do
		local button = current.kindButtons[info.button]
		if button then
			setSelected(button, index == kindIndex)
		end
	end
	if current.v16 ~= nil then
		PanelV16.PaintKind(current.v5, current.kindButtons, kind.button)
	end
	local isItem = kind.list == "Items"
	if current.mutationTitle then
		(current.mutationTitle :: GuiObject).Visible = isItem
	end
	local mutationFrame = if current.mutations then current.mutations.template.Parent else nil
	if mutationFrame and mutationFrame:IsA("GuiObject") then
		mutationFrame.Visible = isItem
	end
	if current.mutationButton then
		(current.mutationButton :: GuiObject).Visible = isItem -- L-910 : comme MutationList
	end
	local query = string.lower(if current.search then current.search.Text else "")
	local entries: { Entry } = {}
	for _, entry in entriesFor(kind.list) do -- Lot D : armes (WEAPON) en plus d'AdminLists
		if query == "" or string.find(string.lower(entry.Label), query, 1, true) or string.find(string.lower(entry.Id), query, 1, true) then
			table.insert(entries, entry)
		end
	end
	local function isChosen(id: string): boolean
		return id == choiceId
	end
	local function writeChoice() -- L-1055 : « Selected: … » de la v16
		if current.v16 == nil then
			return
		end
		local name: string? = nil
		for _, entry in entriesFor(kind.list) do
			if entry.Id == choiceId then
				name = entry.Label
			end
		end
		local items = if isItem and choiceId then optionalShared({ "Config", "Items" }) else nil
		PanelV16.PaintChoice(current.v5, name, if items then items.ById[choiceId] else nil)
	end
	writeChoice()
	fill(current, current.choices, entries, isChosen, function(id: string)
		choiceId = id
		writeChoice()
		repaintSelection(current.choices, isChosen)
		if current.v5 ~= nil and v5On() and current.v16 == nil then
			giveChosen() -- L-856 : un appui sur une carte donne tout de suite ; v16 : elle choisit, « Give to » donne
		end
	end)
	-- Lot D (L-929 point 1) : l'icône de chaque carte (ItemIcon), quand elle existe ; sinon l'image de la maquette reste.
	local choices = current.choices
	if choices then
		showFullNames(choices)
	end
	if choices and current.v16 ~= nil then -- L-1055 : la couleur de la rareté
		local items = if isItem then optionalShared({ "Config", "Items" }) else nil
		PanelV16.PaintChoices(choices.copies, function(id: string): string?
			if kind.list == "Boxes" then
				return id
			end
			local item = if items then items.ById[id] else nil
			return if item then item.Rarity else nil
		end)
	end
	if choices and fixesOn() then
		for _, copy in choices.copies do
			local id = copy:GetAttribute("EntryId")
			local icon = Find.path(copy, "ItemIcon")
			local image = if type(id) == "string" then iconFor(kind.list, id) else nil
			if (image ~= nil or current.v16 ~= nil) and icon and (icon:IsA("ImageLabel") or icon:IsA("ImageButton")) then
				(icon :: any).Image = image or "" -- L-1055 : jamais l'image d'exemple de la v16
			end
		end
	end
end

------------------------------------------------------------------------------
-- Écran
------------------------------------------------------------------------------

local function close()
	isOpen = false
	local current = screen
	if current then
		if current.v16 ~= nil then
			PanelV16.Reset(current.v5)
		end
		Motion.Close(current.gui)
	end
end

local function onActivated(current: Screen, path: string, handler: () -> ())
	local found = Find.path(current.gui, path)
	if found == nil or not found:IsA("GuiButton") then
		local name = screenName(current.gui)
		reportOnce(`button:{name}.{path}`, `[Admin] {name}.{path} introuvable ou pas un bouton : pas branché`)
		return
	end
	table.insert(current.connections, Motion.Activated(found :: GuiButton):Connect(function()
		handler()
	end))
end

local function textBox(gui: Instance, name: string): TextBox?
	local found = Find.path(gui, name)
	return if found and found:IsA("TextBox") then found :: TextBox else nil
end

-- a527 : ForceSection de Clément, sinon un repli gris construit ici (une fois par écran), juste après GiveSection :
-- WeightBox, ForceButton, ClearButton (contrat : Contract/UI, éléments facultatifs). nil sans GiveSection où le poser.
local function forceSection(gui: ScreenGui): Instance?
	local existing = Find.path(gui, "ForceSection")
	if existing or noFallback() then
		return existing
	end
	local give = Find.path(gui, "GiveSection")
	local parent = if give then give.Parent else nil
	if give == nil or parent == nil or not give:IsA("GuiObject") then
		reportOnce("force", `[Admin] {SCREEN}.GiveSection introuvable : ForceSection pas construite`)
		return nil
	end
	FallbackSignal.Report("AdminForceSection", "section absente : section grise du code", `PlayerGui.{SCREEN}.ForceSection`)
	local section = Instance.new("Frame")
	section.Name = "ForceSection"
	section.BackgroundTransparency = 1
	section.Size = UDim2.new(1, 0, 0, 0)
	section.AutomaticSize = Enum.AutomaticSize.Y
	section.LayoutOrder = (give :: GuiObject).LayoutOrder + 1
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.Padding = UDim.new(0.02, 0)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = section
	local function cell(class: string, name: string, text: string, order: number): GuiObject
		local object = Instance.new(class :: any) :: any
		object.Name = name
		object.Size = UDim2.new(0.3, 0, 0, 44) -- 44 px : hauteur minimale d'un bouton sur téléphone
		object.LayoutOrder = order
		object.TextScaled = true
		object.Text = text
		object.Parent = section
		return object
	end
	local box = cell("TextBox", "WeightBox", "", 1) :: any
	box.PlaceholderText = "kg (10000, 10K)"
	box.ClearTextOnFocus = false
	cell("TextButton", "ForceButton", "Force next box", 2)
	cell("TextButton", "ClearButton", "Clear", 3)
	section.Parent = parent
	return section
end

-- Cantin 06/12 (Features.UnboxItemRoll, aperçu) : variante du défilement d'objets imposée aux ouvertures de l'admin
-- (Reveal/RollChoice, purement local et décoratif : ni remote, ni argent, ni tirage, ni résultat). Seulement dans le jeu
-- DEV (Config/ProductIds.IsDev, jeu TEST compris) ou en Studio, interrupteur allumé. Boutons : variante, texte.
local ROLL_MODES: { { button: string, mode: string, text: string } } = {
	{ button = "RollNaturalButton", mode = "Natural", text = "Roll: natural" },
	{ button = "RollNormalButton", mode = "Normal", text = "Roll: normal" },
	{ button = "RollFeintButton", mode = "Feint", text = "Roll: feint" },
}

local function rollChoice(): any
	local folder = script.Parent:FindFirstChild("Reveal")
	local module = if folder then folder:FindFirstChild("RollChoice") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end

local function rollAllowed(): boolean
	local ok, on = pcall(function(): boolean
		local config = Shared:WaitForChild("Config")
		local Features = require(config:WaitForChild("Features")) :: any
		local ProductIds = require(config:WaitForChild("ProductIds")) :: any
		local dev = ProductIds.IsDev == true
		if not (dev or IS_STUDIO) then
			return false
		end
		return Features.UnboxItemRoll == true or (Features.UnboxItemRollDev == true and dev)
	end)
	return ok and on == true
end

-- RollSection de Clément, sinon un repli gris construit ici (une fois par écran), juste après ForceSection (ou
-- GiveSection). nil hors DEV et Studio, interrupteur coupé, ou sans section où la poser.
local function rollSection(gui: ScreenGui): Instance?
	if not rollAllowed() then
		return nil
	end
	local existing = Find.path(gui, "RollSection")
	if existing or noFallback() then
		return existing
	end
	local after = Find.path(gui, "ForceSection") or Find.path(gui, "GiveSection")
	local parent = if after then after.Parent else nil
	if after == nil or parent == nil or not after:IsA("GuiObject") then
		reportOnce("roll", `[Admin] {SCREEN}.ForceSection introuvable : RollSection pas construite`)
		return nil
	end
	FallbackSignal.Report("AdminRollSection", "section absente : section grise du code", `PlayerGui.{SCREEN}.RollSection`)
	local section = Instance.new("Frame")
	section.Name = "RollSection"
	section.BackgroundTransparency = 1
	section.Size = UDim2.new(1, 0, 0, 0)
	section.AutomaticSize = Enum.AutomaticSize.Y
	section.LayoutOrder = (after :: GuiObject).LayoutOrder + 1
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.Padding = UDim.new(0.02, 0)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = section
	for order, info in ROLL_MODES do
		local button = Instance.new("TextButton")
		button.Name = info.button
		button.Size = UDim2.new(0.3, 0, 0, 44) -- 44 px : hauteur minimale d'un bouton sur téléphone
		button.LayoutOrder = order
		button.TextScaled = true
		button.Text = info.text
		button.Parent = section
	end
	section.Parent = parent
	return section
end

------------------------------------------------------------------------------
-- Admin abuse (Clément et Cantin, 11/12 ; Features.AdminAbuse, Config/AdminAbuse, AdminAbuseService)
------------------------------------------------------------------------------

local ABUSE_SECTION = "AdminAbuseSection"
local ABUSE_TAB = "AdminAbuseTab"
local ABUSE_ROW_HEIGHT = 44 -- px : hauteur minimale d'un bouton sur téléphone
local abuseBoost: string? = nil -- boost choisi (le premier de Config/AdminAbuse par défaut)
local abuseFactor: number? = nil -- multiplicateur choisi dans FactorList (FactorBox l'emporte s'il est rempli)

local function abuseOn(): boolean
	return AdminAbuse ~= nil and localPlayer:GetAttribute(AdminAbuse.OnAttribute) == true
end

-- Texte d'un bouton copié : le sien (TextButton) et celui de ses étiquettes.
local function setButtonText(button: Instance, text: string)
	if button:IsA("TextButton") then
		button.Text = text
	end
	for _, child in button:GetDescendants() do
		if child:IsA("TextLabel") or child:IsA("TextButton") then
			(child :: any).Text = text
		end
	end
end

-- Copie de `path` dans l'écran (style du panneau) si c'est un `class`, renommée ; sinon un objet neuf de `newClass`.
local function copyOr(gui: Instance, path: string, class: string, newClass: string, name: string): any
	local found = Find.path(gui, path)
	local made: any = if found and found:IsA(class) then found:Clone() else Instance.new(newClass :: any)
	made.Name = name
	made.Visible = true
	return made
end

-- Repli de AdminAbuseSection, au style du panneau : dans Root.Body (sinon à côté de GiveSection). nil sans place.
local function buildAbuseSection(gui: ScreenGui): Instance?
	local body = Find.path(gui, "Body")
	local give = Find.path(gui, "GiveSection")
	local parent = body or (if give then give.Parent else nil)
	if parent == nil then
		reportOnce("abuse", `[Admin] {SCREEN}.Body introuvable : {ABUSE_SECTION} pas construite`)
		return nil
	end
	local section = Instance.new("Frame")
	section.Name = ABUSE_SECTION
	section.BackgroundTransparency = 1
	section.Size = UDim2.new(1, 0, 0, 0)
	section.AutomaticSize = Enum.AutomaticSize.Y
	section.LayoutOrder = 1000
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = section
	local order = 0
	local function place(object: GuiObject)
		order += 1
		object.LayoutOrder = order
		object.Parent = section
	end
	local function title(name: string, text: string)
		local label = Instance.new("TextLabel")
		label.Name = name
		label.BackgroundTransparency = 1
		label.Size = UDim2.new(1, 0, 0, 28)
		label.TextScaled = true
		label.Text = text
		place(label)
	end
	local function list(name: string)
		local frame = Instance.new("Frame")
		frame.Name = name
		frame.BackgroundTransparency = 1
		frame.Size = UDim2.new(1, 0, 0, 0)
		frame.AutomaticSize = Enum.AutomaticSize.Y
		local grid = Instance.new("UIGridLayout")
		grid.CellSize = UDim2.new(0.31, 0, 0, ABUSE_ROW_HEIGHT)
		grid.CellPadding = UDim2.new(0.02, 0, 0, 6)
		grid.SortOrder = Enum.SortOrder.LayoutOrder
		grid.Parent = frame
		local template = copyOr(gui, "EventList.Template", "GuiButton", "TextButton", "Template")
		if template:IsA("TextButton") and template:FindFirstChild("EntryName", true) == nil then
			local label = Instance.new("TextLabel")
			label.Name = "EntryName"
			label.BackgroundTransparency = 1
			label.Size = UDim2.fromScale(1, 1)
			label.TextScaled = true
			label.Parent = template
			template.Text = ""
		end
		template.Visible = false
		template.Parent = frame
		place(frame)
	end
	local function box(name: string, placeholder: string)
		local made = copyOr(gui, "CashBox", "TextBox", "TextBox", name)
		made.Text = ""
		made.PlaceholderText = placeholder
		made.ClearTextOnFocus = false
		made.Size = UDim2.new(1, 0, 0, ABUSE_ROW_HEIGHT)
		place(made)
	end
	local function button(name: string, path: string, text: string)
		local made = copyOr(gui, path, "GuiButton", "TextButton", name)
		made.Size = UDim2.new(1, 0, 0, ABUSE_ROW_HEIGHT)
		setButtonText(made, text)
		place(made)
	end
	if type(AdminAbuse.Themes) == "table" and #AdminAbuse.Themes > 0 then -- L-791 : thèmes (montrés si le serveur le permet)
		title("ThemeTitle", "THEMES · boosts + sky + falling icons (duration below)")
		list("ThemeList")
	end
	title("BoostTitle", "ADMIN ABUSE · ALL SERVERS · Boost")
	list("BoostList")
	title("FactorTitle", "Multiplier (shortcuts, or type any)")
	list("FactorList")
	box("FactorBox", `Multiplier: any number {AdminAbuse.FactorText(AdminAbuse.MinFactor)} to {AdminAbuse.FactorText(AdminAbuse.MaxFactor)} (2.5, 0.5…)`)
	box("MinutesBox", `Duration: {AdminAbuse.MinutesText(AdminAbuse.MinMinutes)} to {AdminAbuse.MinutesText(AdminAbuse.MaxMinutes)} (15, 90m, 2h, 1h30, 45s ; {AdminAbuse.DefaultMinutes} min if empty)`)
	button("LaunchAllButton", "GiveButton", "LAUNCH ON ALL SERVERS")
	title("AbuseStatus", "")
	order += 1 -- place de RunningList (buildRunningList)
	button("StopAllButton", "ResetProfileButton", "STOP ALL")
	section.Parent = parent
	return section
end

-- 12/12 : repli de AdminAbuseSection.RunningList (boosts en cours, un STOP chacun), au style du panneau, en bas de la
-- section (de Clément ou du code), au-dessus de STOP ALL du repli.
local function buildRunningList(gui: ScreenGui, section: Instance): Instance
	local frame = Instance.new("Frame")
	frame.Name = "RunningList"
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.new(1, 0, 0, 0)
	frame.AutomaticSize = Enum.AutomaticSize.Y
	local stopAll = Find.path(section, "StopAllButton")
	frame.LayoutOrder = if stopAll and stopAll:IsA("GuiObject") then stopAll.LayoutOrder - 1 else 999
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = frame
	local template = Instance.new("Frame")
	template.Name = "Template"
	template.BackgroundTransparency = 1
	template.Size = UDim2.new(1, 0, 0, ABUSE_ROW_HEIGHT)
	template.Visible = false
	local label = Instance.new("TextLabel")
	label.Name = "EntryName"
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(0.68, 0, 1, 0)
	label.TextScaled = true
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Text = ""
	label.Parent = template
	local stop = copyOr(gui, "ResetProfileButton", "GuiButton", "TextButton", "StopButton")
	stop.AnchorPoint = Vector2.new(1, 0)
	stop.Position = UDim2.new(1, 0, 0, 0)
	stop.Size = UDim2.new(0.3, 0, 1, 0)
	setButtonText(stop, "STOP")
	stop.Parent = template
	template.Parent = frame
	frame.Parent = section
	return frame
end

-- Onglet de repli : copie du premier bouton de Root.Tabs, attribut Page = `page` (AdminAbuseSection, AnnounceSection), en
-- dernier.
local function buildTab(gui: ScreenGui, page: string, name: string, text: string)
	local tabs = Find.path(gui, "Tabs")
	if tabs == nil or noFallback() then
		return
	end
	local first: GuiButton? = nil
	local last = 0
	for _, child in tabs:GetChildren() do
		if child:IsA("GuiButton") and type(child:GetAttribute("Page")) == "string" then
			if child:GetAttribute("Page") == page then
				return -- l'onglet de Clément
			end
			if first == nil or child.LayoutOrder < (first :: GuiButton).LayoutOrder then
				first = child
			end
			last = math.max(last, child.LayoutOrder)
		end
	end
	local model = first
	if model == nil then
		return
	end
	local tab = model:Clone()
	tab.Name = name
	tab.LayoutOrder = last + 1
	tab:SetAttribute("Page", page)
	tab:SetAttribute("Selected", false)
	setButtonText(tab, text)
	tab.Parent = tabs
end

-- Onglet et section `page` montrés seulement quand le serveur le permet (`on` : AdminAbuseOn, AdminAnnounceOn) ; sans
-- onglets, la section elle-même.
local function showPage(gui: ScreenGui, page: string, on: boolean)
	if mergedAway[page] then
		on = false -- L-901 point 1 : page remplacée par l'onglet unique
	end
	local tabs = Find.path(gui, "Tabs")
	local tab: Instance? = nil
	if tabs then
		for _, child in tabs:GetChildren() do
			if isTab(child) and child:GetAttribute("Page") == page then
				tab = child
			end
		end
	end
	if tab and tab:IsA("GuiObject") then
		tab.Visible = on
	end
	local section = Find.path(gui, page)
	if section and section:IsA("GuiObject") and (tab == nil or not on) then
		section.Visible = on and tab == nil
	end
end

local function showAbuse(gui: ScreenGui)
	showPage(gui, ABUSE_SECTION, abuseOn())
end

-- 12/12 : boosts en cours (attributs du Workspace posés par le serveur), dans l'ordre de lancement.
local function abuseRunning(): { any }
	local ok, list = pcall(AdminAbuse.ReadActive, Workspace, Workspace:GetServerTimeNow())
	return if ok and type(list) == "table" then list else {}
end

local function abuseRowText(running: any): string
	return `{string.format(running.Boost.Short, AdminAbuse.FactorText(running.Factor))} · {LiveEvents.FormatTimer(running.Remaining)} left`
end

local function abuseStatusText(list: { any }): string
	if #list == 0 then
		return "No admin abuse running."
	end
	return if #list == 1 then `Running: {abuseRowText(list[1])}` else `{#list} boosts running`
end

local bindRunning: (Screen, ScreenGui, Instance, boolean, () -> (), TextLabel?) -> ()

-- Branche AdminAbuseSection (de Clément, sinon le repli) ; avant bindTabs, qui doit voir l'onglet.
local function bindAbuse(current: Screen, gui: ScreenGui)
	if AdminAbuse == nil then
		return
	end
	if current.v16 ~= nil then
		-- L-1055 : événements choisis à plusieurs ; RunningList et StopAllButton cherchés dans tout l'écran (téléphone : LiveMenu).
		PanelV16.BindEvents(current.v5, function(list: List?, entries: { Entry }, isChosen: (string) -> boolean, onClick: (string) -> ())
			fill(current, list, entries, isChosen, onClick)
		end, AdminLists.Entries("Events"))
		onActivated(current, "StopAllButton", function()
			PanelV16.StopAll(current.v5)
		end)
		bindRunning(current, gui, gui, true, function() end, labelIn(gui, "AbuseStatus"))
		return
	end
	local section = Find.path(gui, ABUSE_SECTION)
	if section == nil and not noFallback() then
		FallbackSignal.Report("AdminAbuseSection", "section absente : section grise du code", `PlayerGui.{SCREEN}.{ABUSE_SECTION}`)
		local ok, built = pcall(buildAbuseSection, gui)
		section = if ok then built else nil
		if not ok then
			reportOnce("abuse-build", `[Admin] repli de {ABUSE_SECTION} raté : {built}`)
		end
	end
	if section == nil then
		return
	end
	pcall(buildTab, gui, ABUSE_SECTION, ABUSE_TAB, "ADMIN ABUSE")
	local root = section :: Instance
	abuseBoost = abuseBoost or AdminAbuse.Boosts[1].Id
	abuseFactor = abuseFactor or AdminAbuse.Presets[1]
	local boosts = listOf(root, "BoostList.Template")
	local v5 = current.v5 -- L-856 : panneau v5 (lignes, portée, thèmes dans leur onglet)
	if v5 ~= nil and boosts ~= nil then
		pcall(PanelV5.PrepareRows, v5, boosts.template)
	end
	local factors = listOf(root, "FactorList.Template")
	local factorBox = textBox(root, "FactorBox")
	local minutesBox = textBox(root, "MinutesBox")
	local status = labelIn(root, "AbuseStatus")
	local boostEntries: { Entry } = {}
	for _, boost in AdminAbuse.Boosts do
		table.insert(boostEntries, { Id = boost.Id, Label = boost.Label })
	end
	local function boostChosen(id: string): boolean
		return id == abuseBoost
	end
	fill(current, boosts, boostEntries, boostChosen, function(id: string)
		abuseBoost = id
		repaintSelection(boosts, boostChosen)
	end)
	local factorEntries: { Entry } = {}
	for _, preset in AdminAbuse.Presets do
		table.insert(factorEntries, { Id = tostring(preset), Label = AdminAbuse.FactorText(preset) })
	end
	local function factorChosen(id: string): boolean
		return tonumber(id) == abuseFactor and (factorBox == nil or factorBox.Text == "")
	end
	fill(current, factors, factorEntries, factorChosen, function(id: string)
		abuseFactor = tonumber(id)
		if factorBox then
			factorBox.Text = ""
		end
		repaintSelection(factors, factorChosen)
	end)
	if factorBox then
		table.insert(current.connections, factorBox:GetPropertyChangedSignal("Text"):Connect(function()
			repaintSelection(factors, factorChosen)
		end))
	end
	-- 12/12 : facteur et durée tapés ; le serveur revalide tout (ici, seulement pour répondre tout de suite).
	local abuseHere: any = nil -- () -> boolean (Admin/PanelV5.Scope)
	if v5 ~= nil then
		pcall(PanelV5.BindAbuse, v5, root)
		local ok, getter = pcall(PanelV5.Scope, v5, root, ABUSE_SECTION)
		abuseHere = if ok then getter else nil
		if PanelV6 ~= nil and boosts ~= nil then -- L-857 : préréglages (Features.AdminAbusePresets), remplissent les lignes
			local okPresets, err = pcall(PanelV6.BindPresets, v5, root, boosts)
			if not okPresets then
				reportOnce("v6-presets", `[Admin] préréglages pas branchés : {err}`)
			end
		end
	end
	-- L-910 : LAUNCH EVENT de la maquette F2R (LaunchEventButton) quand LaunchAllButton n'y est pas.
	local launchName = if current.f2r and Find.path(root, "LaunchAllButton") == nil then "LaunchEventButton" else "LaunchAllButton"
	onActivated(current, `{ABUSE_SECTION}.{launchName}`, function()
		if v5 ~= nil and v5On() then -- L-856 : une commande par ligne remplie, portée choisie
			PanelV5.Launch(v5, boosts, abuseHere == nil or (abuseHere :: any)() == true)
			return
		end
		local factor = abuseFactor
		local typed = if factorBox then factorBox.Text else ""
		if string.match(typed, "%S") ~= nil then
			factor = AdminAbuse.ParseFactor(typed)
		end
		if factor == nil or not AdminAbuse.FactorOk(factor) then
			setStatus(string.format(AdminAbuse.Messages.BadFactor, AdminAbuse.FactorText(AdminAbuse.MinFactor), AdminAbuse.FactorText(AdminAbuse.MaxFactor)))
			return
		end
		local minutesText = if minutesBox then (string.gsub(minutesBox.Text, "^%s*(.-)%s*$", "%1")) else ""
		if minutesText == "" then
			minutesText = tostring(AdminAbuse.DefaultMinutes)
		end
		local minutes = AdminAbuse.ParseMinutes(minutesText)
		if minutes == nil or minutes < AdminAbuse.MinMinutes or minutes > AdminAbuse.MaxMinutes then
			setStatus(string.format(AdminAbuse.Messages.BadMinutes, AdminAbuse.MinutesText(AdminAbuse.MinMinutes), AdminAbuse.MinutesText(AdminAbuse.MaxMinutes)))
			return
		end
		send("AdminAbuse", factor, abuseBoost, minutesText)
	end)
	onActivated(current, `{ABUSE_SECTION}.StopAllButton`, function()
		send("AdminAbuse", nil, AdminAbuse.StopId)
	end)
	-- L-791 : un bouton par thème (ThemeList de Clément, sinon un repli au style de BoostList dans la section) ; un clic
	-- lance le thème avec la durée de MinutesBox (vide : celle du thème). Montrés seulement si le serveur a posé
	-- AdminAbuseThemesOn sur l'admin.
	local themeList: List? = nil
	local hasThemes = type(AdminAbuse.Themes) == "table" and #AdminAbuse.Themes > 0
	local themesHere = hasThemes and v5 == nil -- L-856 : panneau v5, les thèmes sont dans leur onglet (Admin/PanelV5)
	if themesHere and Find.path(root, "ThemeList.Template") == nil then
		local ok, err = pcall(function()
			local frame = Instance.new("Frame")
			frame.Name = "ThemeList"
			frame.BackgroundTransparency = 1
			frame.Size = UDim2.new(1, 0, 0, 0)
			frame.AutomaticSize = Enum.AutomaticSize.Y
			frame.LayoutOrder = 0
			local grid = Instance.new("UIGridLayout")
			grid.CellSize = UDim2.new(0.31, 0, 0, ABUSE_ROW_HEIGHT)
			grid.CellPadding = UDim2.new(0.02, 0, 0, 6)
			grid.SortOrder = Enum.SortOrder.LayoutOrder
			grid.Parent = frame
			local template = copyOr(root, "BoostList.Template", "GuiButton", "TextButton", "Template")
			template.Visible = false
			template.Parent = frame
			frame.Parent = root
		end)
		if not ok then
			reportOnce("abuse-themes", `[Admin] repli de {ABUSE_SECTION}.ThemeList raté : {err}`)
		end
	end
	if themesHere then
		themeList = listOf(root, "ThemeList.Template")
		local themeEntries: { Entry } = {}
		for _, def in AdminAbuse.Themes do
			local parts: { string } = {}
			for _, entry in def.Boosts do
				local boost = AdminAbuse.ById[entry.Boost]
				if boost then
					table.insert(parts, string.format(boost.Short, AdminAbuse.FactorText(entry.Factor)))
				end
			end
			table.insert(themeEntries, { Id = def.Id, Label = `{def.DisplayName} ({table.concat(parts, " + ")})` })
		end
		fill(current, themeList, themeEntries, function(_id: string): boolean
			return false
		end, function(id: string)
			local typed = if minutesBox then (string.gsub(minutesBox.Text, "^%s*(.-)%s*$", "%1")) else ""
			if typed ~= "" then
				local minutes = AdminAbuse.ParseMinutes(typed)
				if minutes == nil or minutes < AdminAbuse.MinMinutes or minutes > AdminAbuse.MaxMinutes then
					setStatus(string.format(AdminAbuse.Messages.BadMinutes, AdminAbuse.MinutesText(AdminAbuse.MinMinutes), AdminAbuse.MinutesText(AdminAbuse.MaxMinutes)))
					return
				end
			end
			send("AdminAbuse", nil, AdminAbuse.ThemePrefix .. id, if typed ~= "" then typed else nil)
		end)
	end
	local function showThemes()
		if not themesHere then
			return -- L-856 : onglet THEMES (Admin/PanelV5)
		end
		local on = hasThemes and localPlayer:GetAttribute(AdminAbuse.ThemesOnAttribute) == true
		local holder = if themeList then themeList.template.Parent else nil
		if holder and holder:IsA("GuiObject") then
			holder.Visible = on
		end
		local themeTitle = Find.path(root, "ThemeTitle")
		if themeTitle and themeTitle:IsA("GuiObject") then
			themeTitle.Visible = on
		end
	end
	showThemes()
	bindRunning(current, gui, root, hasThemes, showThemes, status)
end

-- « En cours » de la page ABUSE (`root` : là où chercher RunningList).
bindRunning = function(current: Screen, gui: ScreenGui, root: Instance, hasThemes: boolean, showThemes: () -> (), status: TextLabel?)
	-- 12/12 : boosts en cours, un STOP chacun (RunningList de Clément, sinon le repli).
	if Find.path(root, "RunningList.Template") == nil and not current.f2r then
		local ok, err = pcall(buildRunningList, gui, root)
		if not ok then
			reportOnce("abuse-running", `[Admin] repli de {ABUSE_SECTION}.RunningList raté : {err}`)
		end
	end
	local foundRow = Find.path(root, "RunningList.Template")
	local rowTemplate: GuiObject? = if foundRow and foundRow:IsA("GuiObject") then foundRow :: GuiObject else nil
	if rowTemplate then
		rowTemplate.Visible = false
	end
	local rowCopies: { GuiObject } = {}
	local rowKey = ""
	-- Un rang par boost en cours, et d'abord le thème en cours (L-791 : STOP = StopOneId avec ThemeStopId, ses boosts restent).
	local function refreshRunning(list: { any })
		local template = rowTemplate
		if template == nil then
			return
		end
		local running = if hasThemes then AdminAbuse.ReadTheme(Workspace, Workspace:GetServerTimeNow()) else nil
		local ids: { string } = {}
		local texts: { string } = {}
		-- L-918 (maquette F2R v10) : rang à StateLabel : le nom dans EntryName, « RUNNING 5:12 » dans StateLabel.
		local names: { string } = {}
		local states: { string } = {}
		if running then
			table.insert(ids, AdminAbuse.ThemeStopId)
			table.insert(texts, `{running.Theme.DisplayName} (theme) · {LiveEvents.FormatTimer(running.Remaining)} left`)
			table.insert(names, `{running.Theme.DisplayName} (theme)`)
			table.insert(states, `RUNNING {LiveEvents.FormatTimer(running.Remaining)}`)
		end
		for _, entry in list do
			table.insert(ids, entry.Boost.Id)
			table.insert(texts, abuseRowText(entry))
			table.insert(names, string.format(entry.Boost.Short, AdminAbuse.FactorText(entry.Factor)))
			table.insert(states, `RUNNING {LiveEvents.FormatTimer(entry.Remaining)}`)
		end
		-- Lot D (L-935 point 13) : un rang STOP aussi par événement en cours sur ce serveur (événement live, camion, fourgon,
		-- Fortune Vault) ; Id « Event:<Id> ».
		if fixesOn() then
			local liveId = Workspace:GetAttribute(LiveEvents.IdAttribute)
			local liveEnds = Workspace:GetAttribute(LiveEvents.EndsAtAttribute)
			local format = if type(liveId) == "string" then LiveEvents.ById[liveId] else nil
			if format ~= nil then
				local left = if type(liveEnds) == "number" then math.max(0, liveEnds - Workspace:GetServerTimeNow()) else 0
				table.insert(ids, `Event:{Admin.StopLiveEvent}`)
				table.insert(texts, `{format.DisplayName} · {LiveEvents.FormatTimer(left)} left`)
				table.insert(names, format.DisplayName)
				table.insert(states, `RUNNING {LiveEvents.FormatTimer(left)}`)
			end
			local world: { [string]: boolean } = if PanelV5 ~= nil then PanelV5.WorldRunning() else {}
			for _, base in { "Truck", "Van", "Fortune" } do
				if world[base] == true then
					local label = if base == "Van" then "ARMORED VAN" elseif base == "Fortune" then "FORTUNE VAULT" else "TRUCK"
					table.insert(ids, `Event:{base}`)
					table.insert(texts, `{label} · running`)
					table.insert(names, label)
					table.insert(states, "RUNNING")
				end
			end
		end
		local nightLeft = if current.v16 ~= nil then PanelV16.NightLeft(current.v5) else nil
		if nightLeft ~= nil then -- L-1055 point 7 : la nuit, son STOP fait lever le jour
			table.insert(ids, "Event:Night")
			table.insert(texts, `NIGHT · {LiveEvents.FormatTimer(nightLeft)} left`)
			table.insert(names, "NIGHT")
			table.insert(states, `RUNNING {LiveEvents.FormatTimer(nightLeft)}`)
		end
		local key = table.concat(ids, ",")
		if key ~= rowKey then
			rowKey = key
			for _, copy in rowCopies do
				copy:Destroy()
			end
			table.clear(rowCopies)
			for index, id in ids do
				local copy = template:Clone()
				copy.Name = `Running_{index}`
				copy.LayoutOrder = index
				copy.Visible = true
				copy:SetAttribute("EntryId", id)
				copy.Parent = template.Parent
				local stop = Find.path(copy, "StopButton")
				if stop and stop:IsA("GuiButton") then
					table.insert(current.connections, Motion.Activated(stop :: GuiButton):Connect(function()
						local event = string.match(id, "^Event:(.+)$")
						if event == "Night" then
							send("StartEvent", nil, "Day")
							return
						elseif event ~= nil then
							-- Lot D : STOP d'un événement (StopLive, ou StopTruck / StopVan / StopFortune de Config/Admin)
							send("StartEvent", nil, if event == Admin.StopLiveEvent then event else Admin.StopEvents[event])
							return
						end
						send("AdminAbuse", nil, AdminAbuse.StopOneId, id)
						if id == AdminAbuse.ThemeStopId and fixesOn() then
							-- Lot D (L-929 point 1) : STOP d'un thème arrête aussi ses boosts encore en cours (leur pastille part)
							local theme = if running then running.Theme else nil
							local live: { [string]: boolean } = {}
							for _, entry in abuseRunning() do
								live[entry.Boost.Id] = true
							end
							task.spawn(function()
								for _, entry in (if theme then theme.Boosts else {}) :: { any } do
									if live[entry.Boost] then
										task.wait(Admin.PanelV5.LaunchGap)
										send("AdminAbuse", nil, AdminAbuse.StopOneId, entry.Boost)
									end
								end
							end)
						end
					end))
				end
				table.insert(rowCopies, copy)
			end
		end
		for index, text in texts do
			if current.v16 ~= nil then
				PanelV16.PaintRunning(rowCopies[index], template, ids[index])
			end
			local label = labelIn(rowCopies[index], "EntryName")
			local state = if current.f2r then labelIn(rowCopies[index], "StateLabel") else nil
			if state then
				state.Text = states[index]
				text = names[index]
			end
			if label then
				label.Text = text
			end
		end
	end
	showAbuse(gui)
	local label = status
	task.spawn(function()
		while screen == current do
			if isOpen then
				local list = abuseRunning()
				local statusLabel: TextLabel? = label
				if statusLabel ~= nil and statusLabel.Parent ~= nil then
					statusLabel.Text = abuseStatusText(list)
				end
				refreshRunning(list)
				showThemes() -- L-791
			end
			task.wait(1)
		end
	end)
end

------------------------------------------------------------------------------
-- Annonces des admins (Cantin, 11/12 ; Features.AdminAnnounce, Config/AdminAnnounce, AdminAnnounceService)
------------------------------------------------------------------------------

local ANNOUNCE_SECTION = "AnnounceSection"
local ANNOUNCE_TAB = "AnnounceTab"

local function announceOn(): boolean
	return AdminAnnounce ~= nil and localPlayer:GetAttribute(AdminAnnounce.OnAttribute) == true
end

local function showAnnounce(gui: ScreenGui)
	showPage(gui, ANNOUNCE_SECTION, announceOn())
end

-- Repli de AnnounceSection, au style du panneau (copies de CashBox et de GiveButton) : dans Root.Body (sinon à côté de
-- GiveSection). nil sans place.
local function buildAnnounceSection(gui: ScreenGui): Instance?
	local body = Find.path(gui, "Body")
	local give = Find.path(gui, "GiveSection")
	local parent = body or (if give then give.Parent else nil)
	if parent == nil then
		reportOnce("announce", `[Admin] {SCREEN}.Body introuvable : {ANNOUNCE_SECTION} pas construite`)
		return nil
	end
	local section = Instance.new("Frame")
	section.Name = ANNOUNCE_SECTION
	section.BackgroundTransparency = 1
	section.Size = UDim2.new(1, 0, 0, 0)
	section.AutomaticSize = Enum.AutomaticSize.Y
	section.LayoutOrder = 1001
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = section
	local order = 0
	local function place(object: GuiObject)
		order += 1
		object.LayoutOrder = order
		object.Parent = section
	end
	local function label(name: string, text: string)
		local made = Instance.new("TextLabel")
		made.Name = name
		made.BackgroundTransparency = 1
		made.Size = UDim2.new(1, 0, 0, 28)
		made.TextScaled = true
		made.Text = text
		place(made)
	end
	local function box(name: string, placeholder: string, rows: number)
		local made = copyOr(gui, "CashBox", "TextBox", "TextBox", name)
		made.Text = ""
		made.PlaceholderText = placeholder
		made.ClearTextOnFocus = false
		made.MultiLine = rows > 1
		made.TextWrapped = true
		made.Size = UDim2.new(1, 0, 0, ABUSE_ROW_HEIGHT * rows)
		place(made)
	end
	label("AnnounceTitle", "ANNOUNCE · ALL PLAYERS · ALL SERVERS")
	box("AnnounceBox", `Message ({AdminAnnounce.MinLength} to {announceMaxLength()} characters)`, 2)
	label("AnnounceCount", `0 / {announceMaxLength()}`)
	box("SecondsBox", `Seconds ({AdminAnnounce.MinSeconds} to {AdminAnnounce.MaxSeconds}, {AdminAnnounce.DefaultSeconds} if empty)`, 1)
	local sendButton = copyOr(gui, "GiveButton", "GuiButton", "TextButton", "SendAllButton")
	sendButton.Size = UDim2.new(1, 0, 0, ABUSE_ROW_HEIGHT)
	setButtonText(sendButton, "SEND TO ALL SERVERS")
	place(sendButton)
	section.Parent = parent
	return section
end

-- Cantin 17/12 tard (« un bouton suppression de l'annonce actuelle ») : Features.AdminAnnounceClear (partout) ou
-- AdminAnnounceClearDev (jeu DEV, TEST, LAB), lus à chaque branchement ; sans les modules : coupé.
local function announceClearOn(): boolean
	local ok, on = pcall(function(): boolean
		local config = Shared:WaitForChild("Config")
		local flags = require(config:WaitForChild("Features")) :: any
		if flags.AdminAnnounceClear == true then
			return true
		end
		return flags.AdminAnnounceClearDev == true and (require(config:WaitForChild("ProductIds")) :: any).IsDev == true
	end)
	return ok and on == true
end

-- ClearAnnounceButton de la section (Clément), sinon un repli (copie de SendAllButton, au-dessus de lui, à droite de la ligne
-- des secondes), signalé par FallbackSignal, posé même sur l'écran F2R (outil d'admin seulement, accord du brief du 17/12).
-- Appui : remote AdminAnnounceClear ; le serveur revérifie tout et répond par AdminResult.
local function bindAnnounceClear(current: Screen, gui: ScreenGui, section: Instance)
	if not announceClearOn() then
		return
	end
	local found = Find.path(section, "ClearAnnounceButton")
	if found == nil then
		FallbackSignal.Report("AdminAnnounceClear", "bouton absent : copie de SendAllButton", `PlayerGui.{SCREEN}.{ANNOUNCE_SECTION}.ClearAnnounceButton`)
		local send = Find.path(section, "SendAllButton")
		if send == nil or not send:IsA("GuiButton") or send.Parent == nil then
			reportOnce("announce-clear", `[Admin] {ANNOUNCE_SECTION}.SendAllButton introuvable : ClearAnnounceButton pas construit`)
			return
		end
		local model = send :: GuiButton
		local ok, err = pcall(function()
			local made = model:Clone()
			made.Name = "ClearAnnounceButton"
			made:SetAttribute("F2R", nil) -- copie du code : pas un nœud de la maquette de Clément
			local width = model.Size.X.Scale * 0.85
			made.Size = UDim2.new(width, model.Size.X.Offset, model.Size.Y.Scale, model.Size.Y.Offset)
			made.Position = UDim2.new(
				model.Position.X.Scale + model.Size.X.Scale - width,
				model.Position.X.Offset,
				model.Position.Y.Scale - 1.8 * model.Size.Y.Scale,
				model.Position.Y.Offset
			)
			made.LayoutOrder = model.LayoutOrder + 1
			setButtonText(made, "CLEAR MY ANNOUNCEMENT")
			made.Parent = model.Parent
		end)
		if not ok then
			reportOnce("announce-clear-build", `[Admin] repli de ClearAnnounceButton raté : {err}`)
			return
		end
	end
	onActivated(current, `{ANNOUNCE_SECTION}.ClearAnnounceButton`, function()
		if net == nil then
			setStatus("Admin remote unavailable.")
			return
		end
		setStatus(AdminAnnounce.Messages.Clearing)
		net.Client.AdminAnnounceClear:Fire()
	end)
end

-- Branche AnnounceSection (de Clément, sinon le repli) ; avant bindTabs, qui doit voir l'onglet. Le serveur revalide
-- tout ; ici, seulement ce qui ferait refuser l'appel par Net (texte vide ou trop long, durée hors bornes).
local function bindAnnounce(current: Screen, gui: ScreenGui)
	if AdminAnnounce == nil then
		return
	end
	local section = Find.path(gui, ANNOUNCE_SECTION)
	if section == nil and not noFallback() then
		FallbackSignal.Report("AdminAnnounceSection", "section absente : section grise du code", `PlayerGui.{SCREEN}.{ANNOUNCE_SECTION}`)
		local ok, built = pcall(buildAnnounceSection, gui)
		section = if ok then built else nil
		if not ok then
			reportOnce("announce-build", `[Admin] repli de {ANNOUNCE_SECTION} raté : {built}`)
		end
	end
	if section == nil then
		return
	end
	pcall(buildTab, gui, ANNOUNCE_SECTION, ANNOUNCE_TAB, "ANNOUNCE")
	local root = section :: Instance
	local messageBox = textBox(root, "AnnounceBox")
	local secondsBox = textBox(root, "SecondsBox")
	local count = labelIn(root, "AnnounceCount")
	if messageBox and count then
		local box, counter = messageBox :: TextBox, count :: TextLabel
		local function recount()
			counter.Text = `{utf8.len(box.Text) or 0} / {announceMaxLength()}`
			if current.v16 ~= nil then
				PanelV16.PaintPreview(current.v5, box.Text)
			end
		end
		table.insert(current.connections, box:GetPropertyChangedSignal("Text"):Connect(recount))
		recount()
	end
	local announceHere: any = nil -- () -> boolean (Admin/PanelV5.Scope)
	if current.v16 ~= nil then
		announceHere = PanelV16.Scope(current.v5, root, ANNOUNCE_SECTION)
	elseif current.v5 ~= nil then -- L-856 : portée de l'annonce
		local ok, getter = pcall(PanelV5.Scope, current.v5, root, ANNOUNCE_SECTION)
		announceHere = if ok then getter else nil
	end
	onActivated(current, `{ANNOUNCE_SECTION}.SendAllButton`, function()
		local text = if messageBox then messageBox.Text else ""
		local length = utf8.len(text)
		if length == nil or length < AdminAnnounce.MinLength or length > announceMaxLength() then
			setStatus(string.format(AdminAnnounce.Messages.BadLength, AdminAnnounce.MinLength, announceMaxLength()))
			return
		end
		local secondsText = if secondsBox then secondsBox.Text else ""
		local seconds = if secondsText == "" then AdminAnnounce.DefaultSeconds else AdminController.ParseNumber(secondsText)
		if seconds == nil or seconds < AdminAnnounce.MinSeconds or seconds > AdminAnnounce.MaxSeconds then
			setStatus(string.format(AdminAnnounce.Messages.BadSeconds, AdminAnnounce.MinSeconds, AdminAnnounce.MaxSeconds))
			return
		end
		if net == nil then
			setStatus("Admin remote unavailable.")
			return
		end
		local here = announceHere ~= nil and v5On() and (announceHere :: any)() == true
		local function fire()
			setStatus(Admin.Messages.Sent)
			if here then
				net.Client.AdminAnnounce:Fire(text, math.floor(seconds), true) -- L-856 : THIS SERVER
				return
			end
			net.Client.AdminAnnounce:Fire(text, math.floor(seconds))
		end
		if current.v16 ~= nil then -- L-1055 : confirmation avant toute annonce
			local title = if here then "THIS SERVER" else "ALL SERVERS"
			local where = if here then "this server" else "ALL servers"
			PanelV16.Confirm(current.v5, title, `Send to {where} for {math.floor(seconds)} s?\n{text}`, fire)
			return
		end
		fire()
	end)
	bindAnnounceClear(current, gui, root)
	showAnnounce(gui)
end

-- Onglets de gauche (Root.Tabs, Clément) : chaque bouton porte l'attribut Page = nom d'une section de Root.Body ; un clic
-- n'affiche que cette section. Sans onglets, tout reste visible. ForceSection et RollSection (construites par le code)
-- suivent la page de GiveSection. Page par défaut : le premier onglet dans l'ordre de la liste.
local function bindTabs(current: Screen, gui: ScreenGui)
	local tabs = Find.path(gui, "Tabs")
	local body = Find.path(gui, "Body")
	if tabs == nil or body == nil then
		return
	end
	local v5 = current.v5 ~= nil -- L-856
	local buttons: { GuiObject } = {}
	for _, child in tabs:GetChildren() do
		if isTab(child) and type(child:GetAttribute("Page")) == "string" then
			if v5 and child:GetAttribute("Page") == "BaseSection" then
				(child :: GuiObject).Visible = false -- L-856 : BaseSection est dans la page de StatsSection
				continue
			end
			if mergedAway[child:GetAttribute("Page") :: string] then
				(child :: GuiObject).Visible = false -- L-901 point 1 : remplacé par l'onglet unique
				continue
			end
			table.insert(buttons, child :: GuiObject)
		end
	end
	table.sort(buttons, function(a: GuiObject, b: GuiObject): boolean
		if current.f2r and a.LayoutOrder == b.LayoutOrder then
			return a.Position.Y.Scale < b.Position.Y.Scale -- L-910 : onglets F2R posés sans liste, de haut en bas
		end
		return a.LayoutOrder < b.LayoutOrder
	end)
	local function show(page: string)
		if current.v16 ~= nil then
			PanelV16.ShowPage(current.v5, page) -- L-1055 : page Player regroupée, colonne TARGET
		end
		for _, section in body:GetChildren() do
			if section:IsA("GuiObject") and current.v16 == nil then
				local name = section.Name
				local own = if name == "ForceSection" or name == "RollSection" then "GiveSection" else name
				if v5 and name == "BaseSection" then
					own = "StatsSection" -- L-856 : STATS montre aussi les niveaux de base
				end
				section.Visible = own == page
			end
		end
		for _, button in buttons do
			local on = button:GetAttribute("Page") == page
			button:SetAttribute("Selected", on)
			setSelected(button, on)
			if v5 then
				-- L-856 (bug « Player » et « Announce » entourés de blanc ensemble) : l'anneau de Clément (TabSelected) suit
				-- l'onglet choisi ; un onglet copié par buildTab ne garde plus celui de son modèle.
				local ring = button:FindFirstChild("TabSelected", true)
				if ring and ring:IsA("GuiObject") then
					ring.Visible = on
				end
			end
		end
		if body:IsA("ScrollingFrame") then
			body.CanvasPosition = Vector2.zero
		end
	end
	for _, button in buttons do
		table.insert(current.connections, pressed(button):Connect(function()
			show(button:GetAttribute("Page") :: string)
		end))
	end
	current.showTab = show
	if #buttons > 0 then
		show(if current.v16 ~= nil then "GiveSection" else buttons[1]:GetAttribute("Page") :: string)
	end
end

-- L-1055 : écrans déjà branchés ; un écran ne se branche qu'une fois (ses listes seraient copiées en double).
local used: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any

local openMega: () -> () -- L-1055 : plus bas

local function bind(gui: ScreenGui)
	local old = screen
	if old then
		for _, connection in old.connections do
			connection:Disconnect()
		end
	end
	used[gui] = true
	isOpen = false
	resetArmedAt = nil
	gui.Enabled = false -- fermé jusqu'au bouton du HUD
	Motion.SetCloser(gui, close)
	-- L-910 point 8 : écran F2R de Clément (interrupteur allumé) : pages des onglets posées, rien n'y sera construit.
	local isV16 = PanelV16 ~= nil and PanelV16.Is(gui) == true -- L-1055 : un écran F2R, avec ses propres pages
	local isF2r = isV16 or (PanelF2R ~= nil and f2rOn() and PanelF2R.Is(gui) == true)
	if isF2r and not isV16 then
		PanelF2R.Prepare(gui)
	end

	local status = Find.path(gui, "StatusLabel")
	local targetLabel = Find.path(gui, "TargetLabel")
	local chipLabel = Find.path(gui, "TargetChipLabel")
	local mutationTitle = Find.path(gui, "MutationTitle")
	local resetButton = Find.path(gui, "ResetProfileButton")
	local resetLabel = if resetButton then resetButton:FindFirstChild("Label", true) else nil
	local current: Screen = {
		gui = gui,
		connections = {},
		status = if status and status:IsA("TextLabel") then status :: TextLabel else nil,
		targetLabel = if targetLabel and targetLabel:IsA("TextLabel") then targetLabel :: TextLabel else nil,
		chipLabel = if chipLabel and chipLabel:IsA("TextLabel") then chipLabel :: TextLabel else nil,
		players = listOf(gui, "PlayerList.Template"),
		choices = listOf(gui, "ChoiceList.Template"),
		mutations = listOf(gui, "MutationList.Template"),
		mutationTitle = if mutationTitle and mutationTitle:IsA("GuiObject") then mutationTitle :: GuiObject else nil,
		search = textBox(gui, "SearchBox"),
		kindButtons = {},
		resetLabel = if resetLabel and resetLabel:IsA("TextLabel") then resetLabel :: TextLabel else nil,
		resetText = nil,
		bar = nil,
		events = nil,
		ruleHidden = {},
		f2r = isF2r,
		v16 = if isV16 then PanelV16.Prepare(gui) else nil,
	}
	current.resetText = if current.resetLabel then current.resetLabel.Text else nil
	screen = current
	setStatus(Admin.Messages.Ready)
	if v5On() then
		-- L-856 : contexte du panneau v5 (Admin/PanelV5), mêmes outils que TargetBoosts.
		current.v5 = {
			gui = gui,
			send = send,
			setStatus = setStatus,
			richEscape = richEscape,
			reportOnce = reportOnce,
			copyOr = copyOr,
			setButtonText = setButtonText,
			buildTab = buildTab,
			showPage = showPage,
			listOf = listOf,
			textBox = textBox,
			labelIn = labelIn,
			activated = pressed, -- L-910 : Motion.Activated pour un bouton ; un onglet Frame de l'écran F2R aussi
			f2r = isF2r, -- L-910 : écran F2R, rien n'y est construit
			v16 = current.v16, -- L-1055
			megaOn = function(): boolean
				return TargetBoosts ~= nil and TargetBoosts.IsOn()
			end,
			openMega = function()
				openMega()
			end,
			connect = function(connection: RBXScriptConnection)
				table.insert(current.connections, connection)
			end,
			chosen = function(): Player
				return targetOrNil() or localPlayer
			end,
			alive = function(): boolean
				return screen == current
			end,
			isOpen = function(): boolean
				return isOpen
			end,
			-- L-857 (panneau v6) : demande d'un onglet v6 (remote AdminPanel) ; le serveur revalide tout.
			query = function(tab: string, a: string?, b: string?, c: string?)
				local remote = if net then (net.Client :: any).AdminPanel else nil
				if remote == nil then
					setStatus("Admin remote unavailable.")
					return
				end
				remote:Fire(tab, a, b, c)
			end,
		}
		-- L-857 : portée THIS SERVER / ALL SERVERS d'une section v6 (SWITCHES), la même que celle du panneau v5.
		local v5ctx: any = current.v5
		v5ctx.scope = function(section: Instance, key: string): () -> boolean
			return PanelV5.Scope(v5ctx, section, key)
		end
		-- L-901 point 1 : événement montré dans l'onglet unique (règles de la PROD : ceux que le serveur permet).
		v5ctx.allowsEvent = function(id: string): boolean
			return not prodRules() or prodAllows("StartEvent", id)
		end
		v5ctx.eventShown = eventShown -- L-1055
	end
	-- L-901 point 1 (Features.AdminEventsTab) : onglet unique des boosts et des événements, avant les sections qu'il remplace.
	table.clear(mergedAway)
	if current.v5 ~= nil and PanelV7 ~= nil then
		local ok, pages = pcall(PanelV7.Bind, current.v5)
		if ok and type(pages) == "table" then
			for _, page in pages do
				mergedAway[page] = true
			end
		elseif not ok then
			reportOnce("v7", `[Admin] onglet unique pas branché : {pages}`)
		end
	end

	if isV16 then -- L-1055 : volets, sous-onglets, confirmation, recherche d'un joueur
		PanelV16.Bind(current.v5)
		local playerSearch = textBox(gui, "PlayerSearchBox")
		if playerSearch then
			table.insert(current.connections, playerSearch:GetPropertyChangedSignal("Text"):Connect(function()
				refreshPlayers(current)
			end))
		end
	end

	onActivated(current, "CloseButton", close)

	for _, row in ROWS do
		local box = textBox(gui, row.box)
		onActivated(current, row.button, function()
			local value = if box then AdminController.ParseNumber(box.Text) else nil
			if value == nil then
				setStatus("Type a number first.")
				return
			end
			send(row.command, value)
		end)
	end

	if fixesOn() and Admin.ById[WEAPON_KIND.command] ~= nil and table.find(KINDS, WEAPON_KIND) == nil then
		table.insert(KINDS, WEAPON_KIND) -- Lot D (L-935 point 3) : sorte WEAPON de GIVE
	end
	for index, info in KINDS do
		-- L-910 : PassKindButton de la maquette F2R pour la sorte Gamepass.
		local found: Instance? = if current.f2r then PanelF2R.Find(gui, info.button) :: Instance? else Find.path(gui, info.button)
		if found and found:IsA("GuiButton") then
			current.kindButtons[info.button] = found :: GuiButton
			table.insert(current.connections, Motion.Activated(found :: GuiButton):Connect(function()
				if kindIndex ~= index then
					kindIndex = index
					choiceId = nil
					refreshChoices(current)
				end
			end))
		else
			reportOnce(`kind:{gui.Name}.{info.button}`, `[Admin] {gui.Name}.{info.button} introuvable : sorte pas branchée`)
		end
	end
	-- L-856 : panneau v5, plus de sorte Aura dans GIVE (les auras sont retirées, L-645).
	local auraButton = current.kindButtons.AuraKindButton
	if current.v5 ~= nil and auraButton then
		auraButton.Visible = false
		if KINDS[kindIndex].button == "AuraKindButton" then
			kindIndex = 1
			choiceId = nil
		end
	end
	-- L-880 point 4 : potions retirées de la V1 (Features.Potions éteint), plus de sorte Potion dans GIVE.
	local potionButton = current.kindButtons.PotionKindButton
	if potionButton and l880On() and potionsOff() then
		potionButton.Visible = false
		if KINDS[kindIndex].button == "PotionKindButton" then
			kindIndex = 1
			choiceId = nil
		end
	end
	local search = current.search
	if search then
		table.insert(current.connections, search:GetPropertyChangedSignal("Text"):Connect(function()
			refreshChoices(current)
		end))
	end
	local function mutationChosen(id: string): boolean
		return id == mutationId
	end
	fill(current, current.mutations, AdminLists.Entries("Mutations"), mutationChosen, function(id: string)
		mutationId = id
		repaintSelection(current.mutations, mutationChosen)
	end)
	-- L-910 : MutationButton de la maquette F2R (« MUTATION: NONE ») : chaque appui passe à la mutation suivante.
	local mutationButton = if current.f2r and current.mutations == nil then Find.path(gui, "MutationButton") else nil
	if mutationButton and mutationButton:IsA("GuiButton") then
		local button = mutationButton :: GuiButton
		current.mutationButton = button
		local entries = AdminLists.Entries("Mutations")
		local ownLabel = if isV16 then labelIn(button, "Label") else nil -- L-1055 : « None » ou « No mutation », le texte de l'écran
		local ownNone = if ownLabel then ownLabel.Text else ""
		local function paint()
			if ownLabel then
				ownLabel.Text = ownNone
				for _, entry in entries do
					if entry.Id == mutationId and mutationId ~= "" then
						ownLabel.Text = entry.Label
					end
				end
				return
			end
			local text = "NONE"
			for _, entry in entries do
				if entry.Id == mutationId then
					text = string.upper(entry.Label)
				end
			end
			for _, child in button:GetDescendants() do -- étiquettes du bouton (Label, son ombre), pas le texte du bouton
				if child:IsA("TextLabel") then
					child.Text = `MUTATION: {text}`
				end
			end
		end
		table.insert(current.connections, Motion.Activated(button):Connect(function()
			local at = 0
			for index, entry in entries do
				if entry.Id == mutationId then
					at = index
				end
			end
			local nextEntry = entries[at % math.max(#entries, 1) + 1]
			mutationId = if nextEntry then nextEntry.Id else ""
			paint()
		end))
		paint()
	end
	onActivated(current, "GiveButton", giveChosen)

	-- a527 : ForceSection (prochain colis de l'admin) : objet et mutation choisis dans GiveSection (sorte Item).
	local force = forceSection(gui)
	local weightBox = if force then textBox(force, "WeightBox") else nil
	onActivated(current, "ForceSection.ForceButton", function()
		local chosen = choiceId
		if KINDS[kindIndex].list ~= "Items" or chosen == nil then
			setStatus("Pick an item in Give first.")
			return
		end
		local kg = if weightBox then AdminController.ParseNumber(weightBox.Text) else nil
		if current.v16 ~= nil and (weightBox == nil or weightBox.Text == "") then
			local itemWeight = optionalShared({ "ItemWeight" })
			kg = if itemWeight then itemWeight.Roll(Random.new(), 1) else nil -- L-1055 : « Empty = random »
		end
		if kg == nil then
			setStatus("Type a weight first (10000, 10K).")
			return
		end
		if current.v16 ~= nil then
			-- L-1055 point 8 : pas de ClearButton dans la v16 ; un second appui sur le même choix l'annule, tant que le serveur le garde.
			local wanted = `{chosen}|{mutationId}|{if weightBox then weightBox.Text else ""}`
			if wanted == nextBox and localPlayer:GetAttribute(Admin.NextBoxAttribute) == true then
				nextBox = nil
				send("ForceNextUnbox", nil, Admin.ForceClear)
				return
			end
			nextBox = wanted
		end
		send("ForceNextUnbox", kg, chosen, if mutationId ~= "" then mutationId else nil)
	end)
	onActivated(current, "ForceSection.ClearButton", function()
		send("ForceNextUnbox", nil, Admin.ForceClear)
	end)

	-- Cantin 06/12 (UnboxItemRoll) : RollSection, variante du défilement de tes prochaines ouvertures (choix local, gardé
	-- jusqu'au suivant).
	if rollSection(gui) then
		for _, info in ROLL_MODES do
			onActivated(current, `RollSection.{info.button}`, function()
				local choice = rollChoice()
				if choice and choice.Set(info.mode) then
					setStatus(`Unbox roll: {info.mode} (your next openings)`)
				else
					setStatus("Unbox roll unavailable.")
				end
			end)
		end
	end

	bindAbuse(current, gui) -- 11/12 : avant bindTabs (onglet de repli)
	bindAnnounce(current, gui) -- 11/12 (Cantin) : onglet ANNOUNCE, avant bindTabs aussi
	if TargetBoosts ~= nil then -- L-797 : onglet TARGET BOOSTS (Admin/TargetBoosts), avant bindTabs aussi
		current.targetBoosts = {
			gui = gui,
			f2r = current.f2r, -- L-910 : écran F2R, titres dans TitlesSection, rien n'y est construit
			richEscape = richEscape,
			reportOnce = reportOnce,
			copyOr = copyOr,
			setButtonText = setButtonText,
			buildTab = buildTab,
			showPage = showPage,
			listOf = listOf,
			fill = function(list: List?, entries: { Entry }, isChosen: (string) -> boolean, onClick: (string) -> ())
				fill(current, list, entries, isChosen, onClick)
			end,
			repaintSelection = repaintSelection,
			onActivated = function(path: string, handler: () -> ())
				onActivated(current, path, handler)
			end,
			textBox = textBox,
			labelIn = labelIn,
			send = send,
			setStatus = setStatus,
			chosen = function(): Player
				return targetOrNil() or localPlayer
			end,
			alive = function(): boolean
				return screen == current
			end,
			isOpen = function(): boolean
				return isOpen
			end,
		}
		local ok, err = pcall(TargetBoosts.Bind, current.targetBoosts)
		if not ok then
			reportOnce("target-boosts", `[Admin] TargetBoostSection pas branchée : {err}`)
		end
	end
	local v5 = current.v5
	if v5 ~= nil then -- L-856 : THEMES, − / + de BASE, RESET par poste ; avant bindTabs (onglet THEMES de repli)
		for _, step in { PanelV5.BindThemes, PanelV5.BindBase, PanelV5.BindReset } do
			local ok, err = pcall(step, v5)
			if not ok then
				reportOnce(`v5:{err}`, `[Admin] panneau v5 : {err}`)
			end
		end
		if PanelV6 ~= nil then -- L-857 : onglets v6 permis par le serveur (attribut), avant bindTabs (onglets de repli)
			local ok, err = pcall(PanelV6.Bind, v5)
			if not ok then
				reportOnce(`v6:{err}`, `[Admin] panneau v6 : {err}`)
			end
		end
	end
	bindTabs(current, gui)
	if current.f2r and v5 ~= nil then -- L-910 : sortes CASH, SPEED, MEGA de GIVE et argent / vitesse de la cible dans STATS
		pcall(PanelF2R.BindKinds, v5, function(page: string)
			local showTab = current.showTab
			if showTab then
				showTab(page)
			end
		end)
		pcall(PanelF2R.BindNow, v5)
	end

	current.events = if isV16 then nil else listOf(gui, "EventList.Template") -- L-1055 : EventList branchée par bindAbuse
	-- L-901 point 3 (Features.AdminEventsAllServers) : portée THIS SERVER / ALL SERVERS d'EventsSection ; coupé : nil, comme avant.
	local eventsHere: any = nil
	if v5 ~= nil and not isV16 then
		local ok, getter = pcall(PanelV5.EventsScope, v5)
		eventsHere = if ok then getter else nil
	end
	fill(current, current.events, AdminLists.Entries("Events"), function(_id: string): boolean
		return false
	end, function(id: string)
		if current.v5 ~= nil and v5On() then
			-- L-856 : l'événement live en cours s'arrête d'un appui ; L-901 : ALL SERVERS = StartEventAll
			PanelV5.EventClick(current.v5, id, eventsHere ~= nil and (eventsHere :: any)() == false)
			return
		end
		send("StartEvent", nil, id)
	end)
	if v5 ~= nil then
		local labels: { [string]: string } = {}
		for _, entry in AdminLists.Entries("Events") do
			labels[entry.Id] = entry.Label
		end
		pcall(PanelV5.BindEvents, v5, current.events, labels)
	end
	local zones = listOf(gui, "ZoneList.Template")
	fill(current, zones, AdminLists.Entries("Zones"), function(_id: string): boolean
		return false
	end, function(id: string)
		send("Teleport", tonumber(id))
	end)
	if current.v16 ~= nil and zones then
		PanelV16.PaintZones(zones.copies)
	end

	-- L-918 (maquette F2R v10) : ResetProfileButton ouvre ResetConfirm (Admin/PanelV5.BindReset) ; plus de double clic.
	local resetTaken = v5 ~= nil and (v5 :: any).resetProfileTaken == true
	if not resetTaken then
		onActivated(current, "ResetProfileButton", function()
			local now = os.clock()
			local armed = resetArmedAt
			if armed ~= nil and now - armed <= RESET_WINDOW then
				resetArmedAt = nil
				if current.resetLabel and current.resetText then
					current.resetLabel.Text = current.resetText
				end
				send("ResetProfile", nil, Admin.ResetConfirm)
				return
			end
			resetArmedAt = now
			setStatus(Admin.Messages.ConfirmReset)
			if current.resetLabel then
				current.resetLabel.Text = Admin.Messages.ConfirmReset
			end
			task.delay(RESET_WINDOW, function()
				if resetArmedAt == now then
					resetArmedAt = nil
					if current.resetLabel and current.resetText then
						current.resetLabel.Text = current.resetText
					end
				end
			end)
		end)
	end

	table.insert(current.connections, Players.PlayerAdded:Connect(function()
		refreshPlayers(current)
	end))
	table.insert(current.connections, Players.PlayerRemoving:Connect(function(player: Player)
		if player == target then
			target = nil
			setStatus(`{player.Name} left the server. Target is back to You.`)
		end
		task.defer(refreshPlayers, current)
	end))
	refreshPlayers(current)
	refreshChoices(current)
	applyRules(current) -- 10/12 (AdminProdSafety) : boutons refusés en PROD cachés
end

-- L-910 point 8 : l'écran du panel : UI_Admin_F2R de Clément (interrupteur allumé, s'il est là), sinon UI_Admin.
local function pickScreen(playerGui: Instance): ScreenGui?
	if PanelF2R ~= nil and f2rOn() then
		local f2r = playerGui:FindFirstChild(PanelF2R.Screen)
		if f2r and f2r:IsA("ScreenGui") then
			return f2r :: ScreenGui
		end
	end
	local found = playerGui:FindFirstChild(SCREEN)
	return if found and found:IsA("ScreenGui") then found :: ScreenGui else nil
end

-- Écran arrivé dans PlayerGui (ou déjà là au démarrage) : branché comme avant ; interrupteur allumé, l'écran F2R prend la
-- place et l'ancien UI_Admin reste fermé (comme bind le fermait).
local function bindChild(playerGui: Instance, child: ScreenGui)
	if screen ~= nil and screen.v16 ~= nil and screen.gui.Parent ~= nil then
		child.Enabled = false -- L-1055 : le panneau v16 est en service
		return
	end
	local f2rName = if PanelF2R ~= nil and f2rOn() then PanelF2R.Screen else nil
	if child.Name == f2rName then
		local other = playerGui:FindFirstChild(SCREEN)
		if other and other:IsA("ScreenGui") then
			other.Enabled = false
		end
		bind(child)
	elseif child.Name == SCREEN then
		local f2r = if f2rName then playerGui:FindFirstChild(f2rName) else nil
		if f2r and f2r:IsA("ScreenGui") then
			child.Enabled = false
			return
		end
		bind(child)
	end
end

-- L-1055 : `gui`, ou une copie neuve de StarterGui s'il a déjà été branché (retour à cet écran après l'autre).
local function fresh(gui: ScreenGui): ScreenGui
	if not used[gui] then
		return gui
	end
	local model = game:GetService("StarterGui"):FindFirstChild(gui.Name)
	if model == nil or not model:IsA("ScreenGui") then
		return gui
	end
	local copy = model:Clone()
	local parent = gui.Parent
	gui:Destroy()
	copy.Enabled = false
	copy.Parent = parent
	return copy
end

-- L-1055 : l'écran v16 de cet appareil prend la place à l'ouverture ; coupé, absent ou incomplet, l'ancien la reprend.
local function chooseV16()
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	if PanelV16 == nil or playerGui == nil then
		return
	end
	local wanted: ScreenGui? = PanelV16.Pick(playerGui)
	local current = screen
	if wanted ~= nil then
		if current == nil or current.gui ~= wanted then
			bind(fresh(wanted))
		end
	elseif current ~= nil and current.v16 ~= nil then
		local before = pickScreen(playerGui)
		if before then
			bind(fresh(before))
		end
	end
end

-- L-1055 : MEGA d'une v16 sans TargetBoostSection : le panneau d'avant, sur sa page des boosts d'un joueur, même cible ; fermé puis rouvert, la v16
-- revient (chooseV16).
openMega = function()
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	local before = if playerGui then pickScreen(playerGui) else nil
	if before == nil then
		setStatus("MEGA: the previous panel is not in the game.")
		return
	end
	close()
	bind(fresh(before))
	local current = screen
	if current == nil then
		return
	end
	isOpen = true
	refreshPlayers(current)
	Motion.Open(current.gui)
	local showMega: (() -> ())? = if current.v5 ~= nil then (current.v5 :: any).showMega else nil
	local showTab = current.showTab
	if showTab then
		showTab(if showMega then "GiveSection" else "TargetBoostSection")
	end
	if showMega then
		showMega()
	end
	setStatus("Previous panel. Close and reopen to get back.")
end

local function open()
	if not isAdmin() then
		return
	end
	chooseV16()
	local current = screen
	if current == nil or current.gui.Parent == nil then
		local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
		local found = if playerGui then pickScreen(playerGui) else nil
		if found == nil or not found:IsA("ScreenGui") then
			reportOnce("screen", `[Admin] écran {SCREEN} absent de PlayerGui : le panel ne s'ouvre pas`)
			return
		end
		bind(found :: ScreenGui)
		current = screen
	end
	if current == nil then
		return
	end
	isOpen = true
	refreshPlayers(current)
	if current.v16 ~= nil then
		PanelV16.Opened(current.v5)
	end
	Motion.Open(current.gui)
end

local function toggleScreen()
	if isOpen then
		close()
	else
		open()
	end
end

local function showButton()
	local button = hudButton
	if button then
		button.Visible = isAdmin() and next(hiddenBy) == nil
	end
	if not isAdmin() and isOpen then
		close()
	end
end

-- Vague 38 (L-135 point 3) : `reason` (ex. « PawnShop ») cache AdminButton tant qu'il le demande ; le bouton revient
-- quand plus aucun écran ne le cache (et seulement pour un admin). Le panel ouvert reste ouvert.
function AdminController.SetHidden(reason: string, hidden: boolean)
	if hidden then
		hiddenBy[reason] = true
	else
		hiddenBy[reason] = nil
	end
	showButton()
end

local function bindHud(gui: Instance)
	local found = Find.path(gui, HUD_BUTTON)
	if found == nil or not found:IsA("GuiButton") then
		reportOnce("hud", `[Admin] {HUD}.{HUD_BUTTON} introuvable ou pas un bouton : le panel ne s'ouvre pas`)
		return
	end
	local button = found :: GuiButton
	if hudButton == button then
		return
	end
	hudButton = button
	Motion.Activated(button):Connect(toggleScreen)
	showButton()
end

------------------------------------------------------------------------------

function AdminController.Start()
	local ok, result = pcall(function()
		return require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
	end)
	if ok then
		net = result
		net.Client.AdminResult:Connect(function(commandId: string, done: boolean, message: string)
			if commandId == "ForceNextUnbox" and nextBox ~= nil and screen ~= nil and screen.v16 ~= nil then -- L-1055 point 8
				if done then
					message ..= " · press again to cancel"
				else
					nextBox = nil
				end
			end
			setStatus(if PanelV16 ~= nil then PanelV16.StatusText(commandId, done, message) else message)
		end)
	end
	localPlayer:GetAttributeChangedSignal(ADMIN_ATTRIBUTE):Connect(showButton)
	-- Cantin (10/12, AdminProdSafety) : environnement ou règles changés par le serveur (simulation posée ou retirée).
	local function onContext()
		local current = screen
		if current then
			updateBar(current)
			applyRules(current)
		end
	end
	localPlayer:GetAttributeChangedSignal(SAFETY.EnvAttribute):Connect(onContext)
	localPlayer:GetAttributeChangedSignal(SAFETY.RulesAttribute):Connect(onContext)
	if AdminAbuse ~= nil then -- 11/12 : onglet ADMIN ABUSE montré ou caché par le serveur
		localPlayer:GetAttributeChangedSignal(AdminAbuse.OnAttribute):Connect(function()
			local current = screen
			if current then
				showAbuse(current.gui)
			end
		end)
	end
	if TargetBoosts ~= nil then -- L-797 : onglet TARGET BOOSTS montré ou caché par le serveur
		localPlayer:GetAttributeChangedSignal(TargetBoosts.OnAttributeName()):Connect(function()
			local current = screen
			if current and current.targetBoosts then
				TargetBoosts.Show(current.targetBoosts)
			end
		end)
	end
	if PanelV6 ~= nil then -- L-857 : onglets v6 permis par le serveur (attribut) et leurs réponses (AdminPanelData)
		localPlayer:GetAttributeChangedSignal(Admin.PanelV6.TabsAttribute):Connect(function()
			local current = screen
			if current and current.v5 then
				pcall(PanelV6.Bind, current.v5)
				bindTabs(current, current.gui) -- onglet de repli ajouté après coup : branché aussi
			end
		end)
		local remote = if net then (net.Client :: any).AdminPanelData else nil
		if remote ~= nil then
			remote:Connect(function(tab: string, json: string)
				PanelV6.Receive(tab, json)
			end)
		end
	end
	if AdminAnnounce ~= nil then -- 11/12 (Cantin) : onglet ANNOUNCE montré ou caché par le serveur
		localPlayer:GetAttributeChangedSignal(AdminAnnounce.OnAttribute):Connect(function()
			local current = screen
			if current then
				showAnnounce(current.gui)
			end
		end)
	end

	local playerGui = localPlayer:WaitForChild("PlayerGui")
	playerGui.ChildAdded:Connect(function(child: Instance)
		if not child:IsA("ScreenGui") then
			return
		end
		if screen ~= nil and screen.gui == child then
			return -- L-1055 : la copie neuve de MEGA, annoncée après coup : déjà branchée et ouverte
		end
		if child.Name == SCREEN or (PanelF2R ~= nil and child.Name == PanelF2R.Screen) then
			bindChild(playerGui, child :: ScreenGui) -- L-910 : UI_Admin_F2R (interrupteur allumé) ou UI_Admin
		elseif child.Name == HUD then
			bindHud(child)
		end
	end)
	local existing = pickScreen(playerGui)
	if existing then
		bindChild(playerGui, existing)
	end
	local hud = playerGui:FindFirstChild(HUD)
	if hud and hud:IsA("ScreenGui") then
		bindHud(hud)
	end
end

return AdminController

--!strict
-- Titres au-dessus de la tête (L-394, L-741 ; Features.PlayerTitles / PlayerTitlesDev). Lu par PlayerTitleService
-- (serveur : qui possède quel titre, titre choisi sauvegardé, remote EquipTitle), PlayerTitleController (client :
-- BB_PlayerTag de Clément sur la tête de chaque joueur) et InventoryController (onglet TITLES de UI_Inventory).
--
-- Qui possède quel titre (décidé par le serveur seul, Titles.Owned ; le client ne fait que choisir parmi eux) :
--   Owner   un UserId de OwnerUserIds, et rien d'autre (Cantin, 11/12 : exactement deux comptes ; plus de règle par
--           rang ni par rôle du groupe) ;
--   Tester  rôle du groupe du studio (Config/Admin.GroupId ; 0 = le groupe propriétaire du jeu) de TesterRoles
--           (« Beta Tester », L-155) ; ou un UserId de TesterUserIds ;
--   OG      (Cantin, 12/12) seulement par le jour 2 des récompenses du jour (Features.DailyJ2OGTitle, RewardService : champ
--           TitleOG du profil, gardé pour toujours), plus un UserId de OGUserIds (liste à la main, vide). Plus de règle
--           par la date de création du profil (la fenêtre de la première semaine est retirée).
--   VIP     (L-804, Features.VIPPass) le gamepass VIP (MonetizationService.HasPass), aussi acheté en cours de partie ;
--           absent de List quand l'offre VIP est coupée.
--   NightSurvivor  (L-1043, Features.NightQuests) nuits gagnées du profil (Config/NightQuests, première nuit) ; absent de List coupé ;
--           jamais proposé ni donné par GIVE TITLE (Clément, 24/12).
-- Chaque titre se gagne seul (un compte peut en avoir plusieurs) ; le joueur en montre un seul, ou aucun.
-- En Studio, avec StudioGrantAll, tout joueur possède tous les titres (pour essayer l'onglet et les styles).
-- Styles (dégradé, contour, mouvement) : ReplicatedStorage/Assets/UI/BB_PlayerTag/TitleStyles/<Id> de Clément ; Label
-- ici n'est qu'un repli (l'attribut Label du style passe d'abord). Desc : texte de TitleDesc dans l'inventaire.
-- Textes du jeu en anglais. Valeurs V0 proposées (Cantin, 11/12), absentes du doc sauf mention.
--
-- API :
--   Titles.List, Titles.ById
--   Titles.Owned(info) -> { string }        Id possédés, dans l'ordre de List ; info = { UserId, Rank, Role, Studio, OG }
--   Titles.Pack(ids) -> string?             « Owner,Tester » pour l'attribut OwnedAttribute ; nil si vide
--   Titles.Unpack(value) -> { string }      Id connus lus sur l'attribut, dans l'ordre de List, sans doublon
--   Titles.Sanitize(value) -> string        titre sauvegardé lisible : un Id connu, sinon "" (aucun)
--   Titles.CanEquip(owned, id) -> boolean   "" (aucun titre) toujours ; sinon un Id connu présent dans `owned`

local DeepFreeze = require(script.Parent.DeepFreeze)

export type Title = {
	Id: string, -- nom du style dans TitleStyles et valeur sauvegardée
	Label: string, -- repli du texte au-dessus de la tête (attribut Label du style d'abord)
	Desc: string, -- TitleDesc de la carte de l'inventaire
	Weekly: boolean?, -- L-856 : titre de la semaine (AWARD de l'admin, AdminTitlesService), absent = titre ordinaire
	Event: boolean?, -- titre de fête (Config/Countdown, CountdownService) : gagné par la présence, gardé pour toujours
}

-- Ce que le serveur sait d'un joueur pour décider (PlayerTitleService) : rang et nom de rôle dans le groupe du
-- studio (0 et "" : pas membre, ou groupe pas lu) ; OG : champ TitleOG du profil (OG gagné et sauvegardé).
export type Info = {
	UserId: number,
	Rank: number,
	Role: string,
	Studio: boolean,
	OG: boolean?,
	VIP: boolean?, -- L-804 : gamepass VIP possédé (MonetizationService.HasPass, lu par PlayerTitleService)
	NightsSurvived: number?, -- L-1043 : nuits gagnées (champ du profil)
}

local List: { Title } = {
	-- Ordre de Clément (BB_PlayerTag v2) ; Desc de « Owner » : sa maquette (« Game owner ») ; les deux autres V0.
	{ Id = "Owner", Label = "OWNER", Desc = "Game owner" },
	{ Id = "OG", Label = "OG", Desc = "OG player" },
	{ Id = "Tester", Label = "TESTER", Desc = "Beta tester" },
}

-- L-804 (Clément, accord de Cantin, 12/12 ; Features.VIPPass) : titre « VIP » du gamepass VIP, en dernier, seulement si
-- l'offre VIP est allumée dans ce jeu (Config/Monetization.VIP.Live, cherché sans erreur : absent d'un banc = coupé).
-- Coupé : les trois titres d'avant, exactement. Desc : V0 d'ECO-001 section 9 (« VIP pass »).
do
	local live = false
	local ok, found = pcall(function(): any
		return script.Parent:FindFirstChild("Monetization")
	end)
	if ok and found ~= nil then
		local loaded, monetization = pcall(require, found :: any)
		live = loaded and type(monetization) == "table" and type(monetization.VIP) == "table" and monetization.VIP.Live == true
	end
	if live then
		table.insert(List, { Id = "VIP", Label = "VIP", Desc = "VIP pass" })
	end
end

-- L-856 (Clément ; Features.AdminTitlesTab, ou AdminTitlesTabDev dans le jeu DEV, TEST, LAB : Config/ProductIds.IsDev ; cherchés
-- sans erreur, absents d'un banc = coupé) : titres de la semaine, en fin de liste, Weekly = true : donnés par AWARD au n° 1 du
-- classement lié (AdminTitlesService, Config/Admin.PanelV6.Titles), jusqu'au lundi 00:00 UTC ; jamais par GIVE TITLE. Labels et
-- Desc V0. Coupé : la liste d'avant, exactement.
do
	local on = false
	pcall(function()
		local features: any = (require :: any)(script.Parent:FindFirstChild("Features"))
		local products = script.Parent:FindFirstChild("ProductIds")
		local dev = products ~= nil and (require :: any)(products).IsDev == true
		on = features.AdminTitlesTab == true or (features.AdminTitlesTabDev == true and dev)
	end)
	if on then
		table.insert(List, { Id = "Fastest", Label = "FASTEST", Desc = "Fastest of the week", Weekly = true })
		table.insert(List, { Id = "Richest", Label = "RICHEST", Desc = "Richest of the week", Weekly = true })
		table.insert(List, { Id = "BestThief", Label = "BEST THIEF", Desc = "Best thief of the week", Weekly = true })
	end
end

-- Idée 8 du 22/12 (Features.CelebrationCountdown / …Dev ; cherchés sans erreur, absents d'un banc = coupé) : titres de fête
-- (Config/Countdown.Titles), en fin de liste, notés dans TitlesGranted par CountdownService. Weekly = true aussi : jamais proposés
-- ni donnés par GIVE TITLE ; Event = true : lus dans le profil et gardés. Coupé : la liste d'avant ; le profil garde le titre.
pcall(function()
	local features: any = (require :: any)(script.Parent:FindFirstChild("Features"))
	local products = script.Parent:FindFirstChild("ProductIds")
	local dev = products ~= nil and (require :: any)(products).IsDev == true
	if features.CelebrationCountdown == true or (features.CelebrationCountdownDev == true and dev) then
		for _, title in (require :: any)(script.Parent:FindFirstChild("Countdown")).Titles do
			table.insert(List, { Id = title.Id, Label = title.Label, Desc = title.Desc, Weekly = true, Event = true })
		end
	end
end)

-- L-1043 (Clément et Cantin, 24/12 ; Features.NightQuests / …Dev ; cherchés sans erreur, absents d'un banc = coupé) : titre de la
-- première nuit gagnée, en dernier ; Weekly = true : jamais proposé ni donné par GIVE TITLE. Coupé : la liste d'avant ; le profil garde son nombre de nuits.
local nightQuests: any = nil
pcall(function()
	local features: any = (require :: any)(script.Parent:FindFirstChild("Features"))
	local products = script.Parent:FindFirstChild("ProductIds")
	local dev = products ~= nil and (require :: any)(products).IsDev == true
	if features.NightQuests == true or (features.NightQuestsDev == true and dev) then
		nightQuests = (require :: any)(script.Parent:FindFirstChild("NightQuests"))
		local title = nightQuests.Title
		table.insert(List, { Id = title.Id, Label = title.Label, Desc = title.Desc, Weekly = true })
	end
end)

local ById: { [string]: Title } = {}
for _, title in List do
	assert(ById[title.Id] == nil, `Config/Titles : titre en double {title.Id}`)
	ById[title.Id] = title
end

local Titles = {
	List = List,
	ById = ById,
	-- Owner : ces comptes seulement (Cantin, 11/12) : 296770611 (IRONIX01) et 5011925897 (charmentvideo, Clément).
	-- Les mêmes que Config/Admin.UserIds aujourd'hui, mais une liste à part : un futur admin n'est pas Owner pour autant.
	OwnerUserIds = { 296770611, 5011925897 } :: { number },
	-- Tester : rôle « Beta Tester » du groupe (L-155, créé par Clément).
	TesterRoles = { "Beta Tester" } :: { string },
	TesterUserIds = {} :: { number },
	-- OG : comptes ajoutés à la main (aucun) ; sinon seul le jour 2 des récompenses le donne (champ TitleOG du profil).
	OGUserIds = {} :: { number },
	-- En Studio, tout le monde possède tous les titres (comme Config/Admin.StudioEveryone).
	StudioGrantAll = true,
	-- Lecture du groupe à l'arrivée (GroupService:GetGroupsAsync) : essais au plus, et attente (s) entre deux. V0.
	GroupReadTries = 3,
	GroupRetrySeconds = 15,
	-- Attributs du Player posés par le serveur (lus par les clients, qui n'en décident rien) :
	OwnedAttribute = "TitlesOwned", -- titres possédés, « Owner,Tester » ; absent = aucun
	EquippedAttribute = "PlayerTitle", -- titre montré au-dessus de la tête ; absent = aucun
	-- Billboard de Clément (ReplicatedStorage/Assets/UI) et ses éléments (L-394).
	Billboard = "BB_PlayerTag",
	NameLabel = "Tag.NameLabel",
	TitleLabel = "Tag.TitleLabel",
	StylesFolder = "TitleStyles",
	-- Longueur maximale d'un Id envoyé par EquipTitle (Net/Definitions).
	MaxIdLength = 32,
}

local function has(list: { number }, userId: number): boolean
	return table.find(list, userId) ~= nil
end

local function hasRole(list: { string }, role: string): boolean
	return role ~= "" and table.find(list, role) ~= nil
end

local function ownsTitle(id: string, info: Info): boolean
	if info.Studio and Titles.StudioGrantAll then
		return true
	end
	if id == "Owner" then
		return has(Titles.OwnerUserIds, info.UserId)
	elseif id == "Tester" then
		return hasRole(Titles.TesterRoles, info.Role) or has(Titles.TesterUserIds, info.UserId)
	elseif id == "OG" then
		return info.OG == true or has(Titles.OGUserIds, info.UserId)
	elseif id == "VIP" then
		return info.VIP == true -- L-804 : le gamepass seul (dans la liste seulement offre VIP allumée)
	elseif nightQuests ~= nil and id == nightQuests.Title.Id then
		return nightQuests.Has(info.NightsSurvived, "Title") -- L-1043
	end
	return false
end

function Titles.Owned(info: Info): { string }
	local owned: { string } = {}
	for _, title in List do
		if ownsTitle(title.Id, info) then
			table.insert(owned, title.Id)
		end
	end
	return owned
end

function Titles.Pack(ids: { string }): string?
	if #ids == 0 then
		return nil
	end
	return table.concat(ids, ",")
end

function Titles.Unpack(value: any): { string }
	local found: { [string]: boolean } = {}
	if type(value) == "string" then
		for id in string.gmatch(value, "[^,]+") do
			found[id] = true
		end
	end
	local list: { string } = {}
	for _, title in List do
		if found[title.Id] then
			table.insert(list, title.Id)
		end
	end
	return list
end

function Titles.Sanitize(value: any): string
	if type(value) == "string" and ById[value] ~= nil then
		return value
	end
	return ""
end

function Titles.CanEquip(owned: { string }, id: any): boolean
	if id == "" then
		return true
	end
	return type(id) == "string" and ById[id] ~= nil and table.find(owned, id) ~= nil
end

return DeepFreeze(Titles)

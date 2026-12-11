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
--   OG      (Cantin, 11/12) les joueurs arrivés la première semaine après la sortie. Gagné une fois pour toutes (champ
--           TitleOG du profil, gardé même après la fenêtre) quand le profil a été créé dans la fenêtre (Titles.EarnsOG) :
--           fin = clé ConfigService OGEndKey (secondes unix UTC ; le samedi 16 h de Paris qui suit la sortie ; absente,
--           0 ou illisible : personne ne le gagne) ; début = clé OGStartKey si > 0 (la sortie), sinon fin − OGWindowSeconds.
--           Chaque jeu (PROD, DEV, TEST) a ses clés. Aussi : un UserId de OGUserIds (liste vide).
-- Chaque titre se gagne seul (un compte peut en avoir plusieurs) ; le joueur en montre un seul, ou aucun.
-- En Studio, avec StudioGrantAll, tout joueur possède tous les titres (pour essayer l'onglet et les styles).
-- Styles (dégradé, contour, mouvement) : ReplicatedStorage/Assets/UI/BB_PlayerTag/TitleStyles/<Id> de Clément ; Label
-- ici n'est qu'un repli (l'attribut Label du style passe d'abord). Desc : texte de TitleDesc dans l'inventaire.
-- Textes du jeu en anglais. Valeurs V0 proposées (Cantin, 11/12), absentes du doc sauf mention.
--
-- API :
--   Titles.List, Titles.ById
--   Titles.Owned(info) -> { string }        Id possédés, dans l'ordre de List ; info = { UserId, Rank, Role, Studio, OG }
--   Titles.EarnsOG(createdAt, startUnix, endUnix) -> boolean   profil créé à createdAt dans la fenêtre OG (secondes unix)
--   Titles.Pack(ids) -> string?             « Owner,Tester » pour l'attribut OwnedAttribute ; nil si vide
--   Titles.Unpack(value) -> { string }      Id connus lus sur l'attribut, dans l'ordre de List, sans doublon
--   Titles.Sanitize(value) -> string        titre sauvegardé lisible : un Id connu, sinon "" (aucun)
--   Titles.CanEquip(owned, id) -> boolean   "" (aucun titre) toujours ; sinon un Id connu présent dans `owned`

local DeepFreeze = require(script.Parent.DeepFreeze)

export type Title = {
	Id: string, -- nom du style dans TitleStyles et valeur sauvegardée
	Label: string, -- repli du texte au-dessus de la tête (attribut Label du style d'abord)
	Desc: string, -- TitleDesc de la carte de l'inventaire
}

-- Ce que le serveur sait d'un joueur pour décider (PlayerTitleService) : rang et nom de rôle dans le groupe du
-- studio (0 et "" : pas membre, ou groupe pas lu) ; OG : champ TitleOG du profil (OG gagné et sauvegardé).
export type Info = {
	UserId: number,
	Rank: number,
	Role: string,
	Studio: boolean,
	OG: boolean?,
}

local List: { Title } = {
	-- Ordre de Clément (BB_PlayerTag v2) ; Desc de « Owner » : sa maquette (« Game owner ») ; les deux autres V0.
	{ Id = "Owner", Label = "OWNER", Desc = "Game owner" },
	{ Id = "OG", Label = "OG", Desc = "OG player" },
	{ Id = "Tester", Label = "TESTER", Desc = "Beta tester" },
}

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
	-- OG : comptes ajoutés à la main (aucun) ; la règle de la première semaine passe par les clés ci-dessous.
	OGUserIds = {} :: { number },
	-- OG (Cantin, 11/12) : clés ConfigService (Creator Hub > le jeu > Configs, type nombre, secondes unix UTC), relues par
	-- le serveur toutes les OGRefreshSeconds s (sans republier). OGEndKey : fin de la fenêtre, le samedi 16 h de Paris
	-- qui suit la sortie ; absente, 0, négative ou illisible : personne ne gagne OG. OGStartKey (facultative, V0) : début
	-- de la fenêtre, la sortie ; absente ou 0 : fin − OGWindowSeconds (une semaine). V0 (Cantin, 11/12) : seul un profil
	-- CRÉÉ dans la fenêtre gagne OG (un compte déjà venu avant, testeurs compris, ne le gagne pas en se connectant).
	OGEndKey = "OG_EndUnix",
	OGStartKey = "OG_StartUnix",
	OGWindowSeconds = 7 * 86400,
	OGRefreshSeconds = 60,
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
	end
	return false
end

local function isNumber(value: any): boolean
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

function Titles.EarnsOG(createdAt: any, startUnix: any, endUnix: any): boolean
	if not isNumber(createdAt) or not isNumber(endUnix) or createdAt <= 0 or endUnix <= 0 then
		return false
	end
	local start = if isNumber(startUnix) and startUnix > 0 then startUnix else endUnix - Titles.OGWindowSeconds
	return createdAt >= start and createdAt < endUnix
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

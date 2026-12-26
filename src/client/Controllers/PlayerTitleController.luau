--!strict
-- PlayerTitleController (L-394, L-741 ; Features.PlayerTitles / PlayerTitlesDev ; client) : le nom et le titre au-dessus
-- de la tête de chaque joueur, le joueur local compris.
--
-- Contrat (Config/Titles, Contract/UI) : billboard modèle ReplicatedStorage/Assets/UI/BB_PlayerTag de Clément, sans
-- script : Tag/NameLabel (le nom), Tag/TitleLabel (le titre, caché sans titre), dossier TitleStyles/<Id> (Owner, OG,
-- Tester) au modèle de Assets/UI/MutationStyles. Le serveur (PlayerTitleService) pose sur chaque Player l'attribut
-- PlayerTitle = titre montré (absent = aucun).
-- Pour chaque joueur : une copie du billboard (sans son dossier TitleStyles) sur la tête de son personnage (Adornee =
-- Head), NameLabel = DisplayName ; avec un titre : TitleLabel = attribut Label de son style (repli : Config/Titles),
-- dégradé, contour et mouvement du style joués par MutationFxController.StyleTextWith (Spin, Pulse, Scan… comme les
-- étiquettes de mutation). Le nom de Roblox est caché (Humanoid.DisplayDistanceType = None, remis à None si un autre
-- code le rend pendant que le billboard est là : fin d'invisibilité de PotionController, par exemple). Refait à chaque
-- personnage, mis à jour quand PlayerTitle change.
-- Un joueur loin (StreamingEnabled) a un personnage sans tête, aussi longtemps qu'il reste loin, et ce que le client a posé
-- peut se perdre quand il s'éloigne puis revient : le personnage est donc suivi (Head et Humanoid ajoutés ou retirés,
-- personnage revenu dans le monde) et l'étiquette est reposée à ce moment-là, une seule par tête.
-- Déguisé (attribut de Config/Disguise) : aucune étiquette neuve, le déguisement change la tête ; posée à la fin.
-- Replis : billboard absent : rien n'est posé et le nom de Roblox reste ; style absent : le texte seul (dégradé de
-- Clément) ; MutationFxController absent : pas de mouvement. Le code ne change ni taille, ni hauteur, ni couleur de base.
-- Cohabitation (V0) : le titre de renaissance (RebirthTitleController, BB_RebirthTitle) reste un billboard à part, que
-- ce code ne touche pas.
--
-- API (client) : aucune.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Disguise = require(Config:WaitForChild("Disguise"))
local Titles = require(Config:WaitForChild("Titles"))
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))
local Contract = Shared:WaitForChild("Contract")
local Find = require(Contract:WaitForChild("Find"))
local UI = require(Contract:WaitForChild("UI"))

local HEAD = "Head"
local IS_STUDIO = RunService:IsStudio()

-- Personnage suivi d'un joueur ; humanoid : celui dont le nom de Roblox est gardé caché.
type Follow = { character: Model, humanoid: Humanoid?, links: { RBXScriptConnection } }

local PlayerTitleController = {}

local reported: { [string]: boolean } = {}
local follows: { [Player]: Follow } = {}

local function reportOnce(key: string, message: string)
	if IS_STUDIO and not reported[key] then
		reported[key] = true
		print(`[PlayerTitle] {message}`)
	end
end

-- MutationFxController (styles et mouvement), chargé au premier besoin ; nil sans lui.
local mutationFx: any = false
local function fx(): any
	if mutationFx == false then
		mutationFx = nil
		local module = script.Parent:FindFirstChild("MutationFxController")
		if module and module:IsA("ModuleScript") then
			local ok, result = pcall(require, module)
			if ok and type(result) == "table" and type(result.StyleTextWith) == "function" then
				mutationFx = result
			end
		end
	end
	return mutationFx
end

-- Billboard modèle de Clément, ou nil.
local function template(): BillboardGui?
	local current: Instance? = ReplicatedStorage
	for _, segment in UI.BillboardFolder do
		current = if current then current:FindFirstChild(segment) else nil
	end
	local found = if current then current:FindFirstChild(Titles.Billboard, true) else nil
	if found and found:IsA("BillboardGui") then
		return found
	end
	reportOnce("billboard", `{Titles.Billboard} absent de ReplicatedStorage.{table.concat(UI.BillboardFolder, ".")} : nom de Roblox gardé, pas de titre`)
	return nil
end

local function textLabel(root: Instance, path: string): TextLabel?
	local found = Find.path(root, path)
	return if found and found:IsA("TextLabel") then found :: TextLabel else nil
end

local function headOf(character: Model): BasePart?
	local head = character:FindFirstChild(HEAD)
	return if head and head:IsA("BasePart") then head else nil
end

-- Cache le nom de Roblox de `humanoid`, et le recache tant que le billboard est sur la tête du moment.
local function hideRobloxName(follow: Follow, humanoid: Humanoid)
	if humanoid.DisplayDistanceType ~= Enum.HumanoidDisplayDistanceType.None then
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	end
	if follow.humanoid == humanoid then
		return
	end
	follow.humanoid = humanoid
	table.insert(follow.links, humanoid:GetPropertyChangedSignal("DisplayDistanceType"):Connect(function()
		local head = headOf(follow.character)
		if humanoid.DisplayDistanceType ~= Enum.HumanoidDisplayDistanceType.None and head and head:FindFirstChild(Titles.Billboard) then
			humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end
	end))
end

-- Pose ou met à jour le billboard de `player` sur son personnage suivi.
local function refresh(player: Player)
	local follow = follows[player]
	local head = if follow then headOf(follow.character) else nil
	if follow == nil or head == nil then
		return
	end
	local model = template()
	if model == nil then
		return
	end
	local billboard = head:FindFirstChild(Titles.Billboard)
	if billboard == nil then
		if player:GetAttribute(Disguise.Attributes.Zone) ~= nil then
			return
		end
		local copy = model:Clone()
		local styles = copy:FindFirstChild(Titles.StylesFolder)
		if styles then
			styles:Destroy() -- les styles sont lus sur le modèle
		end
		copy.Adornee = head
		copy.Enabled = true
		copy.Parent = head
		billboard = copy
	end
	local root = billboard :: Instance
	local nameLabel = textLabel(root, Titles.NameLabel)
	if nameLabel and nameLabel.Text ~= player.DisplayName then
		nameLabel.Text = player.DisplayName
	end
	local titleLabel = textLabel(root, Titles.TitleLabel)
	if titleLabel then
		local id = player:GetAttribute(Titles.EquippedAttribute)
		local title = if type(id) == "string" then Titles.ById[id] else nil
		local stylesFolder = model:FindFirstChild(Titles.StylesFolder)
		local style = if title and stylesFolder then stylesFolder:FindFirstChild(title.Id) else nil
		if title and style == nil then
			reportOnce(`style:{title.Id}`, `{Titles.Billboard}.{Titles.StylesFolder}.{title.Id} absent : titre {title.Id} sans style`)
		end
		if title then
			local wanted = if style and type(style:GetAttribute("Label")) == "string" then style:GetAttribute("Label") :: string else title.Label
			if titleLabel.Text ~= wanted then
				titleLabel.Text = wanted
			end
		end
		titleLabel.Visible = title ~= nil
		local styler = fx()
		if styler then
			styler.StyleTextWith(titleLabel, style)
		end
	end
	local humanoid = follow.character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		hideRobloxName(follow, humanoid)
	end
end

local function unfollow(player: Player)
	local follow = follows[player]
	if follow then
		follows[player] = nil
		for _, link in follow.links do
			link:Disconnect()
		end
	end
end

-- Suit `character` : la tête et le Humanoid peuvent arriver bien après lui, partir, revenir ou être remplacés. L'étiquette est
-- posée une fois l'arrivée finie (task.defer, même image) : une scène qui cache ce personnage la note alors une seule fois.
local function followCharacter(player: Player, character: Model)
	unfollow(player)
	local function changed(child: Instance)
		if child.Name == HEAD or child:IsA("Humanoid") then
			task.defer(refresh, player)
		end
	end
	follows[player] = {
		character = character,
		humanoid = nil,
		links = {
			character.ChildAdded:Connect(changed),
			character.ChildRemoved:Connect(changed), -- l'ancienne tête peut partir après l'arrivée de la neuve
			character.AncestryChanged:Connect(function()
				if character.Parent ~= nil then
					task.defer(refresh, player)
				end
			end),
		},
	}
	refresh(player)
end

local function watch(player: Player)
	for _, attribute in { Titles.EquippedAttribute, Disguise.Attributes.Zone } do
		player:GetAttributeChangedSignal(attribute):Connect(function()
			refresh(player)
		end)
	end
	player.CharacterAdded:Connect(function(character: Model)
		followCharacter(player, character)
	end)
	local character = player.Character
	if character then
		task.spawn(followCharacter, player, character)
	end
end

function PlayerTitleController.Start()
	if not LiveFeatures.On("PlayerTitles") then
		return
	end
	Players.PlayerAdded:Connect(watch)
	Players.PlayerRemoving:Connect(unfollow)
	for _, player in Players:GetPlayers() do
		watch(player)
	end
end

return PlayerTitleController

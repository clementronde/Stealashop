--!strict
-- LockDuelController (client ; L-1036, Clément et Cantin 24/12 ; Features.LockDuelIntro / …Dev ; réglages : Config/LockTrap.Duel).
-- L'écran de duel de Clément au début du piège du verrou : le propriétaire d'un côté, les enfermés de l'autre, vrais avatars et
-- noms, puis le compteur (LockTrapController). Son module UI/DuelBandes est la copie exacte de tools/clement/duel-v1/DuelBandes
-- .luau (banc duel2412) : aucune ligne n'y change ici. Ce contrôleur lui donne les joueurs, l'heure et l'écran, rien d'autre.
--
-- Le serveur décide tout (LockTrapService) : le remote LockDuel arrive une fois par piège, Duel.Lead s avant l'ouverture. Rien ne
-- part vers le serveur. Interrupteur coupé : aucun message, ce contrôleur ne fait rien.
--   - Préparation tout de suite, écran éteint, étalée sur plusieurs images par le module ; elle travaille sur une COPIE de
--     PlayerGui/UI_LockDuel : le module laisse l'écran dans sa pose de fin (VS à taille nulle), un second duel n'y verrait plus VS.
--   - Lecture calée sur l'heure du serveur. Trop en retard (Duel.LateMax s : message ou préparation), l'écran ne s'ouvre pas.
--   - Arrêt net : joueur mort, ou plus d'état LockTrapState (sorti, boutique rendue, verrou fini, piège coupé).
--   - Écran absent, joueur parti ou erreur : pas d'écran, le compteur tout de suite ; le piège, lui, est au serveur.
--   - UI_TheftAlert et UI_Intruders cachés pendant l'écran (UI/HudMask), puis rendus. Ni caméra, ni contrôles, ni bouton touchés.
--   - Effets réduits (Settings.VfxReduced ou « Réduire les mouvements ») : image fixe du module ; réglage Shake coupé : pas de
--     tremblement de l'écran.
--
-- API (client ; banc) :
--   LockDuelController.IsBusy() -> boolean   un écran de duel est en préparation ou ouvert

local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))
local LockTrap = require(Shared:WaitForChild("Config"):WaitForChild("LockTrap"))
local Net = require(Shared:WaitForChild("Net"):WaitForChild("Net"))
local Settings = require(Shared:WaitForChild("Config"):WaitForChild("Settings"))

local UI = script.Parent:WaitForChild("UI")
local DuelBandes: any = (require :: any)(UI:WaitForChild("DuelBandes"))
local HudMask = require(UI:WaitForChild("HudMask"))
local LockTrapController = require(script.Parent:WaitForChild("LockTrapController"))

local DUEL = LockTrap.Duel
local MASK_KEY = "LockDuel"
local COPY_NAME = "LockDuelPlay" -- sans « UI_ » : les masques du HUD (fenêtre ouverte, poursuite) ne cachent pas le duel
local WEAPON_ATTRIBUTES = { "BatTool", "ToolId" } -- ToolService : la batte et les armes ; un objet tenu en main n'en a pas

type Duel = {
	StartsAt: number, -- heure serveur
	Copy: ScreenGui?,
	Play: any?, -- la lecture de DuelBandes, une fois prête
	Size: Vector2?,
	Shown: boolean,
	Over: boolean,
}

local LockDuelController = {}

local localPlayer = Players.LocalPlayer
local current: Duel? = nil
local lastId: number? = nil
local frames: RBXScriptConnection? = nil

local function log(message: string)
	if RunService:IsStudio() then
		print(`[LockDuelController] {message}`)
	end
end

local function template(): ScreenGui?
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	local screen = if playerGui then playerGui:FindFirstChild(DUEL.Screen) else nil
	return if screen and screen:IsA("ScreenGui") then screen :: ScreenGui else nil
end

local function reduced(): boolean
	if Settings.VfxReduced(localPlayer) then
		return true
	end
	local ok, value = pcall(function()
		return (game:GetService("GuiService") :: any).ReducedMotionEnabled
	end)
	return ok and value == true
end

local function alive(): boolean
	local character = localPlayer.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	return humanoid ~= nil and humanoid.Health > 0
end

-- Un joueur tel que le module l'attend : son nom, son personnage (nil : le bonhomme en blocs du module) et l'arme qu'il tient, sinon la batte.
local function fighter(player: Player): any
	local character = player.Character
	local weapon: Instance? = nil
	local held: { Instance } = if character then character:GetChildren() else {}
	for _, child in held do
		for _, attribute in WEAPON_ATTRIBUTES do
			if child:IsA("Tool") and child:GetAttribute(attribute) ~= nil then
				weapon = child
			end
		end
	end
	if weapon == nil then
		local assets = ReplicatedStorage:FindFirstChild("Assets")
		local tools = if assets then assets:FindFirstChild("Tools") else nil
		weapon = if tools then tools:FindFirstChild(DUEL.Weapon) else nil
	end
	return { nom = player.DisplayName, modele = character, arme = weapon }
end

-- Taille de l'écran ; avant sa première image, celle de la vue.
local function sizeOf(copy: ScreenGui): Vector2?
	local size: Vector2? = copy.AbsoluteSize
	if size == nil or size.X < 1 then
		local camera = Workspace.CurrentCamera
		size = if camera then camera.ViewportSize else nil
	end
	return if size and size.X >= 1 then size else nil
end

-- Fin de `duel` : tout est rendu, et le compteur du piège prend la place sans attendre son prochain passage.
local function finish(duel: Duel, why: string)
	if duel.Over then
		return
	end
	duel.Over = true
	if current == duel then
		current = nil
		if frames then
			frames:Disconnect()
			frames = nil
		end
	end
	local play, copy = duel.Play, duel.Copy
	if play and copy then -- sinon la préparation court encore : elle retire sa copie en finissant
		pcall(play.fermer)
		copy:Destroy()
	end
	if duel.Shown then
		HudMask.Pop(MASK_KEY)
	end
	log(`écran de duel fini ({why})`)
	LockTrapController.Step()
end

local function prepare(duel: Duel, owner: Player, thieves: { Player })
	local screen = template()
	if screen == nil then
		finish(duel, `{DUEL.Screen} absent`)
		return
	end
	local copy = screen:Clone()
	copy.Name = COPY_NAME
	copy.Enabled = false
	copy.Parent = screen.Parent
	duel.Copy = copy
	local cast = {}
	for _, thief in thieves do
		table.insert(cast, fighter(thief))
	end
	local size = sizeOf(copy)
	local ok, play = pcall(DuelBandes.preparer, copy, {
		proprio = fighter(owner),
		voleurs = cast,
		reduit = reduced(),
		secousse = Settings.Flag(localPlayer, "Shake"),
		taille = size,
	})
	if not ok then
		warn(`[LockDuelController] préparation : {play}`)
	end
	if not ok or duel.Over then
		copy:Destroy()
		finish(duel, "préparation en erreur")
		return
	end
	duel.Size = size
	duel.Play = play
end

-- Le module choisit le texte « VS » de secours pendant la préparation : sur un écran encore éteint, une image déjà chargée y
-- passe pour absente. Dès qu'elle est là, le texte s'en va, comme sur le dessin.
local function hideSpareText(copy: ScreenGui)
	local image = (copy :: any).Stage.Versus
	local spare = image.VersusText
	if not spare.Visible then
		return
	end
	local ok, status = pcall(function()
		return ContentProvider:GetAssetFetchStatus(image.Image)
	end)
	if image.IsLoaded or (ok and status == Enum.AssetFetchStatus.Success) then
		spare.Visible = false
	end
end

local function step(duel: Duel)
	local t = Workspace:GetServerTimeNow() - duel.StartsAt
	if t < 0 then
		return
	end
	if not alive() or localPlayer:GetAttribute(LockTrap.StateAttribute) == nil then
		finish(duel, "mort ou sorti du piège")
		return
	end
	if not duel.Shown and t > DUEL.LateMax then
		finish(duel, "message ou avatars trop en retard")
		return
	end
	local play, copy = duel.Play, duel.Copy
	if play == nil or copy == nil then
		return
	end
	if not duel.Shown then
		duel.Shown = true
		-- Also : UI_TheftAlert n'obéit qu'aux masques qui le nomment (HeistFeel.NeverMask).
		HudMask.Push(MASK_KEY, { HideScreens = DUEL.HideScreens, Also = DUEL.HideScreens })
	end
	local size, before = sizeOf(copy), duel.Size
	if size and (before == nil or size.X ~= before.X or size.Y ~= before.Y) then
		duel.Size = size
		play.ajuster(size)
	end
	hideSpareText(copy)
	if play.poser(t) ~= true then
		finish(duel, "fini")
	end
end

local function onDuel(duelId: number, ownerId: number, startsAt: number, ...: number)
	if duelId == lastId then
		return
	end
	lastId = duelId
	if current then
		finish(current, "un autre commence")
	end
	local owner = Players:GetPlayerByUserId(ownerId)
	local thieves: { Player } = {}
	for _, userId in { ... } do
		local thief = Players:GetPlayerByUserId(userId)
		if thief then
			table.insert(thieves, thief)
		end
	end
	if owner == nil or #thieves == 0 then
		log("joueur parti : pas d'écran de duel")
		return
	end
	local duel: Duel = { StartsAt = startsAt, Copy = nil, Play = nil, Size = nil, Shown = false, Over = false }
	current = duel
	frames = RunService.RenderStepped:Connect(function()
		local ok, err = pcall(step :: any, duel)
		if not ok then
			warn(`[LockDuelController] {err}`)
			finish(duel, "erreur")
		end
	end)
	task.spawn(prepare, duel, owner, thieves)
end

function LockDuelController.IsBusy(): boolean
	return current ~= nil
end

function LockDuelController.Init()
	LockTrapController.Covered = LockDuelController.IsBusy
	Net.Client.LockDuel:Connect(onDuel)
end

-- Les images de l'écran en mémoire avant le premier duel.
function LockDuelController.Start()
	if not LiveFeatures.On("LockDuelIntro") then
		return
	end
	local playerGui = localPlayer:WaitForChild("PlayerGui")
	local screen = playerGui:WaitForChild(DUEL.Screen, 60)
	local images: { Instance } = {}
	local all: { Instance } = if screen then screen:GetDescendants() else {}
	for _, child in all do
		if child:IsA("ImageLabel") then
			table.insert(images, child)
		end
	end
	if #images > 0 then
		ContentProvider:PreloadAsync(images)
	end
end

return LockDuelController

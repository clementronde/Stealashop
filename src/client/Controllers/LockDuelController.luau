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
-- Sons du duel (L-1057, Features.MomentSounds ; Shared/MomentSounds : son absent, rien), chez ceux qui reçoivent ce message
-- seulement : Duel_Start quand l'écran s'ouvre, Duel_Tick à chaque seconde du compteur (15 à 1), puis un seul verdict :
--   voleur          Duel_Lose dès que le propriétaire le frappe dehors ; Duel_Win s'il est encore dedans à la fin des 15 s ;
--   propriétaire    Duel_Win quand son dernier voleur est dehors avant la fin ; Duel_Lose si l'un d'eux a tenu les 15 s.
--   Le coup se lit sur GlassThrow (« Throw ») ou sur la scène du home run, sinon sur LockTrapState qui s'efface avant l'heure, la
--   boutique toujours verrouillée. Verrou ou boutique partis : fin sans verdict.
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
-- L-1057 (Shared/MomentSounds, Features.MomentSounds) : les sons du duel. Absent : rien.
local moments: any = (function(): any
	local module = Shared:FindFirstChild("MomentSounds")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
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

-- Le duel que ce joueur entend, jusqu'à son verdict.
type Match = {
	OwnerId: number,
	Mine: boolean, -- ce joueur est le propriétaire
	Thieves: { [number]: boolean }, -- UserId des voleurs encore dedans
	StartsAt: number,
	EndsAt: number?, -- heure serveur de la fin du compteur, dernière lue
}

local localPlayer = Players.LocalPlayer
local match: Match? = nil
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

-- Sons du duel (voir l'en-tête) ---------------------------------------------------------------------------------------------------

local function settle(verdict: string?)
	match = nil
	if verdict then
		moments.Play(verdict)
	end
end

local function shopLocked(ownerId: number): boolean
	local ShopGlassExit = require(Shared:WaitForChild("ShopGlassExit"))
	for _, plot in game:GetService("CollectionService"):GetTagged("PlayerPlot") do
		if plot:GetAttribute("OwnerUserId") == ownerId then
			return ShopGlassExit.Locked(plot, Workspace:GetServerTimeNow())
		end
	end
	return false
end

local function onTrapState()
	local now, mine = Workspace:GetServerTimeNow(), match
	if mine == nil then
		return
	end
	local state = localPlayer:GetAttribute(LockTrap.StateAttribute)
	if state == LockTrap.States.Trapped or state == LockTrap.States.Hunt then
		return
	elseif state ~= nil then -- les 15 s sont passées, et un voleur est encore dedans
		settle(if mine.Mine then "Duel_Lose" else "Duel_Win")
	elseif mine.EndsAt then
		local out = now < mine.EndsAt and shopLocked(mine.OwnerId)
		settle(if not out then nil elseif mine.Mine then "Duel_Win" else "Duel_Lose")
	end
end

-- Le propriétaire `hitterId` vient de frapper dehors le voleur `victimId`.
local function onKicked(hitterId: number, victimId: number)
	local mine = match
	if mine == nil or hitterId ~= mine.OwnerId or not mine.Thieves[victimId] then
		return
	end
	mine.Thieves[victimId] = nil
	if not mine.Mine then
		if victimId == localPlayer.UserId then
			settle("Duel_Lose")
		end
		return
	end
	for thiefId in mine.Thieves do
		if Players:GetPlayerByUserId(thiefId) then
			return
		end
	end
	settle("Duel_Win")
end

-- Un tic par seconde affichée ; s'arrête au verdict.
local function countdown(mine: Match)
	local last = math.huge
	while match == mine do
		local now = Workspace:GetServerTimeNow()
		local endsAt = localPlayer:GetAttribute(LockTrap.EndsAtAttribute)
		local pause = 0.2
		if type(endsAt) == "number" then
			mine.EndsAt = endsAt
			local seconds = math.ceil(endsAt - now)
			if seconds < 1 then
				return
			elseif seconds <= LockTrap.Duration and seconds < last then
				last = seconds
				moments.Play("Duel_Tick")
			end
			pause = math.max(endsAt - math.min(seconds - 1, LockTrap.Duration) - now, 0.02)
		elseif now > mine.StartsAt + DUEL.Length then
			settle(nil) -- pas de piège pour ce joueur
		end
		task.wait(pause)
	end
end

local function hear(ownerId: number, startsAt: number, thiefIds: { number })
	settle(nil)
	if moments == nil or not moments.On() then
		return
	end
	local thieves: { [number]: boolean } = {}
	for _, thiefId in thiefIds do
		thieves[thiefId] = true
	end
	local mine: Match = { OwnerId = ownerId, Mine = ownerId == localPlayer.UserId, Thieves = thieves, StartsAt = startsAt, EndsAt = nil }
	match = mine
	task.spawn(countdown, mine)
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
		if moments then
			moments.Play("Duel_Start")
		end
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
	hear(ownerId, startsAt, { ... })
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
	if moments then
		localPlayer:GetAttributeChangedSignal(LockTrap.StateAttribute):Connect(onTrapState)
		Net.Client.GlassThrow:Connect(function(kind: string, _pane: any, _point: any, _direction: any, victim: Player?, hitter: Player?)
			if kind == "Throw" and victim and hitter then
				onKicked(hitter.UserId, victim.UserId)
			end
		end)
		Net.Client.Cutscene:Connect(function(_id: number, scene: string, _startAt: number, otherId: number)
			if string.find(scene, "^HomeRunHitter") then
				onKicked(localPlayer.UserId, otherId)
			elseif string.find(scene, "^HomeRunVictim") then
				onKicked(otherId, localPlayer.UserId)
			end
		end)
	end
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

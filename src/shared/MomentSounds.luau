--!strict
-- MomentSounds (client ; L-1057, Clément 25/12, Features.MomentSounds) : les sons des moments restés muets, par leur nom convenu dans
-- Assets/Sounds (liste : docs/claude/notes/2026-12-25_sons_manquants.md). Un son pas encore posé par Clément : rien, et aucun
-- avertissement ; il se joue dès qu'il est dans la place. Volume, départ et portée : ceux de son objet Sound.
--
-- API :
--   MomentSounds.On() -> boolean                        l'interrupteur, lu à chaque son
--   MomentSounds.Has(name) -> boolean                   allumé, et le son est posé
--   MomentSounds.Find(name) -> Sound?                   l'objet Sound posé (nil : éteint ou absent), pour un appelant qui le joue lui-même
--   MomentSounds.Play(name, at?) -> Sound?              `at` : une pièce ou un Attachment (son 3D) ; nil : pour ce joueur seul (2D)
--   MomentSounds.PlayAt(name, position) -> Sound?       son 3D à un endroit du monde
--   MomentSounds.WeaponHit(common, character?) -> string  le son du coup de l'arme en main (Weapons/<Id>_Hit), sinon `common`
--   MomentSounds.PrepareWeapon(toolId)                  charge ce son d'avance : le premier coup s'entend à l'heure
--   MomentSounds.Caught()                               le joueur local vient d'être attrapé (scène de capture)
--   MomentSounds.Covered(name) -> boolean               `name` doublerait le claquement de la capture : à ne pas jouer

local Debris = game:GetService("Debris")
local Workspace = game:GetService("Workspace")

local MarkerSounds = require(script.Parent:WaitForChild("Anim"):WaitForChild("MarkerSounds"))
local LiveFeatures = require(script.Parent:WaitForChild("LiveFeatures")) :: any

local SWITCH = "MomentSounds"
local MIN_GAP = 0.08 -- s ; V0 : le même son demandé deux fois au même moment ne se joue qu'une fois
local ANCHOR_LIFETIME = 10 -- s, comme la durée de vie maximale d'un son de MarkerSounds
local WEAPONS = "Weapons" -- dossier des coups d'armes, dans Assets/Sounds
local TOOL_ID = "ToolId" -- attribut du Tool (ToolService)
local COMMON_HITS = { HitWindow_Impact = true, HitWindowHeavy_Impact = true }
-- Attrapé, il garde Catch_Slam seul (Clément) ; V0 : le temps de la scène de capture (Config/HeistFeel.Catch.SceneTime).
local SLAM = "Catch_Slam"
local COVERED = { Catch_Impact = true, Arrested_Grab = true }
local COVERED_TIME = 2.2

local MomentSounds = {}

local lastAt: { [string]: number } = {}
local caughtAt = -math.huge

function MomentSounds.On(): boolean
	return LiveFeatures.On(SWITCH) == true
end

function MomentSounds.Find(name: string): Sound?
	return if MomentSounds.On() then MarkerSounds.find(name) else nil
end

function MomentSounds.Has(name: string): boolean
	return MomentSounds.Find(name) ~= nil
end

function MomentSounds.Play(name: string, at: Instance?): Sound?
	local found = MomentSounds.Find(name)
	if found == nil then
		return nil
	end
	local now = os.clock()
	if at == nil and now - (lastAt[name] or -math.huge) < MIN_GAP then
		return nil
	end
	lastAt[name] = now
	local ok, sound = pcall(MarkerSounds.playSound, found, at)
	return if ok then sound else nil
end

function MomentSounds.PlayAt(name: string, position: Vector3): Sound?
	if MomentSounds.Find(name) == nil then
		return nil
	end
	local anchor = Instance.new("Attachment")
	anchor.Name = "MomentSound_At"
	anchor.Parent = Workspace.Terrain
	anchor.WorldPosition = position
	local sound = MomentSounds.Play(name, anchor)
	if sound == nil then
		anchor:Destroy()
		return nil
	end
	Debris:AddItem(anchor, ANCHOR_LIFETIME)
	return sound
end

local function weaponSound(toolId: any): Sound?
	if type(toolId) ~= "string" then
		return nil
	end
	local sound = MarkerSounds.find(`{toolId}_Hit`)
	return if sound ~= nil and sound.Parent ~= nil and sound.Parent.Name == WEAPONS then sound else nil
end

local prepared: { [string]: boolean } = {}

function MomentSounds.PrepareWeapon(toolId: any)
	local sound = if MomentSounds.On() then weaponSound(toolId) else nil
	if sound == nil or prepared[toolId] then
		return
	end
	prepared[toolId] = true
	task.spawn(pcall, function()
		game:GetService("ContentProvider"):PreloadAsync({ sound })
	end)
end

function MomentSounds.WeaponHit(common: string, character: Instance?): string
	if not COMMON_HITS[common] or character == nil or not MomentSounds.On() then
		return common
	end
	local tool = character:FindFirstChildOfClass("Tool")
	local sound = weaponSound(if tool then tool:GetAttribute(TOOL_ID) else nil)
	return if sound then sound.Name else common
end

function MomentSounds.Caught()
	caughtAt = os.clock()
end

function MomentSounds.Covered(name: string): boolean
	return COVERED[name] == true and os.clock() - caughtAt < COVERED_TIME and MomentSounds.Has(SLAM)
end

return MomentSounds

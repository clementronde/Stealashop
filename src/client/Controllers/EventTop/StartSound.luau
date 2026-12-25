--!strict
-- EventTop/StartSound (client ; L-1057, Clément 25/12, Features.MomentSounds) : le son « un événement commence » (Event_Start), une fois par
-- lancement, quel que soit l'écran qui l'annonce : UI_EventTop (EventTopController), sinon le ruban (EventPillsController). Module d'aide.
--   - Les lancements arrivés ensemble (boosts d'un même thème) : un seul son, celui de la première annonce montrée.
--   - Un thème qui a son propre son de début, posé par Clément (EventThemeController.HasStartSound) : celui-là seul.
--   - Déjà en cours à l'arrivée du joueur, ou relancé pendant qu'il tourne : rien.
-- Son absent, interrupteur coupé ou Shared/MomentSounds absent (bancs) : rien, comme avant.
--
-- API :
--   StartSound.Begin()                    au démarrage d'un écran : ce qui tourne déjà n'a pas de son
--   StartSound.Group(key, sig) -> Group?  un lancement que le joueur voit commencer ; sig change à chaque lancement
--   StartSound.Play(group)                son annonce se montre

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Settings = require(Shared:WaitForChild("Config"):WaitForChild("EventTop")) :: any

local moments: any = (function(): any
	local module = Shared:FindFirstChild("MomentSounds")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

export type Group = { Born: number, Played: boolean } -- Born : os.clock()

local SOUND = "Event_Start"

local StartSound = {}

local listenFrom = math.huge -- os.clock()
local seen: { [string]: string } = {}
local group: Group? = nil

function StartSound.Begin()
	listenFrom = os.clock() + Settings.JoinGrace
end

function StartSound.Group(key: string, sig: string): Group?
	local before, now = seen[key], os.clock()
	seen[key] = sig
	if before == sig or now < listenFrom then
		return nil
	end
	local current = group
	if current == nil or now - current.Born > Settings.BatchMax then
		current = { Born = now, Played = false }
		group = current
	end
	return current
end

local function hasOwn(born: number): boolean
	local ok, own = pcall(function(): any
		local themes = (require :: any)((script.Parent :: any).Parent:FindFirstChild("EventThemeController"))
		return themes.HasStartSound(born)
	end)
	return ok and own == true
end

function StartSound.Play(launched: Group?)
	if launched == nil or launched.Played then
		return
	end
	launched.Played = true
	if moments and moments.Has(SOUND) and not hasOwn(launched.Born) then
		moments.Play(SOUND)
	end
end

return StartSound

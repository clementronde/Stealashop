--!strict
-- MomentCues (client ; L-1057, Features.MomentSounds) : les sons des écrans et des récompenses, par leur nom convenu (Shared/
-- MomentSounds). Module d'aide (sous-dossier UI : le Loader ne le démarre pas), chargé en facultatif par les contrôleurs. Son absent
-- ou interrupteur coupé : aucune fonction ne fait rien, l'appelant garde ses sons d'avant.
--
-- API :
--   MomentCues.Play(name)                  le son seul, pour ce joueur
--   MomentCues.Action(name) -> boolean     le son d'un geste (Motion.TryPlaySound) : le clic, UI_Success et le son du message qui
--                                          suivent se taisent ; faux : rien n'a joué, à l'appelant de jouer le sien
--   MomentCues.Confirm(attribute, name, tag?, accepted?)   à appeler juste avant la demande : Action(name), une fois, quand le
--                                          serveur change `attribute` du joueur en ANSWER_WAIT s au plus. accepted(valeur) : vrai si
--                                          c'est bien la réponse (sinon : une valeur ni nil, ni false, ni ""). tag : plusieurs
--                                          demandes à la fois sur un même attribut. Refus ou silence : rien
--   MomentCues.ItemRemoved(uid)            avant UnplaceItem ou TakeDisplayItem : Item_Remove quand l'objet a quitté son présentoir
--   MomentCues.Covers(uid) -> boolean      cet objet vient d'être retiré : UI_Equip doublerait Item_Remove
--   MomentCues.WhenCalm(name)              le son, dès qu'aucune scène d'ouverture ni aucun son de geste n'a joué depuis CALM s ;
--                                          perdu au bout de CALM_MAX s

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Motion = (require :: any)(script.Parent:FindFirstChild("Motion"))

local ANSWER_WAIT = 5 -- s, comme UiMotion.SuccessOnConfirm.Wait
local COVER_TIME = 1 -- s, V0
local CALM, CALM_MAX, CALM_TICK = 1.2, 20, 0.2 -- s, V0
-- Scènes d'ouverture (clés de HudMask, celles de Config/Tutorial.V5.Reward.WaitMasks sans la poursuite).
local SCENES = { "Reveal", "RevealFocus", "CinemaV22Reference", "Catch", "PurchaseGlow" }

local MomentCues = {}

local function optional(parent: Instance?, name: string): any
	local module = if parent then parent:FindFirstChild(name) else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end

local moments: any = optional(Shared, "MomentSounds")
local waits: { [string]: RBXScriptConnection } = {}
local removed: { [string]: number } = {} -- [uid] : os.clock() du retrait confirmé
local queued: { [string]: boolean } = {}

local function posed(name: string): boolean
	return moments ~= nil and moments.Has(name)
end

function MomentCues.Play(name: string)
	if moments then
		moments.Play(name)
	end
end

function MomentCues.Action(name: string): boolean
	return posed(name) and Motion.TryPlaySound(name) == true
end

local function answered(value: any): boolean
	return value ~= nil and value ~= false and value ~= ""
end

function MomentCues.Confirm(attribute: string, name: string, tag: string?, accepted: ((value: any) -> boolean)?)
	if not posed(name) then
		return
	end
	local player = Players.LocalPlayer
	local key = attribute .. ":" .. (tag or "")
	local before = waits[key]
	if before then
		before:Disconnect()
	end
	local check: (any) -> boolean = accepted or answered
	local connection: any = nil
	local function stop()
		if waits[key] == connection then
			waits[key] = nil
			connection:Disconnect()
		end
	end
	connection = player:GetAttributeChangedSignal(attribute):Connect(function()
		if waits[key] == connection and check(player:GetAttribute(attribute)) then
			stop()
			MomentCues.Action(name)
		end
	end)
	waits[key] = connection
	task.delay(ANSWER_WAIT, stop)
end

function MomentCues.ItemRemoved(uid: string)
	local state = optional(Shared, "InventoryState")
	if state == nil then
		return
	end
	MomentCues.Confirm(state.Attribute, "Item_Remove", uid, function(text: any): boolean
		for _, item in state.Decode(text).Items do
			if item.Uid == uid then
				if item.Slot == nil then
					removed[uid] = os.clock()
					task.delay(COVER_TIME, function()
						removed[uid] = nil
					end)
					return true
				end
				return false
			end
		end
		return false
	end)
end

function MomentCues.Covers(uid: string): boolean
	local state = optional(Shared, "InventoryState")
	return posed("Item_Remove") and state ~= nil and (removed[uid] ~= nil or waits[state.Attribute .. ":" .. uid] ~= nil)
end

local function inScene(): boolean
	if Players.LocalPlayer:GetAttribute("RevealProtected") == true then
		return true
	end
	local mask = optional(script.Parent, "HudMask")
	for _, key in SCENES do
		if mask and mask.IsActive(key) then
			return true
		end
	end
	-- La roue donne l'objet dès le départ du tour : rien avant qu'elle s'arrête.
	local wheel = optional(script.Parent.Parent, "WheelController")
	return wheel ~= nil and type(wheel.GetState) == "function" and wheel.GetState().Spinning == true
end

function MomentCues.WhenCalm(name: string)
	if queued[name] or not posed(name) then
		return
	end
	queued[name] = true
	task.spawn(function()
		local from = os.clock()
		local busyAt = from
		while os.clock() - from < CALM_MAX do
			task.wait(CALM_TICK)
			local now = os.clock()
			local ok, scene = pcall(inScene)
			if ok and scene then
				busyAt = now
			elseif now - math.max(busyAt, Motion.LastActionSound()) >= CALM then
				MomentCues.Play(name)
				break
			end
		end
		queued[name] = nil
	end)
end

return MomentCues

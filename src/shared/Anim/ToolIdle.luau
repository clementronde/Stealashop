--!strict
-- ToolIdle (L-510, L-562, Clément 29/11) : tenue d'un outil ou d'un petit objet en main, hors coups, côté client.
-- Allumé par Features.ToolIdle partout, ou Features.ToolIdleDev dans le jeu DEV (Config/ProductIds.IsDev), lu à chaque
-- appel. AnimationController met l'animation choisie à la place de celle de Animate.toolnone (script Animate de Roblox) :
-- Animate la joue comme sa pose « outil en main », en priorité Idle, donc sous les coups (Action), qui passent par-dessus,
-- et elle revient seule après. Familles : Config/Tools (Idle de chaque arme, BatIdle, HeldItemIdle).
--
--   ToolIdle.on() -> boolean
--   ToolIdle.Prefix : string                               "ToolIdle_" (nom de l'animation = Prefix .. famille)
--   ToolIdle.nameFor(tool, twoHands) -> string?            animation de tenue de ce Tool (Contract/Animations.Player), ou nil :
--                                                          toolnone de Roblox. Arme : attribut ToolId ; batte : BatTool ; objet
--                                                          de l'inventaire : HeldItemUid (nil si `twoHands` : HoldItem le tient).

local Shared = script.Parent.Parent
local ConfigFolder = Shared:WaitForChild("Config")
local Features = require(ConfigFolder:WaitForChild("Features")) :: any
local Tools = require(ConfigFolder:WaitForChild("Tools"))

-- Attributs posés par le serveur (ToolService, HeldItemService), lus ici sans require (mêmes noms qu'HitController,
-- BatController et AnimationController).
local TOOL_ID_ATTRIBUTE = "ToolId"
local BAT_ATTRIBUTE = "BatTool"
local HELD_TOOL_ATTRIBUTE = "HeldItemUid"

local ToolIdle = {
	Prefix = "ToolIdle_",
}

local isDev = (function(): boolean
	local module = ConfigFolder:FindFirstChild("ProductIds")
	if module == nil or not module:IsA("ModuleScript") then
		return false
	end
	local ok, result = pcall(require, module :: any)
	return ok and type(result) == "table" and (result :: any).IsDev == true
end)()

function ToolIdle.on(): boolean
	return Features.ToolIdle == true or (Features.ToolIdleDev == true and isDev)
end

function ToolIdle.ownPosesOn(): boolean
	return Features.ToolIdleOwnPoses == true or (Features.ToolIdleOwnPosesDev == true and isDev)
end

-- Repli de la pose propre d'une arme (L-698) : l'animation de la famille d'avant, ou nil si ce nom n'en a pas.
function ToolIdle.fallbackFor(name: string): string?
	local old = Tools.IdleFallback[string.sub(name, #ToolIdle.Prefix + 1)]
	return if old then ToolIdle.Prefix .. old else nil
end

function ToolIdle.nameFor(tool: Instance, twoHands: boolean): string?
	local family: string? = nil
	local toolId = tool:GetAttribute(TOOL_ID_ATTRIBUTE)
	if type(toolId) == "string" then
		local def = Tools.ById[toolId]
		family = if def then def.Idle else nil
	elseif tool:GetAttribute(BAT_ATTRIBUTE) == true then
		family = Tools.BatIdle
	elseif tool:GetAttribute(HELD_TOOL_ATTRIBUTE) ~= nil and not twoHands then
		family = Tools.HeldItemIdle
	end
	local name = if family then ToolIdle.Prefix .. family else nil
	if name and not ToolIdle.ownPosesOn() then
		return ToolIdle.fallbackFor(name) or name
	end
	return name
end

return ToolIdle

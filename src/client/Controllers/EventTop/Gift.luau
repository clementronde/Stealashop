--!strict
-- EventTop/Gift (client ; Clément 26/12, Features.TutoGiftShown) : le cadeau de la fin du tuto de ce joueur, tel que TutorialService le dit
-- dans l'attribut Config/Tutorial.V5.Gift.Attribute. Lecture seule. Module d'aide d'EventTopController (sa case, son annonce),
-- d'UnboxController (« Your reward ») et de TutorialV4Controller (l'écran au retour en jeu).
--
--   Gift.On -> boolean              V5.Gift.Shown ; faux : personne ne s'en sert
--   Gift.Key -> string              « Gift_<ItemId> » : son dossier dans UI_EventTop.Looks, et sa case
--   Gift.Read() -> Info?            nil : pas de cadeau, ou déjà exposé, au coffre, vendu ou volé
--   Gift.Is(uid) -> boolean         cet objet est ce cadeau
--   Gift.Held() -> boolean          donné à l'instant, UI_TutoReward va se montrer ou n'est pas encore fermé
--   Gift.ItemName() -> string
--   Gift.Announce() -> spec         le billet et le gain de l'objet, comme sur UI_TutoReward

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local GIFT = (require(Config:WaitForChild("Tutorial")) :: any).V5.Gift
local V4 = (require(Config:WaitForChild("EventTop")) :: any).V4

export type Info = { Uid: string, UnlockAt: number, New: boolean }

local Gift = {
	On = GIFT.Shown == true,
	Key = "Gift_" .. GIFT.ItemId,
	Attribute = GIFT.Attribute,
	Label = GIFT.Label,
}

local localPlayer = Players.LocalPlayer
local seen: string? = nil
local seenAt = 0 -- os.clock()

function Gift.Read(): Info?
	local text = localPlayer:GetAttribute(GIFT.Attribute)
	if type(text) ~= "string" then
		return nil
	end
	local uid, at, new = string.match(text, "^([^|]+)|([^|]+)|(.*)$")
	local unlockAt = tonumber(at)
	if uid == nil or unlockAt == nil then
		return nil
	end
	if seen ~= uid then
		seen, seenAt = uid, os.clock()
	end
	return { Uid = uid, UnlockAt = unlockAt, New = new == "New" }
end

function Gift.Is(uid: string): boolean
	local info = Gift.Read()
	return info ~= nil and info.Uid == uid
end

function Gift.Held(): boolean
	local info = Gift.Read()
	if info == nil or not info.New then
		return false
	end
	local ok, reward = pcall(function(): any
		return (require :: any)((script.Parent :: any).Parent.UI:FindFirstChild("TutoReward"))
	end)
	if not ok or type(reward) ~= "table" then
		return false
	end
	-- "Idle" : pas encore demandé (l'inventaire arrive, le jeu charge) ; écran absent : la case n'attend pas plus.
	return reward.Holds() or (reward.GetState() == "Idle" and os.clock() - seenAt < V4.WaitMax)
end

local function item(): any
	return (require(Config:WaitForChild("Items")) :: any).ById[GIFT.ItemId]
end

function Gift.ItemName(): string
	return item().DisplayName
end

function Gift.Announce(): any
	local formulas = require(Config:WaitForChild("Formulas")) :: any
	local format = require(Shared:WaitForChild("Format")) :: any
	return { Lines = { { Look = "Boost_Cash", Factor = format.income(formulas.RoundIncome(formulas.ItemIncome(GIFT.ItemId))), Time = "" } } }
end

return Gift

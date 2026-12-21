--!strict
-- SkillTreeReadable (Cantin, 09/12 : « je veux qu'un joueur comprenne d'un coup d'œil ce qu'il possède aujourd'hui, puis
-- ce que son prochain achat va lui apporter » ; Features.SkillTreeReadable / SkillTreeReadableDev, SkillTreeController).
-- Textes de l'arbre de compétences tirés des valeurs que le serveur applique vraiment, jamais d'un nombre recopié :
--   Hits     Reinforced Door (GlassThickness) : PvP.DoorHits + Effects[n] (SkillTreeService → WindowService.GetPlotDoorHits) ;
--            Door Breaker allumé (Cantin 09/12) : en « HP » (« 40 HP »), et Summary « 30 base + 10 from upgrades »
--   Regen    Door Repair (GlassRegen) : Effects[n], sinon Balance.Window.RegenPerSecond (WindowService.GetPlotRegen), en %/s
--   Seconds  Lock (Curtain) : Effects[n], sinon SkillTree.Lock.BaseDuration (SkillTreeService, verrou)
--   Spawn    Potion Luck : délai des potions × Effects[n] (PotionService) ; écrit « +25% » (1 / 0,8 − 1)
--   Factor   Potion Time, Box Luck : Effects[n], ×1 sans achat (PotionService, Shared/OpenLuck)
--   Count    Traps : Effects[n] pièges (TrapService) ; Walls : le niveau = le mur montré (ShopWallsService)
--   Hours    Offline Time (OfflineTime, OfflineTime1, OfflineTime2) : Offline.CapHours(niveaux) (OfflineService)
--   Damage   Door Breaker : Effects[n], 1 sans achat (SkillTreeService → WindowService.GetDoorDamage), « 1.2 dmg » (Cantin 09/12)
--   Unlock   Fitting Room : débloquée au niveau 1 (« Off » / « On » sur la tuile)
--   Label    Cameras, Guards, Door Guard (arbre d'avant) : Labels[n] de Config/SkillTree, « Off » au niveau 0 ; L-941
--            (Features.LockpickSkill) : Box Luck devenue le crochetage (« Zone 25° »)
-- Textes vus par le joueur en anglais. Pur, sans état : le client l'appelle à chaque rafraîchissement.
--
-- API :
--   SkillTreeReadable.Kind(skill) -> Kind
--   SkillTreeReadable.Amount(skill, level, levels?) -> number?     valeur totale au niveau `level` (nil : pas un nombre)
--   SkillTreeReadable.Tile(skill, level, levels?) -> string         Info.Gain de la tuile : valeur actuelle et unité
--   SkillTreeReadable.Panel(skill, level, levels?) -> Breakdown     Base, Upgrade bonus, Total, Next (nil au maximum)
-- `levels(id)` = niveau acheté d'une autre compétence (le plafond hors ligne compte tous les nœuds hors ligne) ; absent : 0.

local Config = script.Parent:WaitForChild("Config")
local SkillTree = require(Config:WaitForChild("SkillTree"))
local PvP = require(Config:WaitForChild("PvP"))
local Balance = require(Config:WaitForChild("Balance"))
local Offline = require(Config:WaitForChild("Offline"))

type Skill = SkillTree.Skill
export type Kind = "Hits" | "Regen" | "Seconds" | "Spawn" | "Factor" | "Count" | "Hours" | "Unlock" | "Label" | "Damage"
export type Levels = (id: string) -> number
export type Breakdown = {
	Kind: string, -- un Kind
	Base: string, -- valeur sans achat (« 40 hits »)
	Bonus: string, -- ce que les niveaux achetés ajoutent (« +40 hits »)
	Total: string, -- valeur actuelle (« 80 hits »), comme la tuile (Unlock : « Locked » / « Unlocked »)
	Next: string?, -- valeur au niveau suivant (« 80 hits » ; Unlock : « Unlock fitting room ») ; nil au maximum
	-- Cantin 09/12 (Features.DoorBreaker) : porte en PV, « 30 base + 20 from upgrades » ; nil ailleurs (et interrupteur coupé).
	Summary: string?,
}

local KIND: { [string]: Kind } = {
	GlassThickness = "Hits",
	DoorBreaker = "Damage", -- Cantin 09/12 (Features.DoorBreaker)
	GlassRegen = "Regen",
	Curtain = "Seconds",
	PotionLuck = "Spawn",
	PotionTime = "Factor",
	BoxLuck = "Factor",
	Traps = "Count",
	Walls = "Count",
	OfflineTime = "Hours",
	OfflineTime1 = "Hours",
	OfflineTime2 = "Hours",
	FittingRoom = "Unlock",
	Cameras = "Label",
	Bodyguards = "Label",
	DoorGuard = "Label",
}
-- Mot compté (Count), au singulier.
local WORD: { [string]: string } = { Traps = "trap", Walls = "wall" }

local OFF_TEXT = "Off"
local ON_TEXT = "On"
local NONE_TEXT = "None"
local LOCKED_TEXT = "Locked"
local SUMMARY_TEXT = "%s base + %s from upgrades" -- Cantin 09/12 (porte en PV, Door Breaker allumé)
local UNLOCKED_TEXT = "Unlocked"

-- Cantin 09/12 : unité de la porte, « HP » quand Door Breaker est allumé (Config/SkillTree : tuile DoorBreaker présente),
-- sinon « hits », comme avant.
local function hitsUnit(): string
	return if SkillTree.ById.DoorBreaker ~= nil then "HP" else "hits"
end

local function kindOf(skill: Skill): Kind
	-- L-941 (Features.LockpickSkill) : Box Luck est le crochetage, Labels[n] (« zone 25° ») au lieu d'un facteur de chance.
	if skill.Id == "BoxLuck" and SkillTree.LockpickSkill == true then
		return "Label"
	end
	return KIND[skill.Id] or "Label"
end

-- Nombre lisible : 2 décimales au plus, zéros de fin retirés (comme Config/SkillTree.Bonus).
local function num(value: number): string
	local text = string.format("%.2f", value)
	text = string.gsub(text, "0+$", "")
	text = string.gsub(text, "%.$", "")
	return if text == "-0" then "0" else text
end

local function capitalize(text: string): string
	return string.upper(string.sub(text, 1, 1)) .. string.sub(text, 2)
end

-- « 3h », « 2h30 » (heures en minutes entières).
local function hoursText(hours: number): string
	local minutes = math.floor(hours * 60 + 0.5)
	local whole, rest = minutes // 60, minutes % 60
	return if rest > 0 then string.format("%dh%02d", whole, rest) else string.format("%dh", whole)
end

local function counted(count: number, word: string): string
	return if count == 1 then `1 {word}` else `{num(count)} {word}s`
end

local function effectAt(skill: Skill, level: number): number?
	return if level >= 1 then skill.Effects[level] else nil
end

-- Plafond hors ligne (h) avec ce niveau pour `skill` et les niveaux achetés des autres nœuds hors ligne : la même
-- fonction que le serveur (Config/Offline.CapHours, OfflineService), sur un arbre de niveaux comme celui du profil.
local function capHours(skill: Skill, level: number, levels: Levels?): number
	local tree: { [string]: number } = {}
	if levels then
		for _, other in SkillTree.List do
			if KIND[other.Id] == "Hours" then
				tree[other.Id] = levels(other.Id)
			end
		end
	end
	tree[skill.Id] = level
	return Offline.CapHours(tree)
end

local function amount(skill: Skill, level: number, levels: Levels?): number?
	local kind = kindOf(skill)
	local effect = effectAt(skill, level)
	if kind == "Hits" then
		return PvP.DoorHits + (effect or 0)
	elseif kind == "Regen" then
		return effect or Balance.Window.RegenPerSecond
	elseif kind == "Seconds" then
		return effect or SkillTree.Lock.BaseDuration
	elseif kind == "Spawn" or kind == "Factor" or kind == "Damage" then
		return effect or 1
	elseif kind == "Count" then
		return if #skill.Effects == 0 then level else (effect or 0)
	elseif kind == "Hours" then
		return capHours(skill, level, levels)
	end
	return nil
end

-- Texte d'une valeur totale dans l'unité du nœud.
local function valueText(skill: Skill, kind: string, value: number): string
	if kind == "Hits" then
		return `{num(value)} {hitsUnit()}`
	elseif kind == "Regen" then
		return `{num(value * 100)}%/s`
	elseif kind == "Seconds" then
		return `{num(value)}s`
	elseif kind == "Spawn" then
		return `+{num(if value > 0 then math.round((1 / value - 1) * 100) else 0)}%`
	elseif kind == "Factor" then
		return `×{num(value)}`
	elseif kind == "Damage" then
		return `{num(value)} dmg`
	elseif kind == "Count" then
		return counted(value, WORD[skill.Id] or "level")
	else -- Hours
		return `{hoursText(value)} max`
	end
end

-- Ce que les niveaux achetés ajoutent à la base.
local function bonusText(skill: Skill, kind: string, base: number, total: number): string
	if kind == "Hits" then
		return `+{num(total - base)} {hitsUnit()}`
	elseif kind == "Regen" then
		return `+{num((total - base) * 100)}%/s`
	elseif kind == "Seconds" then
		return `+{num(total - base)}s`
	elseif kind == "Spawn" then
		return valueText(skill, kind, total) -- base : ×1, « +0% »
	elseif kind == "Factor" then
		return `×{num(if base ~= 0 then total / base else total)}`
	elseif kind == "Damage" then
		return `+{num(total - base)} dmg`
	elseif kind == "Count" then
		return `+{counted(total - base, WORD[skill.Id] or "level")}`
	else -- Hours
		local minutes = math.floor((total - base) * 60 + 0.5)
		return if minutes >= 60 then `+{hoursText(minutes / 60)}` else `+{minutes} min`
	end
end

local function labelAt(skill: Skill, level: number): string?
	local label = if level >= 1 then skill.Labels[level] else nil
	return if label and label ~= "" then capitalize(label) else nil
end

local SkillTreeReadable = {}

function SkillTreeReadable.Kind(skill: Skill): Kind
	return kindOf(skill)
end

function SkillTreeReadable.Amount(skill: Skill, level: number, levels: Levels?): number?
	return amount(skill, level, levels)
end

function SkillTreeReadable.Tile(skill: Skill, level: number, levels: Levels?): string
	local kind = kindOf(skill)
	if kind == "Unlock" then
		return if level >= 1 then ON_TEXT else OFF_TEXT
	elseif kind == "Label" then
		return labelAt(skill, level) or OFF_TEXT
	end
	return valueText(skill, kind, amount(skill, level, levels) :: number)
end

function SkillTreeReadable.Panel(skill: Skill, level: number, levels: Levels?): Breakdown
	local kind = kindOf(skill)
	local hasNext = level < skill.MaxLevel
	if kind == "Unlock" then
		local unlocked = level >= 1
		return {
			Kind = kind,
			Base = LOCKED_TEXT,
			Bonus = if unlocked then UNLOCKED_TEXT else NONE_TEXT,
			Total = if unlocked then UNLOCKED_TEXT else LOCKED_TEXT,
			Next = if hasNext then `Unlock {string.lower(skill.DisplayName)}` else nil,
		}
	elseif kind == "Label" then
		local current = labelAt(skill, level)
		return {
			Kind = kind,
			Base = OFF_TEXT,
			Bonus = current or NONE_TEXT,
			Total = current or OFF_TEXT,
			Next = if hasNext then (labelAt(skill, level + 1) or NONE_TEXT) else nil,
		}
	end
	local base = amount(skill, 0, levels) :: number
	if kind == "Hours" then
		base = Offline.CapHours({}) -- sans aucun nœud hors ligne acheté
	end
	local total = amount(skill, level, levels) :: number
	return {
		Kind = kind,
		Base = valueText(skill, kind, base),
		Bonus = bonusText(skill, kind, base, total),
		Total = valueText(skill, kind, total),
		Next = if hasNext then valueText(skill, kind, amount(skill, level + 1, levels) :: number) else nil,
		Summary = if kind == "Hits" and hitsUnit() == "HP"
			then string.format(SUMMARY_TEXT, num(base), num(total - base))
			else nil,
	}
end

return SkillTreeReadable

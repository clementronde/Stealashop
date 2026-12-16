--!strict
-- UI/LocalHide (client ; chantier de fidélité du 16/12, lot A, F-013 ; Features.RevealHostFix1612 / RevealHostFix1612Dev,
-- lu par les appelants) : un seul arbitre de la transparence locale (BasePart.LocalTransparencyModifier) quand plusieurs
-- systèmes cachent la même pièce. Module d'aide (sous-dossier UI : le Loader ne le démarre pas). Rien n'est envoyé au
-- serveur, la map n'est pas modifiée (ni Transparency, ni CanCollide, ni parent).
--
-- Avant : chaque système notait la valeur d'avant puis la remettait ; le premier qui remettait gagnait (le perso caché par
-- la cinématique v22b pouvait réapparaître au milieu du film). Ici : une pièce est cachée (valeur 1) tant qu'au moins une
-- clé la tient ; la valeur d'avant est notée par la PREMIÈRE clé et remise quand la DERNIÈRE la rend. Un autre code qui
-- change la valeur pendant ce temps (caméra du jeu, autre effet) : la pièce est recachée tout de suite, et sa nouvelle
-- valeur devient celle à remettre (comme UI/HudMask et HideOthersController). Pièce détruite : oubliée.
--
-- API :
--   LocalHide.Hide(key, part)        cache `part` pour `key` (idempotent)
--   LocalHide.Show(key, part)        rend `part` pour `key` ; dernière clé : valeur d'avant remise
--   LocalHide.ShowAll(key)           rend toutes les pièces de `key`
--   LocalHide.Holders(part) -> n     nombre de clés qui tiennent `part` (bancs)
--   LocalHide.Saved(part) -> number? valeur à remettre (bancs)

local LocalHide = {}

type Entry = {
	part: BasePart,
	saved: number, -- valeur à remettre quand plus aucune clé ne tient la pièce
	holders: { [string]: boolean },
	count: number,
	writing: boolean, -- écriture de ce module en cours (pas un autre code)
	watch: RBXScriptConnection?,
	gone: RBXScriptConnection?,
}

local entries: { [BasePart]: Entry } = {}
local byKey: { [string]: { [BasePart]: boolean } } = {}

local function write(entry: Entry, value: number)
	entry.writing = true
	pcall(function()
		entry.part.LocalTransparencyModifier = value
	end)
	entry.writing = false
end

local function forget(entry: Entry)
	entries[entry.part] = nil
	for key in entry.holders do
		local set = byKey[key]
		if set then
			set[entry.part] = nil
		end
	end
	if entry.watch then
		entry.watch:Disconnect()
	end
	if entry.gone then
		entry.gone:Disconnect()
	end
end

function LocalHide.Hide(key: string, part: BasePart)
	local entry = entries[part]
	if entry == nil then
		local newEntry: Entry = {
			part = part,
			saved = part.LocalTransparencyModifier,
			holders = {},
			count = 0,
			writing = false,
			watch = nil,
			gone = nil,
		}
		entry = newEntry
		entries[part] = newEntry
		pcall(function()
			newEntry.watch = part:GetPropertyChangedSignal("LocalTransparencyModifier"):Connect(function()
				if newEntry.writing or entries[part] ~= newEntry then
					return
				end
				local value = part.LocalTransparencyModifier
				if value ~= 1 then
					newEntry.saved = value -- la valeur voulue par l'autre code, remise à la fin
					write(newEntry, 1) -- re-masquage
				end
			end)
			newEntry.gone = part.AncestryChanged:Connect(function(_, parent)
				if parent == nil and entries[part] == newEntry then
					forget(newEntry)
				end
			end)
		end)
	end
	local current = entry :: Entry
	if not current.holders[key] then
		current.holders[key] = true
		current.count += 1
		local set = byKey[key]
		if set == nil then
			set = {}
			byKey[key] = set
		end
		(set :: { [BasePart]: boolean })[part] = true
	end
	if part.LocalTransparencyModifier ~= 1 then
		write(current, 1)
	end
end

function LocalHide.Show(key: string, part: BasePart)
	local entry = entries[part]
	if entry == nil or not entry.holders[key] then
		return
	end
	entry.holders[key] = nil
	entry.count -= 1
	local set = byKey[key]
	if set then
		set[part] = nil
		if next(set) == nil then
			byKey[key] = nil
		end
	end
	if entry.count <= 0 then
		local saved = entry.saved
		forget(entry)
		if part.Parent ~= nil then
			write(entry, saved)
		end
	end
end

function LocalHide.ShowAll(key: string)
	local set = byKey[key]
	if set == nil then
		return
	end
	for part in table.clone(set) do
		LocalHide.Show(key, part)
	end
end

function LocalHide.Holders(part: BasePart): number
	local entry = entries[part]
	return if entry then entry.count else 0
end

function LocalHide.Saved(part: BasePart): number?
	local entry = entries[part]
	return if entry then entry.saved else nil
end

return LocalHide

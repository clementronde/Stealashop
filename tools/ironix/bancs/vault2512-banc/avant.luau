--!nocheck
-- Banc vault2512, entre monde.luau et setup.luau de camion2312 : interrupteurs, ce que le module de Clément demande en plus au faux
-- Roblox (BulkMoveTo, Emit), faux StoreHeistService (rayon d'événement noté).
FLAGS.VaultCutscene = VAULT ~= false
FLAGS.EventTop = EVENT_TOP ~= false
EMITS = {}
function Methods.Emit(self, count) table.insert(EMITS, { name = self.Name, count = count, t = now() }) end
BULK = 0
function Methods.BulkMoveTo(_self, parts, frames)
	assert(#parts == #frames, "BulkMoveTo : autant de places que de pièces")
	BULK += 1
	for i, part in parts do part.CFrame = frames[i] end
end
SHELVES = {}
SOURCES["stub/StoreHeistService"] = [==[
return {
	AddEventShelf = function(options) table.insert(SHELVES, options) return Instance.new("Model") end,
	RemoveEventShelf = function() return true end,
}
]==]

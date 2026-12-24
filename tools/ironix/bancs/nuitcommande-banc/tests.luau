local total, bad = 0, 0
local function check(ok, what) total += 1 if not ok then bad += 1 print("ÉCHEC " .. what) end end
local function monde(o)
	local w = { calls = {}, notes = {}, commands = {}, warns = {} }
	local shared = { Config = { Admin = { UserIds = { 7 } } }, LiveFeatures = { On = function(name) return name == "NightQuests" and o.on end },
		Net = { Net = { Server = { Notify = { Fire = function(_, p, text, kind) table.insert(w.notes, `{p.Name} {kind}: {text}`) end } } } } }
	local services = {
		AdminService = { IsAdmin = function(p) return p.Admin == true end },
		BaseShieldService = { TestAllowed = function() return o.place end },
		NightQuestService = { Test = function(p, action) table.insert(w.calls, `{p.Name} {action}`) return p.UserId ~= 8, `fait {action}` end },
	}
	w.players = { [7] = { Name = "Ada", UserId = 7, Admin = true }, [8] = { Name = "Bob", UserId = 8, Admin = true }, [9] = { Name = "Cléo", UserId = 9, Admin = false }, [7.5] = nil }
	local chat = {}
	local game = { GetService = function(_, name)
		return ({ Players = { GetPlayerByUserId = function(_, id) return w.players[id] end }, ReplicatedStorage = { WaitForChild = function() return shared end },
			RunService = { IsStudio = function() return o.studio == true end }, TextChatService = chat })[name]
	end }
	local Instance = { new = function(class)
		local c = { ClassName = class }
		c.Triggered = { Connect = function(_, fn) c.fire = function(id) fn({ UserId = id }) end end }
		return setmetatable({}, { __index = c, __newindex = function(_, k, v) c[k] = v if k == "Parent" and v == chat then w.commands[c.PrimaryAlias] = c end end })
	end }
	w.service = MODULE(game, { Parent = services }, function(m) return m end, Instance, function(t) table.insert(w.warns, t) end)
	w.service.Init()
	return w
end
-- 1. Au jeu DEV en ligne : l'admin de la liste ; chaque commande sa demande, et sa réponse affichée.
local w = monde({ on = true, place = true })
check(w.commands["/alarm"] ~= nil and w.commands["/dawn"] ~= nil and w.commands["/alarm"].ClassName == "TextChatCommand", "les deux commandes créées")
check(w.commands["/alarm"].AutocompleteVisible == false, "jamais proposées aux joueurs")
w.commands["/alarm"].fire(7)
w.commands["/dawn"].fire(7)
check(table.concat(w.calls, ", ") == "Ada break, Ada dawn", `demandes : {table.concat(w.calls, ", ")}`)
check(table.concat(w.notes, " | ") == "Ada Info: fait break | Ada Info: fait dawn", `réponses : {table.concat(w.notes, " | ")}`)
w.commands["/alarm"].fire(8)
check(#w.calls == 2 and w.notes[3] == "Bob Warning: Not allowed.", "admin hors de la liste : refusé en ligne")
w.commands["/alarm"].fire(9)
check(#w.calls == 2 and w.notes[4] == "Cléo Warning: Not allowed." and #w.warns == 2, "pas admin : refusé")
w.commands["/alarm"].fire(404)
check(#w.calls == 2 and #w.notes == 4, "joueur déjà parti : rien")
-- 2. Dans Studio : tout admin ; le refus de NightQuestService s'affiche en avertissement.
w = monde({ on = true, place = true, studio = true })
w.commands["/dawn"].fire(8)
check(w.calls[1] == "Bob dawn" and w.notes[1] == "Bob Warning: fait dawn", "Studio : tout admin, refus du service affiché")
w.commands["/dawn"].fire(9)
check(#w.calls == 1, "Studio : un joueur pas admin reste refusé")
-- 3. Ailleurs (PROD, TEST, LAB) ou interrupteur coupé : aucune commande, et Handle refuse.
for _, o in { { on = true, place = false }, { on = false, place = true }, { on = true, place = false, studio = true } } do
	w = monde(o)
	check(next(w.commands) == nil, `place {o.place}, interrupteur {o.on} : aucune commande`)
	check(w.service.Handle(w.players[7], "break") == false and #w.calls == 0, `place {o.place}, interrupteur {o.on} : refusé`)
end
print(`{total} vérification(s), {bad} échec(s)`)

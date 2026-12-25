---------------------------------------------------------------- sonsmonde2512 : pose des sons, relevé de ce qui se joue
-- Attentes en littéraux. HEARD : chaque Sound:Play, avec son heure et ce qui le porte.
local K, F = 0, 0
local function ok(cond, text)
	K += 1
	if not cond then
		F += 1
	end
	if not cond or VERBOSE then
		print((if cond then "  ok   " else "  ÉCHEC ") .. text)
	end
end
local HEARD = {}
do
	local play = Methods.Play
	Methods.Play = function(self, ...)
		if self:IsA("Sound") then
			table.insert(HEARD, { name = self.Name, t = now(), at = self.Parent, sound = self })
		end
		return if play then play(self, ...) else nil
	end
end
local function heard(name, from)
	local list = {}
	for _, e in HEARD do
		if e.name == name and e.t >= (from or 0) then
			table.insert(list, e)
		end
	end
	return list
end
local function posed(create, root, names)
	if MODE == "absent" then
		return
	end
	local box = root:FindFirstChild("Sounds") or create("Folder", { Name = "Sounds" }, root)
	for _, name in names do
		create("Sound", { Name = name, Looped = name == "Guard_Snore" }, box)
	end
end
local ON = MODE == "pose"
local function fin()
	print(string.format("SONS %d vérification(s), %d échec(s)", K, F))
end

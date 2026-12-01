-- Écoute en Edit, sans Play, des sons de coup des 21 armes de L-579 (chef VFX et son, 01/12). Un son par arme, joué au
-- marqueur Impact. Candidats de la bibliothèque Roblox sous licence seulement (ProSoundEffects, APMOfficial), rangés dans
-- Workspace/_ECOUTE_Armes/NN_Arme/k_Nom (LAB). Jamais les sons d'un autre jeu, jamais un son mis en ligne par un joueur.
-- Coller dans la barre de commande, puis :
--   _G.ECOUTE_ARME(n)       les 3 candidats de l'arme n, l'un après l'autre (1,4 s d'écart). Ex. _G.ECOUTE_ARME(3) (poêle)
--   _G.ECOUTE_ARME(n, k)    seulement le candidat k. Ex. _G.ECOUTE_ARME(3, 2)
--   _G.ECOUTE_ARMES()       le candidat 1 des 21 armes, dans l'ordre de L-579
--   _G.ECOUTE_LISTE()       la liste des numéros
-- Chaque son est coupé à 1,2 s (un coup est court) ; tout passe par des AudioPlayer détruits à la fin.
local SoundService = game:GetService("SoundService")
local function root() local r = workspace:FindFirstChild("_ECOUTE_Armes"); assert(r, "_ECOUTE_Armes introuvable"); return r end
local function weapon(n)
	for _, f in root():GetChildren() do if f.Name:match("^" .. string.format("%02d", n) .. "_") then return f end end
	error("arme n° " .. n .. " introuvable")
end
local function sounds(f)
	local list = {}
	for _, s in f:GetChildren() do if s:IsA("Sound") then table.insert(list, s) end end
	table.sort(list, function(a, b) return a.Name < b.Name end)
	return list
end
local function play(s, cut)
	local h = Instance.new("Folder"); h.Name = "_EcouteArme"; h.Parent = SoundService
	local pl = Instance.new("AudioPlayer"); pl.Asset = s.SoundId; pl.Volume = s.Volume; pl.PlaybackSpeed = 1; pl.Parent = h
	local out = Instance.new("AudioDeviceOutput"); out.Parent = h
	local w = Instance.new("Wire"); w.SourceInstance = pl; w.TargetInstance = out; w.Parent = h
	local t0 = os.clock(); while not pl.IsReady and os.clock() - t0 < 5 do task.wait() end
	-- benchmark des coups sur une vitre (01/12) : le son doit se reconnaître en 20 ms ; on démarre au début audible
	-- mesuré (attribut StartAt), puisqu'un fichier ne se coupe pas dans Roblox. PlaybackSpeed toujours 1.
	pl.TimePosition = s:GetAttribute("StartAt") or 0
	pl:Play()
	task.wait(cut or 1.2)
	h:Destroy()
end
_G.ECOUTE_ARME = function(n, k)
	local f = weapon(n)
	local list = sounds(f)
	local done = {}
	for i, s in list do
		if not k or i == k then
			play(s)
			table.insert(done, i .. " = " .. (s:GetAttribute("Note") or s.Name))
			task.wait(0.2)
		end
	end
	return f.Name .. " : " .. table.concat(done, " ; ")
end
_G.ECOUTE_ARMES = function()
	local done = {}
	for n = 1, #root():GetChildren() do
		local f = weapon(n)
		play(sounds(f)[1], 1.0)
		table.insert(done, f.Name)
		task.wait(0.3)
	end
	return "candidat 1 de : " .. table.concat(done, ", ")
end
_G.ECOUTE_LISTE = function()
	local t = {}
	for _, f in root():GetChildren() do table.insert(t, f.Name) end
	table.sort(t)
	return table.concat(t, " | ")
end
return "prêt : _G.ECOUTE_ARME(3) ; _G.ECOUTE_ARME(3, 2) ; _G.ECOUTE_ARMES() ; _G.ECOUTE_LISTE()"

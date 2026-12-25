-- sonsevents2512, partie « décor » (collé après disco2512/pre.luau, discovolcan/client.luau et la mise en place de discovolcan/tests.luau) :
-- vrais EventActionsService, StoreHeistService, WindowService, EventDecorController, VolcanoScene, MomentSounds. Attentes en littéraux.
-- VARIANTE : pose, absent, coupe (voir ecrans.luau).
CLASS_EVENTS.Ended = true
local LOG = {}
function Methods.Play(self)
	local at = self.Parent
	table.insert(LOG, { t = now(), name = self.Name, sound = self, at = if at:IsA("Attachment") then rawget(at, "_props").PoseA else nil })
end
do -- Attachment.WorldPosition en écriture (le faux Roblox ne fait que la lire)
	local set = InstanceMT.__newindex
	InstanceMT.__newindex = function(self, key, value)
		if key == "WorldPosition" then
			rawget(self, "_props").PoseA = value
			return
		end
		set(self, key, value)
	end
end
if VARIANTE ~= "absent" then
	local sounds = folder(ReplicatedStorage:FindFirstChild("Assets"), "Sounds")
	for _, name in { "Event_CrateLand", "Volcano_Rumble", "Volcano_Erupt", "Volcano_End", "Meteor_Impact", "Meteor_Break" } do
		make("Sound", { Name = name }, sounds)
	end
end
local POSE = VARIANTE == "pose"
local function heard(name, from)
	local list = {}
	for _, e in LOG do
		if e.name == name and e.t >= (from or 0) then table.insert(list, e) end
	end
	return list
end
local function count(label, name, from, want)
	local n = #heard(name, from)
	check(n == (if POSE then want else 0), `{label} : {name} {n} fois, attendu {if POSE then want else 0}`)
end
moveTo(A, Vector3.new(190, 3, 0))
flush()
local cl = decorClient(A)
cl.beat(3) -- arrivé depuis plus de 2 s

section("METEOR SHOWER")
local at0 = now()
launch("MeteorShower")
cl.beat(3)
count("réveil", "Volcano_Rumble", at0, 1)
count("explosion", "Volcano_Erupt", at0, 1)
if POSE then
	check(near(heard("Volcano_Erupt")[1].t - at0, 1.4, 0.21), `il explose à 1,4 s, avec la colonne ({heard("Volcano_Erupt")[1].t - at0})`)
	check(heard("Volcano_Rumble")[1].t < heard("Volcano_Erupt")[1].t and heard("Volcano_Rumble")[1].at == nil, "il gronde avant, pour ce joueur seul")
end
local waited = 0
while #rocks() == 0 and waited < 20 do cl.beat(0.1) waited += 0.1 end
local fallen = {}
for _, rock in rocks() do table.insert(fallen, rock:GetAttribute("To")) end
check(#fallen >= 1, `des roches en vol ({#fallen})`)
count("en vol", "Meteor_Impact", at0, 0)
cl.beat(6)
count("tombées", "Meteor_Impact", at0, #fallen)
local placed = 0
for _, e in heard("Meteor_Impact") do
	for _, to in fallen do placed += if e.at and (e.at - to).Magnitude < 0.01 then 1 else 0 end
end
check(placed == (if POSE then #fallen else 0), `chacun là où elle tombe ({placed})`)

section("Un joueur arrivé pendant l'événement")
do
	local at = now()
	local late = decorClient(B)
	late.beat(4)
	count("arrivé en route", "Volcano_Rumble", at, 0)
	count("arrivé en route", "Volcano_Erupt", at, 0)
	count("roches déjà au sol", "Meteor_Impact", at, 0)
	local M = named("EventMeteor")[1]
	local pos = M:GetPivot().Position
	moveTo(A, Vector3.new(pos.X, 3, pos.Z + 7), Vector3.new(0, 0, -1))
	equipCasse(A)
	for _ = 1, 60 do
		fireAs(A, "HitWindow", M:GetAttribute("WindowId"))
		cl.beat(0.2)
	end
	check(M:GetAttribute("MeteorOpen") == true, "le météore est ouvert")
	late.beat(0.5) -- les deux joueurs ont leur propre scène
	count("ouvert, chez chacun des deux", "Meteor_Break", at, 2)
	if POSE then check((heard("Meteor_Break")[1].at - pos).Magnitude < 0.01, "là où il est") end
	count("ses caisses ne sont pas celles de la boule", "Event_CrateLand", at0, 0)
	at = now()
	cl.beat(1)
	local third = decorClient(B)
	third.beat(3)
	count("météore déjà ouvert à l'arrivée", "Meteor_Break", at, 0)
	for fn in third.beats do third.beats[fn] = nil end
	for fn in late.beats do late.beats[fn] = nil end
end

section("Relancé, puis fini")
do
	local at = now()
	launch("MeteorShower")
	cl.beat(3)
	count("relancé : il se réveille encore", "Volcano_Erupt", at, 1) -- seul cl avance image par image
	count("relancé : ce n'est pas la fin", "Volcano_End", at, 0)
	at = now()
	stop()
	cl.beat(2)
	count("fini : une fois chez chacun des trois joueurs", "Volcano_End", at, 3)
end

section("DISCO : les caisses de la boule")
do
	local at = now()
	launch("Disco")
	local first = nil
	for _ = 1, 300 do
		cl.beat(0.1)
		if #shelves() > 0 then first = first or now() end
	end
	local boxes = shelves()
	check(#boxes >= 1, `des caisses sont tombées ({#boxes})`)
	local list = heard("Event_CrateLand", at)
	check(if POSE then #list >= 1 and #list <= #boxes * 3 else #list == 0, `leur chute s'entend ({#list} pour {#boxes} caisses)`)
	if POSE then
		local low = true
		for _, e in list do low = low and e.at ~= nil and e.at.Y < 3 and e.t > first + 0.35 end
		check(low, "au sol, pas au départ de la boule")
	end
	stop()
	cl.beat(3)
	count("DISCO finie : pas la fin d'un volcan", "Volcano_End", at, 0)
end

section("Sept roches à la fois : quatre sons au plus ; tout se tait avec la scène")
do
	local scene = make("Folder", { Name = "Faux" }, nil)
	for i = 1, 7 do
		local rock = make("Configuration", { Name = "Rock" }, scene)
		rock:SetAttribute("To", Vector3.new(i * 30, 0, 0))
		rock:SetAttribute("At", 0)
		rock:SetAttribute("Flight", 3)
	end
	local assets = ReplicatedStorage.Assets.FX.Evenements
	local Volcano = requireModule(ServerStorage.BancDecor1.EventDecor.VolcanoScene, "decor1")
	local made = Volcano.new({ Assets = assets, Scene = scene, Place = assets.ENV_Event_Volcano:GetAttribute("Place"), Phone = false, Effects = false, Position = function() return nil end, Decor = sharedModule("Config/EventActions").Decor, Wakes = false })
	local at = now()
	made:Step(10, 0.1, 1)
	count("en vol", "Meteor_Impact", at, 0)
	made:Step(12, 0.1, 3.1)
	count("elles tombent ensemble", "Meteor_Impact", at, 4)
	made:Step(12.1, 0.1, 3.2)
	made:Step(12.2, 0.1, 3.3)
	count("aucune ne s'entend deux fois", "Meteor_Impact", at, 4)
	count("volcan déjà réveillé", "Volcano_Erupt", at, 0)
	for _, e in heard("Meteor_Impact", at) do e.sound.Ended:Fire() end
	local rock = make("Configuration", { Name = "Rock" }, scene)
	rock:SetAttribute("To", Vector3.new(0, 0, 90))
	rock:SetAttribute("At", 2)
	rock:SetAttribute("Flight", 3)
	made:Step(13, 0.1, 4)
	made:Step(15, 0.1, 6)
	count("les premiers finis, une autre s'entend", "Meteor_Impact", at, 5)
	made:Destroy()
	local alive = 0
	for _, e in heard("Meteor_Impact", at) do alive += if e.sound.Parent ~= nil then 1 else 0 end
	check(alive == 0, `scène retirée : plus un son ({alive})`)
end
check(cl.Decor.GetState().Errors == 0, "aucune erreur dans le décor")
summary("sonsevents2512 décor " .. VARIANTE)

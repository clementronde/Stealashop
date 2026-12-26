posed(new, assets, { "Heist_Alarm", "Alarm_Broken", "TheftAlert_Siren" })
local function shop(name, x, owner)
	local plot = new("Model", { Name = name })
	plot.WorldPivot = CFrame.new(x, 0, 40)
	new("Part", { Name = "Bounds", Size = Vector3.new(20, 10, 20), CFrame = CFrame.new(x, 5, 40) }, plot)
	new("Part", { Name = "Window", Size = Vector3.new(12, 7, 0.4), CFrame = CFrame.new(x, 4, 30), Material = Enum.Material.Glass }, plot):SetAttribute("WindowId", name)
	plot:SetAttribute("OwnerUserId", owner.UserId)
	plot.Parent = map
	addTag(plot, "PlayerPlot")
	return plot
end
local mine, his = shop("PLOT_Shop_01", -100, LOCAL), shop("PLOT_Shop_02", 100, FAR)
local WS = requireModule(MODULES["server/Services/WindowService.luau"], "server")
WS.Init()
taskLib.spawn(WS.Start)
windowB:SetAttribute("Broken", true)
his.Window:SetAttribute("Broken", true) -- déjà cassée quand ce joueur arrive
local function client(name)
	return requireModule(MODULES[`client/Controllers/{name}.luau`], "client")
end
local WC, SC, Alarm, Alert = client("WindowController"), client("ShatterController"), client("ShopAlarmController"), client("TheftAlertController")
WC.Init()
for _, controller in { WC, SC, Alarm, Alert } do
	taskLib.spawn(controller.Start)
end
step(1)

local function put(player, x, z)
	player.Character.HumanoidRootPart.CFrame = CFrame.new(x, 3, z)
end
-- Ce qui sonne en ce moment, son par son : { son, … }.
local function ringing(name)
	local list = {}
	for _, e in heard(name) do
		if not rawget(e.sound, "_destroyed") and e.sound.Parent ~= nil then
			table.insert(list, e)
		end
	end
	return list
end
local function smash(plot, z)
	plot.Window:SetAttribute("Broken", true)
	FAKE_REMOTES.WindowBroken.clientSignal:Fire(plot.Name, Vector3.new(plot.WorldPivot.X, 4, z or 30), OTHER)
	step(0.3)
end
local function rebuild(plot)
	plot.Window:SetAttribute("Broken", false)
	step(11)
end
local function alert(active, thief)
	FAKE_REMOTES.TheftAlert.clientSignal:Fire(active, thief, nil)
	step(0.3)
end
local function count(want, text, name)
	local n = #ringing(name or "Heist_Alarm")
	ok(n == (if ON then want else 0), `{text} ({n})`)
end

---------------------------------------------------------------- rue : plus d'alarme
count(0, "arrivée, une boutique et un magasin déjà cassés : silence")
local thuds = #heard("Glass_BreakThud")
windowA:SetAttribute("Broken", true)
FAKE_REMOTES.WindowBroken.clientSignal:Fire("STORE_Z1_Superette", Vector3.new(1, 4, 19.8), OTHER)
step(1)
ok(#heard("Heist_Alarm") == 0, "magasin de la rue cassé : aucune alarme")
ok(#heard("Glass_BreakThud") == thuds + 1 and #heard("Glass_BreakShatter") == 1, "les sons de verre d'avant, tels quels")

---------------------------------------------------------------- boutique d'un autre, vue par un passant
rebuild(his)
smash(his)
count(1, "la vitre d'une boutique casse : l'alarme sonne")
if ON then
	local e = ringing("Heist_Alarm")[1]
	ok(e.at:IsA("Attachment") and (e.at.WorldPosition - Vector3.new(100, 4, 30)).Magnitude < 0.01, "à cette boutique, en 3D")
	ok(e.sound.Looped == true, "en boucle")
end
step(2)
count(1, "personne n'est encore entré : elle continue")
put(OTHER, 100, 40)
step(3)
count(1, "le voleur est dedans : elle continue")
put(OTHER, 100, 20)
step(0.15)
count(1, "il sort : le fondu a commencé, pas de coupure nette")
step(0.5)
count(0, "0,3 s plus tard : fini")

rebuild(his)
put(OTHER, 100, 40)
smash(his)
step(9)
count(1, "encore dedans à 9,3 s : elle sonne")
local last = ringing("Heist_Alarm")[1]
step(0.9)
local faded = false
for _, tween in TWEENS do
	faded = faded or (last ~= nil and tween.Instance == last.sound and tween.Goals.Volume == 0)
end
ok(faded == ON, "elle baisse avant la fin, sans coupure nette")
count(0, "au bout de 10 s : fini")
step(5)
count(0, "elle ne reprend pas")

rebuild(his)
smash(his)
OTHER:SetAttribute("BatStun", "Stun")
step(0.6)
count(0, "le voleur est frappé dedans : fini")
OTHER:SetAttribute("BatStun", nil)
step(1)
count(0, "il se relève dedans : elle ne reprend pas")

rebuild(his)
put(FAR, 100, 40)
put(OTHER, 100, 20)
smash(his)
step(1)
count(1, "son propriétaire dedans ne compte pas comme un voleur")
step(10)

---------------------------------------------------------------- ma boutique
put(OTHER, -100, 20)
smash(mine)
count(1, "ma vitre casse : mon alarme sonne")
if ON then
	ok(not ringing("Heist_Alarm")[1].at:IsA("Attachment"), "entendue où que je sois")
end
put(OTHER, -100, 40)
alert(true, OTHER)
count(1, "l'alerte de vol s'ouvre : la même alarme, pas une deuxième")
ok(#heard("TheftAlertSiren") == (if MODE == "absent" or ON then 0 else 1), "la sirène d'avant : seulement si l'alarme ne peut pas sonner")
alert(false)
step(0.4)
count(0, "l'alerte finit : fini")
rebuild(mine)
alert(true, OTHER)
count(1, "alerte sans casse à l'instant (vitre déjà cassée) : elle sonne")
Alarm.Silence()
step(0.4)
count(0, "l'alarme du verrou sonne : celle-ci se tait")
alert(false)
step(1)

---------------------------------------------------------------- alarme en panne
local function sputters(from)
	return #heard("Alarm_Broken", from)
end
put(LOCAL, 100, 20)
local t = now()
his:SetAttribute("AlarmBroken", true)
step(0.3)
count(1, "panne d'une boutique toute proche : la salve", "Alarm_Broken")
if ON then
	local e = ringing("Alarm_Broken")[1]
	ok(e.at:IsA("Attachment") and (e.at.WorldPosition - Vector3.new(100, 5, 30)).Magnitude < 0.01, "à sa façade, en 3D")
end
step(2.4)
count(1, "elle dure 3 s", "Alarm_Broken")
step(1)
count(0, "puis se tait", "Alarm_Broken")
step(10.5)
ok(sputters(t) == (if ON then 1 else 0), "rien avant 15 s")
step(1.2)
count(1, "à 15 s : une courte", "Alarm_Broken")
step(1.2)
count(0, "d'une seconde environ", "Alarm_Broken")
step(29)
ok(sputters(t) == (if ON then 4 else 0), `une courte toutes les 15 s ({sputters(t)})`)
put(LOCAL, 100, -20)
local from = now()
step(31)
ok(sputters(from) == 0, "à 50 studs : rien")
put(LOCAL, 100, 20)
his:SetAttribute("AlarmBroken", nil)
from = now()
step(31)
ok(sputters(from) == 0, "alarme réparée : rien")
for _, name in { "Heist_Alarm", "Alarm_Broken", "ShopAlarmController" } do
	ok(not logHas(name, "WARN", "client"), `aucun avertissement ({name})`)
end
fin()

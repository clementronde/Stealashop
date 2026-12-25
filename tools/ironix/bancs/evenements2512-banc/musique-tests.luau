-- Point 15 : attentes en littéraux. Fondu 2 s (Music.FadeTime), musiques revues 4 fois par seconde, thème relu chaque seconde.
local ON = SCENARIO ~= "off"
local FX = ReplicatedStorage.Assets:FindFirstChild("FX") or folder(ReplicatedStorage.Assets, "FX")
for _, id in { "Disco", "MeteorShower" } do -- comme la place DEV : MusicName et MusicVolume sur chaque modèle
	local fx = make("Model", { Name = "FX_Event_" .. id }, FX)
	fx:SetAttribute("MusicName", "MUS_Event_" .. id)
	fx:SetAttribute("MusicVolume", 0.15)
	fx:SetAttribute("FadeTime", 2)
end
local alice = newPlayer("Alice")
spawnCharacter(alice, Vector3.new(-150, 3, 0))
startClient(alice)
local Music = clientModule("MusicController")
local Theme = clientModule("EventThemeController")
local Chase = clientModule("ChaseController")
local function state() return Music.GetState() end
local function level(name) return state().Levels[name] or 0 end
local function theme(id, seconds)
	Workspace:SetAttribute("AdminAbuseTheme", id)
	Workspace:SetAttribute("AdminAbuseThemeEndsAt", if id then Workspace:GetServerTimeNow() + seconds else nil)
end
local function copies(name) -- sons joués pour ce nom : copies du jeu, hors Assets
	local list = {}
	for _, child in SoundService:GetChildren() do
		if child:IsA("Sound") and child.Name == name then table.insert(list, child) end
	end
	return list
end
advance(3)
local bg = state().Track
check(bg ~= nil and level(bg) == 1, `Q0 le fond joue, plein ({bg})`)

section("Q1. Son absent : le fond continue, une seule ligne")
theme("Disco", 300)
advance(20)
check(state().Track == bg and level(bg) == 1, `Q1 DISCO sans MUS_Event_Disco : la musique de fond ne change pas ({state().Track})`)
do
	local n = 0
	for _, l in LOG do if string.find(l.text, "MUS_Event_Disco", 1, true) then n += 1 end end
	check(n == (if ON then 1 else 0), `Q1 une seule ligne dans la sortie de Studio en 20 s, aucune coupé ({n})`)
end
theme(nil)
advance(5)

section("Q2. Son présent : fondu depuis le fond, puis retour")
addMusic("MUS_Event_Disco", 0.5)
theme("Disco", 300)
advance(1.3)
if not ON then
	advance(5)
	check(state().Track == bg and level(bg) == 1, "coupé : le fond joue toujours, plein")
	check(#copies("MUS_Event_Disco") == 1 and math.abs(copies("MUS_Event_Disco")[1].Volume - 0.15) < 0.001, `coupé : la musique du thème par-dessus lui, à 0,15, comme avant ({#copies("MUS_Event_Disco")})`)
	theme(nil)
	advance(5)
	check(#copies("MUS_Event_Disco") == 0, "coupé : elle part avec le thème")
	summary("musique off")
	return
end
local t = 0
while state().Track ~= "MUS_Event_Disco" and t < 2 do advance(0.05) t += 0.05 end
check(state().Track == "MUS_Event_Disco" and state().Event == "Event", `Q2 la musique de l'événement est visée ({state().Track})`)
advance(1)
local up, down = level("MUS_Event_Disco"), level(bg)
check(up > 0.35 and up < 0.65 and math.abs(up + down - 1) < 0.05, `Q2 à mi-fondu : l'une monte pendant que l'autre descend ({up}, {down})`)
advance(1.5)
check(level("MUS_Event_Disco") == 1 and level(bg) == 0, "Q2 après 2 s : l'événement seul, plein")
check(#copies("MUS_Event_Disco") == 1 and math.abs(copies("MUS_Event_Disco")[1].Volume - 0.5) < 0.001, `Q2 une seule copie, au volume du Sound de Clément ({#copies("MUS_Event_Disco")})`)
alice:SetAttribute("MusicVolume", 0.4)
advance(0.2)
check(math.abs(copies("MUS_Event_Disco")[1].Volume - 0.2) < 0.001, "Q2 le réglage du joueur compte")
alice:SetAttribute("MusicVolume", nil)

section("Q3. Poursuite, camion et vol passent devant, puis l'événement revient")
local chased = false
local plain = Chase.IsChased
Chase.IsChased = function() return chased end
chased = true
advance(6)
check(state().Track == "MUS_Chase", `Q3 poursuite : MUS_Chase ({state().Track})`)
chased = false
advance(3)
check(state().Track == "MUS_Event_Disco" and level("MUS_Event_Disco") > 0.9, "Q3 puis la musique de l'événement revient")
Chase.IsChased = plain
local truck = make("Model", { Name = "ENV_Event_Truck" }, Workspace)
truck.PrimaryPart = make("Part", { Name = "Root", Anchored = true, Size = Vector3.new(2, 2, 2), CFrame = CFrame.new(-150, 1, 20) }, truck)
addTag(truck, "EventTruck")
advance(3)
check(state().Track == "MUS_Truck", `Q3 près du camion : MUS_Truck ({state().Track})`)
truck:Destroy()
advance(3)

section("Q4. Objet mis à l'abri : le silence prévu reste, puis l'événement")
addMusic("MUS_Steal", 0.45)
do
	chased = true
	Chase.IsChased = function() return chased end
	alice:SetAttribute("Carrying", "Rare")
	advance(2)
	local stolen = state().Track
	alice:SetAttribute("Carrying", nil)
	chased = false
	serverFire("ItemSecured", alice, "x", 1, 1, nil, "Store")
	advance(0.4)
	local silent = state().Track
	advance(3.5)
	check(stolen == "MUS_Steal" and silent == nil and state().Track == "MUS_Event_Disco", `Q4 {stolen}, silence ({silent}), puis {state().Track}`)
	Chase.IsChased = plain
end

section("Q5. Fin de l'événement : le fond reprend, tout de suite")
theme(nil)
advance(1.4)
check(state().Track == bg, `Q5 le fond est visé dès la fin, sans attendre la sortie du décor ({state().Track})`)
advance(2.2)
check(level(bg) == 1 and level("MUS_Event_Disco") == 0 and copies("MUS_Event_Disco")[1].Playing == false, "Q5 fond plein, musique de l'événement arrêtée")
addMusic("MUS_Event_ItemRain", 0.3)
Workspace:SetAttribute("LiveEvent", "ItemRain")
Workspace:SetAttribute("LiveEventEndsAt", Workspace:GetServerTimeNow() + 60)
advance(3)
check(state().Track == "MUS_Event_ItemRain", `Q6 un événement live sans thème a la sienne aussi ({state().Track})`)
advance(62)
check(state().Track == bg, "Q6 et le fond revient à son heure de fin")
check(Theme.Playing() == nil, "Q7 plus aucun thème voulu")
summary("musique on")

-- Scénarios du banc l959 (voir run.sh). MODE, SOURCES, VERBOSE : posés par run.sh ; faux Roblox : a465-banc/fake.luau.
local function near(a, b, eps)
	return math.abs(a - b) <= (eps or 1e-6)
end

local function setFeature(name, value)
	local key = "shared/Config/Features.luau"
	local src, n = string.gsub(SOURCES[key], "\n(%s*" .. name .. " = )%a+,", "\n%1" .. tostring(value) .. ",")
	assert(n == 1, name .. " introuvable dans Config/Features")
	SOURCES[key] = src
end

---------------------------------------------------------------- trip (module seul)
if MODE == "trip" then
	local _, controllers = mountAll()
	local Trip = requireModule(controllers.Tension.Trip)
	check(Trip.Classify(false, false) == nil, "C1 ni magasin PNJ ni boutique d'un autre : pas un vol (ramassage)")
	check(Trip.Classify(true, false) == "NPC", "C2 dans un magasin PNJ : vol PNJ")
	check(Trip.Classify(false, true) == "PvP", "C3 dans la boutique d'un autre joueur : vol PvP")
	check(Trip.Started(nil, 5) == nil, "C4 pas de vol : pas de trajet")
	local npc = Trip.Started("NPC", 5)
	check(npc.Kind == "NPC" and npc.Phase == "Carry" and npc.Since == 5, "C5 vol PNJ : phase Carry")
	local ext = Trip.Ended(npc, true, true, false, 9)
	check(ext and ext.Phase == "Extend" and ext.Since == 9, "E1 vol PNJ fini vivant en zone safe : prolongé")
	check(Trip.Ended(npc, true, false, false, 9) == nil, "E2 fini hors zone safe (perte, capture) : fini")
	check(Trip.Ended(npc, false, true, false, 9) == nil, "E3 mort : fini")
	check(Trip.Ended(npc, true, true, true, 9) == nil, "E4 déjà chez lui : fini")
	check(Trip.Ended(Trip.Started("PvP", 1), true, true, false, 9) == nil, "E5 vol PvP : arrêt au dépôt")
	check(Trip.Ended(ext, true, true, false, 10) == nil, "E6 un prolongement ne se prolonge pas")
	local f = { Carrying = false, Alive = true, InSafe = true, Home = false, Now = 20 }
	check(Trip.Keep(ext, f, 30) == ext, "K1 prolongé : gardé en zone safe, avant l'arrivée")
	f.Now = 39
	check(Trip.Keep(ext, f, 30) == ext, "K2 30 s pile : gardé")
	f.Now = 39.5
	check(Trip.Keep(ext, f, 30) == nil, "K3 plus de 30 s : fini (pas de fléchage permanent)")
	f.Now = 20
	f.Home = true
	check(Trip.Keep(ext, f, 30) == nil, "K4 arrivé au seuil : fini")
	f.Home = false
	f.InSafe = false
	check(Trip.Keep(ext, f, 30) == nil, "K5 ressorti de la zone safe : fini (changement de trajet)")
	f.InSafe = true
	f.Carrying = true
	check(Trip.Keep(ext, f, 30) == nil, "K6 nouveau portage pendant le prolongement : fini")
	f.Carrying = false
	f.Alive = false
	check(Trip.Keep(ext, f, 30) == nil, "K7 mort : fini")
	check(Trip.Keep(npc, { Carrying = true, Alive = true, InSafe = false, Home = false, Now = 99 }, 30) == npc, "K8 portage en cours : gardé, sans durée")
	check(Trip.Keep(npc, { Carrying = false, Alive = true, InSafe = false, Home = false, Now = 6 }, 30) == nil, "K9 portage fini : fini")
	check(Trip.Goal(Trip.Started("PvP", 1), false) == "Door", "G1 vol PvP, dehors : l'entrée")
	check(Trip.Goal(Trip.Started("PvP", 1), true) == "Deposit", "G2 vol PvP, dans sa boutique : la DepositZone")
	check(Trip.Goal(ext, false) == "Door", "G3 prolongé : le seuil (porte)")
	finish("trip")
	return
end

---------------------------------------------------------------- monde commun
local Assets = newInstance("Folder", { Name = "Assets", Parent = ReplicatedStorage })
local FX = newInstance("Folder", { Name = "FX", Parent = Assets })
do
	local m = newInstance("Model", { Name = "FX_ChaseChevron", Pivot = Vector3.new(0, 0.1, 0), Parent = FX })
	local r = newInstance("Part", { Name = "Root", Position = Vector3.new(0, 0.1, 0), Size = Vector3.new(0.2, 0.2, 0.2), Parent = m })
	m.PrimaryPart = r
	for _, n in { "Left", "Right" } do
		newInstance("Part", { Name = n, Position = Vector3.new(0, 0.09, 0), Size = Vector3.new(0.5, 0.1, 2.4), Parent = m })
	end
end
GROUND_Y = 0.5

local character = newInstance("Model", { Name = "Ada", Parent = Workspace })
local root = newInstance("Part", { Name = "HumanoidRootPart", Position = Vector3.new(0, 3, 0), Parent = character })
newInstance("Humanoid", { Name = "Humanoid", Health = 100, Parent = character })
LocalPlayer.Character = character
-- Sa boutique : porte en z −60, volume Bounds de z −120 à −80, DepositZone au centre (z −100).
local plot = newInstance("Model", { Name = "Plot_1", Parent = Workspace })
plot:SetAttribute("OwnerUserId", LocalPlayer.UserId)
addTag(plot, "PlayerPlot")
newInstance("Model", { Name = "PlotDoor", Pivot = Vector3.new(0, 4, -60), Parent = plot })
newInstance("Part", { Name = "Bounds", Position = Vector3.new(0, 0, -100), Size = Vector3.new(40, 40, 40), Parent = plot })
newInstance("Part", { Name = "DepositZone", Position = Vector3.new(0, 0, -100), Size = Vector3.new(8, 1, 8), Parent = plot })
-- Boutique d'un autre joueur : x de 60 à 100.
local other = newInstance("Model", { Name = "Plot_2", Parent = Workspace })
other:SetAttribute("OwnerUserId", 999)
addTag(other, "PlayerPlot")
newInstance("Model", { Name = "PlotDoor", Pivot = Vector3.new(80, 4, 30), Parent = other })
newInstance("Part", { Name = "Bounds", Position = Vector3.new(80, 0, 0), Size = Vector3.new(40, 40, 40), Parent = other })

-- Volumes simples : magasin PNJ x < −50 ; zone safe z ≤ −30 ou x ≥ 50 ; boutique = sa pièce Bounds (marge comprise).
local storeModel = newInstance("Model", { Name = "STORE_Z1_Test" })
local stubs = {
	StoreZone = { dir = nil, value = { Contains = function(p)
		return if p.X < -50 then storeModel else nil
	end } },
	SafeZone = { dir = nil, value = { Contains = function(p)
		return p.Z <= -30 or p.X >= 50
	end } },
	ShopInside = { dir = nil, value = { Contains = function(_, bounds, p, margin)
		local c, h, m = bounds.Position, bounds.Size * 0.5, margin or 0
		return math.abs(p.X - c.X) <= h.X + m and math.abs(p.Y - c.Y) <= h.Y + m and math.abs(p.Z - c.Z) <= h.Z + m
	end } },
	ProductIds = { dir = "Config", value = { IsDev = true } },
	ChaseController = { controller = true, value = { IsChased = function()
		return false
	end } },
	HeistController = { controller = true, value = { GetTimers = function()
		return {}
	end } },
}

local function count()
	local f = Workspace:FindFirstChild("ChaseChevrons")
	return if f then #f:GetChildren() else 0
end
local function at(x, z)
	root.Position = Vector3.new(x, 3, z)
end
local function carry(on)
	LocalPlayer:SetAttribute("Carrying", if on then "Epic" else nil)
end

if MODE == "off" then
	setFeature("StealReturnChevrons", false)
	setFeature("StealReturnChevronsDev", false)
end
local _, controllers = mountAll(stubs)
local Tension = requireModule(controllers.TensionController)
LocalPlayer:SetAttribute("TutorialStep", 0)
Tension.Start()
stepFor(0.3)

---------------------------------------------------------------- off (passe coupée)
if MODE == "off" then
	at(-70, 0)
	carry(true)
	stepFor(0.6)
	check(count() == 0 and Tension.GetState().Trip == nil, "X1 coupé, vol PNJ hors tuto : aucun chevron, comme avant")
	at(80, 0)
	carry(false)
	stepFrame(0.05)
	carry(true)
	stepFor(0.6)
	check(count() == 0 and Tension.GetState().Trip == nil, "X2 coupé, vol PvP hors tuto : aucun chevron")
	at(0, -40)
	carry(false)
	stepFor(0.6)
	check(count() == 0, "X3 coupé, en zone safe : rien de prolongé")
	finish("off")
	return
end

---------------------------------------------------------------- on
-- Ramassage hors vol (dans le couloir, ni magasin ni boutique) : rien.
at(0, 0)
carry(true)
stepFor(0.6)
check(count() == 0 and Tension.GetState().Trip == nil, "O1 objet ramassé hors vol : aucun chevron (Carrying seul ne suffit pas)")
carry(false)
stepFrame(0.05)

-- Vol PNJ : chevrons vers la porte de sa boutique.
at(-70, 0)
carry(true)
stepFor(0.6)
local s = Tension.GetState()
check(s.Trip == "NPC:Carry", `O2 vol dans un magasin PNJ : trajet NPC:Carry ({s.Trip})`)
check(count() > 0, `O3 vol PNJ : chevrons posés ({count()})`)
check(s.Target and near(s.Target.Z, -60) and near(s.Target.X, 0), "O4 cible : la porte de SA boutique (0, −60)")
-- Mis à l'abri en zone safe (z −40) : guidage prolongé.
at(0, -40)
stepFor(0.3)
carry(false)
stepFor(0.6)
check(Tension.GetState().Trip == "NPC:Extend" and count() > 0, "O5 gain mis à l'abri en zone safe : guidage prolongé")
stepFor(20)
check(count() > 0, "O6 toujours guidé 20 s plus tard")
stepFor(11)
check(count() == 0 and Tension.GetState().Trip == nil, "O7 plus de 30 s : chevrons retirés (pas de fléchage permanent)")

-- Arrivée au seuil (4 studs de la porte) : fini.
at(-70, 0)
carry(true)
stepFor(0.3)
at(0, -40)
carry(false)
stepFor(0.6)
check(count() > 0, "O8 nouveau vol PNJ mis à l'abri : prolongé")
at(0, -56)
stepFor(0.6)
check(count() == 0 and Tension.GetState().Trip == nil, "O9 arrivé au seuil de sa boutique : chevrons retirés")

-- Ressorti de la zone safe pendant le prolongement : fini.
at(-70, 0)
carry(true)
stepFor(0.3)
at(0, -40)
carry(false)
stepFor(0.6)
at(0, 0)
stepFor(0.6)
check(count() == 0 and Tension.GetState().Trip == nil, "O10 ressorti de la zone safe : chevrons retirés (changement de trajet)")

-- Capture (fin du portage hors zone safe) : fini.
at(-70, 0)
carry(true)
stepFor(0.3)
at(-60, 0)
carry(false)
stepFor(0.6)
check(count() == 0 and Tension.GetState().Trip == nil, "O11 objet perdu ou capturé hors zone safe : chevrons retirés")

-- Mort pendant le portage : fini, et rien ne revient sans nouvelle prise.
at(-70, 0)
carry(true)
stepFor(0.3)
character.Humanoid.Health = 0
stepFrame(0.05)
check(count() == 0, "O12 mort : chevrons retirés")
character.Humanoid.Health = 100
stepFor(0.6)
check(count() == 0 and Tension.GetState().Trip == nil, "O13 réapparu, toujours Carrying : pas de chevrons sans nouvelle prise")
carry(false)
stepFrame(0.05)

-- Vol PvP : porte, puis DepositZone une fois dans sa boutique ; arrêt au dépôt.
at(80, 0)
carry(true)
stepFor(0.6)
s = Tension.GetState()
check(s.Trip == "PvP:Carry" and count() > 0, `O14 vol chez un autre joueur : trajet PvP:Carry et chevrons ({s.Trip})`)
check(s.Target and near(s.Target.Z, -60), "O15 vol PvP, dehors : cible = entrée de sa boutique")
at(0, -90)
stepFor(0.6)
s = Tension.GetState()
check(s.Target and near(s.Target.Z, -100), "O16 vol PvP, dans sa boutique : cible = DepositZone")
carry(false)
stepFor(0.6)
check(count() == 0 and Tension.GetState().Trip == nil, "O17 vol PvP déposé : chevrons retirés, rien de prolongé")

-- Pendant le tuto : la flèche du tuto seule (SingleGuideArrow), même pour un vol identifié.
LocalPlayer:SetAttribute("TutorialStep", 4)
at(-70, 0)
carry(true)
stepFor(0.6)
check(count() == 0, "O18 pendant le tuto : aucun chevron (flèche du tuto seule)")
carry(false)
stepFrame(0.05)
finish("on")

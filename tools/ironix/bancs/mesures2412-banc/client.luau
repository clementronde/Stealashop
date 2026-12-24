--!nocheck
-- Banc mesures2412, partie client : vrai FrictionController et vrai Net. Ce qu'il envoie au serveur, et combien il lit.
plante()
local Net = partage("Net/Net")
local player = make("Player", { Name = "Zoé", UserId = 9 }, Players)
local gui = make("PlayerGui", { Name = "PlayerGui" }, player)
Players.LocalPlayer, CLIENT_PLAYER = player, player
local function ecran(nom)
	return make("ScreenGui", { Name = nom, Enabled = false }, gui)
end
local armes, hud = ecran("UI_WeaponShop"), ecran("UI_HUD")
local chargement = make("ScreenGui", { Name = "UI_Loading", Enabled = true }, gui)
local recus = {}
if ReplicatedStorage.Remotes:FindFirstChild("Friction") then
	Net.Server.Friction:Connect(function(_, kind, value)
		table.insert(recus, `{kind}{if value then ":" .. string.format("%.2f", value) else ""}`)
	end)
end
local function recu()
	local texte = table.concat(recus, " ")
	table.clear(recus)
	return texte
end
local function voulu(cible, quoi)
	local lu = recu()
	check(lu == (if ALLUME then cible else ""), `{quoi} : « {cible} » (lu « {lu} »)`)
end
local controleurs = folder(folder(folder(StarterPlayer, "StarterPlayerScripts"), "Client"), "Controllers")
local controleur = requireModule(moduleScript(controleurs, "FrictionController", "client/Controllers/FrictionController.luau"), "client")
taskLib.spawn(controleur.Start)
flush()

section("menu de Roblox")
check(#MENU == (if ALLUME then 1 else 0), "branché seulement si allumé")
for _, fn in MENU do fn() end
flush()
voulu("Menu", "menu ouvert")

section("fenêtres")
advance(1)
armes.Enabled = true
flush()
advance(1.5)
armes.Enabled = false
flush()
voulu("Open Screen_Weapons:1.50", "ouverte 1,5 s")
advance(1)
armes.Enabled = true
flush()
advance(2.5)
armes.Enabled = false
flush()
voulu("Open", "ouverte 2,5 s : pas un abandon")
hud.Enabled = true
hud.Enabled = false
flush()
voulu("", "écran qui n'est pas une fenêtre : rien")
advance(1)
local quetes = ecran("UI_Quests") -- recréé à la réapparition
flush()
quetes.Enabled = true
flush()
advance(1)
quetes.Enabled = false
flush()
voulu("Open Screen_Quests:1.00", "écran arrivé après le démarrage")

section("images par seconde")
FRAMETIME = 1 / 30
advance(40)
voulu("", "écran de chargement encore là : rien de mesuré")
chargement:Destroy()
flush()
advance(12)
voulu("", "12 s après le chargement : pas encore")
advance(6)
voulu("Fps:30.00", "moyenne des 15 premières secondes")
FRAMETIME = 1 / 50
advance(56)
voulu("", "moins d'une minute après : rien")
advance(8)
voulu("Fps:48.91", "puis une fois par minute, moyenne de la minute (un relevé à 30, vingt-neuf à 50)")
local avant = LECTURES
advance(600)
check(LECTURES - avant <= (if ALLUME then 300 else 0) and (not ALLUME or LECTURES - avant >= 290), `10 min : {LECTURES - avant} lectures, une toutes les 2 s, jamais une par image (36 000 images)`)
local dix = recu()
check(select(2, string.gsub(dix, "Fps", "")) == (if ALLUME then 10 else 0), `10 min : 10 envois au serveur (« {dix} »)`)

section("noms des écrans")
local reglages = partage("Config/Telemetry", "client").Friction
local contrat = SOURCES["shared/Contract/UI.luau"] .. SOURCES["shared/Config/Funnels.luau"] .. SOURCES["shared/Config/UiMotion.luau"]
for nom, court in reglages.Screens do
	check(string.find(contrat, `"{nom}"`, 1, true) ~= nil or string.find(contrat, `\t{nom} = `, 1, true) ~= nil, `{nom} existe`)
	check(#court <= 24 - #"Screen_" and string.find(court, "^%w+$") ~= nil, `{court} : un mot court, que le remote accepte`)
end
summary("client")

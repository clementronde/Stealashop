--!nocheck
-- Rangée ULTRA PERFORMANCE : vrais SettingsController, SettingsService, Net, DataService et Config sur le faux UI_Settings du banc
-- « reglages ». ON : l'interrupteur de Features dans la copie de src. Attentes écrites à la main.
moduleScript(SERVICES, "SettingsService", "server/Services/SettingsService.luau")
moduleScript(CONTROLLERS, "SettingsController", "client/Controllers/SettingsController.luau")
buildClickSounds()
advance(1000)
startServer()
local Lighting = games.client:GetService("Lighting")
Lighting.GlobalShadows = true

local ada = join("Ada", newProfile(), 1)
local gui = buildSettingsGui(ada:FindFirstChild("PlayerGui"))
local rows = addExtraRows(gui)
make("TextLabel", { Name = "RowHint", Text = "Fewer particles, no blur or shadows" }, rows.PerfRow)
rows.PerfRow.LayoutOrder = 7
local own = nil -- MODE « clement » et « cachee » : la rangée posée un jour par Clément
if MODE == "clement" or MODE == "cachee" then
	own = rows.PerfRow:Clone()
	own.Name = "UltraPerfRow"
	own.RowLabel.Text = "CLEMENT"
	own.Parent = rows
end
local hud = buildHud67(ada:FindFirstChild("PlayerGui"))
advance(1.5)
startClient(ada)
check(not logHas("[Loader Client]", "WARN"), "démarré sans erreur")
click(hud.SocialRow.SettingsButton)

local function perf()
	return ada:GetAttribute("PerfMode") == true
end
local function ultra()
	return ada:GetAttribute("UltraPerfMode") == true
end
local function saved()
	advance(0.6)
	return dataOf(ada).Settings
end
local row = rows:FindFirstChild("UltraPerfRow")

if own ~= nil then
	section("rangée posée par Clément")
	local found = 0
	for _, child in rows:GetChildren() do
		found += if child.Name == "UltraPerfRow" then 1 else 0
	end
	check(found == 1 and own.RowLabel.Text == "CLEMENT", "la sienne est prise : aucune copie, son texte laissé")
	click(own.Toggle)
	if ON then
		check(own.Visible ~= false and ultra() and switchShown(own.Toggle) == "ON", "elle marche")
	else
		check(own.Visible == false and ada:GetAttribute("UltraPerfMode") == nil, "interrupteur coupé : cachée, sans effet")
	end
	summary("scénario reglages")
	return
end

if not ON then
	section("interrupteur coupé : l'écran et la sauvegarde d'avant")
	check(row == nil, "pas de rangée ULTRA PERFORMANCE")
	click(rows.PerfRow.Toggle)
	check(perf() and ada:GetAttribute("UltraPerfMode") == nil, "PERFORMANCE MODE marche seul")
	local data = saved()
	check(data.Perf == true and data.Ultra == nil, "rien de neuf dans le profil")
	advance(1.1)
	fireAs(ada, "SaveSettings", 0.5, 0.5, true, "Classic", false, true, true, true, true, "Normal", true)
	check(dataOf(ada).Settings.Ultra == nil and ada:GetAttribute("UltraPerfMode") == nil, "envoi forgé : ignoré")
	leave(ada)
	SAVED["Player_1"].Settings = { Music = 0.4, Ultra = true }
	local back = join("Ada", nil, 1)
	advance(1.5)
	check(back:GetAttribute("UltraPerfMode") == nil, "ULTRA sauvegardé avant la coupure : pas posé")
	fireAs(back, "SaveSettings", 0.5, 0.5, true, "Classic", false, true, true, true, true, "Normal")
	check(dataOf(back).Settings.Ultra == true, "… mais gardé pour plus tard")
	advance(1.1)
	fireAs(back, "SaveSettings", 0.5, 0.5, true, "Classic", true, true, true, true, true, "Normal")
	check(dataOf(back).Settings.Perf == true and dataOf(back).Settings.Ultra ~= true, "PERFORMANCE MODE choisi pendant la coupure : il gagne")
	summary("scénario reglages")
	return
end

section("la rangée")
check(row ~= nil and row.Parent == rows and row.LayoutOrder == 7, "copie de PerfRow dans la même liste, même LayoutOrder (rangée juste après elle)")
check(row.RowLabel.Text == "ULTRA PERFORMANCE" and row.RowHint.Text == "For weak phones, almost no effects", "titre et phrase en anglais")
check(rows.PerfRow.RowHint.Text == "Fewer particles, no blur or shadows", "la phrase de PERFORMANCE MODE ne change pas")
check(switchShown(row.Toggle) == "OFF" and switchShown(rows.PerfRow.Toggle) == "OFF", "éteints tous les deux au départ")
check(ada:GetAttribute("UltraPerfMode") == nil, "profil neuf : aucun attribut")

section("soit l'un, soit l'autre")
click(rows.PerfRow.Toggle)
check(perf() and not ultra() and Lighting.GlobalShadows == false, "PERFORMANCE MODE allumé : ombres coupées")
click(row.Toggle)
check(ultra() and not perf(), "ULTRA allumé : PERFORMANCE MODE éteint")
check(switchShown(row.Toggle) == "ON" and switchShown(rows.PerfRow.Toggle) == "OFF", "l'écran montre ULTRA ON, PERFORMANCE OFF")
check(Lighting.GlobalShadows == false, "ULTRA : ombres toujours coupées")
local data = saved()
check(data.Ultra == true and data.Perf == false, "sauvegardé : ULTRA seul")
check(data.Vfx == true and data.Shake ~= false and data.Fov ~= false and data.Flash ~= false, "sauvegardé : les autres choix du joueur intacts")
check(switchShown(rows.ShakeRow.Toggle) == "ON" and rows.VfxRow.Toggle.ToggleLabel.Text == "ON", "les autres rangées gardent leur état à l'écran")
click(rows.PerfRow.Toggle)
check(perf() and not ultra() and switchShown(row.Toggle) == "OFF" and switchShown(rows.PerfRow.Toggle) == "ON", "PERFORMANCE MODE rallumé : ULTRA éteint")
data = saved()
check(data.Perf == true and data.Ultra == false, "sauvegardé : PERFORMANCE seul")
click(rows.PerfRow.Toggle)
check(not perf() and not ultra() and Lighting.GlobalShadows == true, "les deux éteints : ombres remises")
click(row.Toggle)
click(row.Toggle)
check(not perf() and not ultra() and Lighting.GlobalShadows == true, "ULTRA allumé puis éteint : rien ne reste")
click(row.Toggle)
data = saved()
check(data.Ultra == true and data.Perf == false, "ULTRA rallumé, sauvegardé")

section("retour en jeu")
leave(ada)
local back = join("Ada", nil, 1)
advance(1.5)
check(back:GetAttribute("UltraPerfMode") == true and back:GetAttribute("PerfMode") == false, "ULTRA retrouvé à la reconnexion")

section("le serveur tient la règle")
advance(1.1)
fireAs(back, "SaveSettings", 0.5, 0.5, true, "Classic", true, true, true, true, true, "Normal", true)
data = dataOf(back).Settings
check(data.Ultra == true and data.Perf == false and back:GetAttribute("PerfMode") == false, "les deux dans le même envoi : ULTRA seul")
fireAs(back, "SaveSettings", 0.5, 0.5, true, "Classic", true, true, true, true, true, "Normal")
data = dataOf(back).Settings
check(data.Perf == true and data.Ultra == false and back:GetAttribute("UltraPerfMode") == false, "PERFORMANCE MODE envoyé sans parler d'ULTRA : ULTRA éteint")
advance(1.1)
fireAs(back, "SaveSettings", 0.5, 0.5, true, "Classic", false, true, true, true, true, "Normal", "yes")
check(dataOf(back).Settings.Perf == true, "valeur pas booléenne : envoi refusé")
fireAs(back, "SaveSettings", 0.3, 0.5, true, "Classic")
data = dataOf(back).Settings
check(data.Perf == true and data.Ultra == false and near(data.Music, 0.3), "ancien envoi à 4 valeurs : les deux réglages gardés")

section("anciens profils, profil abîmé")
leave(back)
SAVED["Player_1"].Settings = { Music = 0.4, Sfx = 1, Vfx = true, Click = "Classic", Perf = true }
back = join("Ada", nil, 1)
advance(1.5)
check(back:GetAttribute("UltraPerfMode") == nil and back:GetAttribute("PerfMode") == true, "profil sans le champ : ULTRA éteint, PERFORMANCE gardé")
leave(back)
SAVED["Player_1"].Settings = { Perf = true, Ultra = true }
back = join("Ada", nil, 1)
advance(1.5)
check(back:GetAttribute("UltraPerfMode") == true and back:GetAttribute("PerfMode") == false, "profil avec les deux : ULTRA seul")
leave(back)
SAVED["Player_1"].Settings = { Ultra = "yes" }
back = join("Ada", nil, 1)
advance(1.5)
check(back:GetAttribute("UltraPerfMode") == nil, "champ abîmé : éteint")

summary("scénario reglages")

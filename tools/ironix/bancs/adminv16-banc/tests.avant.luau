-- Parties C (coupé), A (écran de l'appareil absent), I (incomplet) : le panneau d'aujourd'hui, et la v16 pas touchée.
-- Partie W : un bouton facultatif manque dans la v16.
-- Partie R : retour d'un écran à l'autre entre deux ouvertures.
local N = PART
adminAttributes()
addPlayer(BOB)
KIND = if N == "A" then "Phone" else "Pc"
pose(if N == "A" then "UI_Admin_V16_Phone" else nil)
local pc = PLAYER_GUI:FindFirstChild("UI_Admin_V16")
if N == "I" then
	find(pc, "StopEventButton").Parent = nil
end
if N == "W" then
	find(pc, "BoxKindButton").Parent = nil
	services.RunService.IsStudio = function() -- ces avertissements ne sortent qu'en Studio
		return true
	end
end
local before = snapshot(pc)
local hudButton = hud()
startController()
click(hudButton)
local function is(label, got, want)
	check(`{N} : {label}`, got == want, `{tostring(got)} au lieu de {tostring(want)}`)
end
if N == "W" then
	-- L-1055 point 12 : l'avertissement nomme l'écran où l'élément manque.
	is("la v16 s'ouvre", pc.Enabled, true)
	for _, line in {
		"[Admin] UI_Admin_V16.BoxKindButton introuvable : sorte pas branchée",
		"[Admin] UI_Admin_V16.ForceSection.ClearButton introuvable ou pas un bouton : pas branché",
		"[Admin] UI_Admin_V16.TitleList.Template introuvable ou pas un bouton : liste vide",
		"[Admin] UI_Admin.WeaponKindButton introuvable : sorte pas branchée",
	} do
		is("avertissement au nom de l'écran", table.find(WARNS, line) ~= nil, true)
	end
elseif N ~= "R" then
	local old = PLAYER_GUI:FindFirstChild("UI_Admin")
	is("panneau d'aujourd'hui ouvert", old.Enabled, true)
	is("v16 fermée", pc.Enabled, false)
	is("v16 pas touchée", snapshot(pc) == before, true)
	is("avertissement seulement si l'écran est incomplet", table.concat(WARNS, " | "), if N == "I" then "[Admin] UI_Admin_V16 incomplet, panneau d'avant : AdminAbuseSection.StopEventButton" else "")
	click(copies(find(old, "EventList"))[2])
	is("un appui lance l'événement, comme avant", last(SENT), "StartEvent|nil|nil|Van|nil")
	find(old, "AnnounceBox").Text = "Hi"
	click(find(old, "SendAllButton"))
	is("annonce sans confirmation, comme avant", #ANNOUNCES, 1)
	click(find(old, "CloseButton"))
	is("fermé", old.Enabled, false)
else
	local names = { "UI_Admin", "UI_Admin_V16", "UI_Admin_V16_Phone" }
	local function opened()
		local out = {}
		for _, name in names do
			if PLAYER_GUI:FindFirstChild(name).Enabled then
				table.insert(out, name)
			end
		end
		return table.concat(out, ",")
	end
	is("ordinateur", opened(), "UI_Admin_V16")
	click(hudButton)
	KIND = "Phone"
	click(hudButton)
	is("devenu téléphone", opened(), "UI_Admin_V16_Phone")
	click(hudButton)
	KIND = "Tablet"
	click(hudButton)
	is("tablette : l'écran d'ordinateur", opened(), "UI_Admin_V16")
	is("copie neuve : pas de liste en double", #copies(find(PLAYER_GUI, "UI_Admin_V16.EventList")), 17)
	click(hudButton)
	req(ConfigF.Features).AdminV16Dev = false
	click(hudButton)
	is("coupé entre deux ouvertures", opened(), "UI_Admin")
	is("ancien panneau neuf : pas de liste en double", #copies(find(PLAYER_GUI, "UI_Admin.EventList")), 8)
	click(find(PLAYER_GUI, "UI_Admin.ZoneList.Entry_2"))
	is("l'ancien marche", last(SENT), "Teleport|nil|1|nil|nil")
	click(hudButton)
	req(ConfigF.Features).AdminV16Dev = true
	-- Réapparition : tous les écrans recréés
	for _, name in names do
		PLAYER_GUI:FindFirstChild(name):Destroy()
	end
	for _, name in names do
		STARTER:FindFirstChild(name):Clone().Parent = PLAYER_GUI
	end
	is("réapparu : tout est fermé", opened(), "")
	click(hudButton)
	is("réapparu : la v16 se rouvre", opened(), "UI_Admin_V16")
end
print(`banc adminv16 {N} : {CHECKS()}`)

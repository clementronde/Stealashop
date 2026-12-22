--!nonstrict
-- hud_v2_pose_2026-12-22.luau (agent UI) : places du HUD validées par Clément le 22/12 (« la HUD est nice »).
-- DEV ou LAB, en Edit, rejouable (les nouvelles valeurs sont calculées depuis la sauvegarde, rien ne se cumule).
-- DRY_RUN = true : lit et dit ce qu'il changerait. REVERT = true : remet les valeurs d'avant.
-- À poser AVEC le code de Cantin (voir TEXTE_POUR_CANTIN.txt) : sans lui, des éléments se couvrent sur téléphone.
-- Le panneau « ZONE 2 / SPEED REQUIRED » n'est pas ici : Clément doit choisir son nouveau dessin.
-- Aucun nom, couleur ni script touché. Sauvegarde : ServerStorage/MapBackups/2026-12-22_UI_hud_v2.
local DRY_RUN = true
local REVERT = false

local StarterGui = game:GetService("StarterGui")
local ServerStorage = game:GetService("ServerStorage")
local ChangeHistoryService = game:GetService("ChangeHistoryService")
assert(game.PlaceId == 131580149465482 or game.PlaceId == 97573431489081, "DEV ou LAB seulement.")

local AD = if StarterGui:FindFirstChild("UI_TreadmillAd") then "UI_TreadmillAd" else "UI_TreadmillAd_F2R"
local BACKUP = "2026-12-22_UI_hud_v2"
local F = 0.83 -- les deux offres au-dessus de Display

local backups = ServerStorage:FindFirstChild("MapBackups")
local store = backups and backups:FindFirstChild(BACKUP)
local done, missing = 0, {}

local function find(screen, path)
	local node = StarterGui:FindFirstChild(screen)
	for part in path:gmatch("[^.]+") do
		node = node and node:FindFirstChild(part)
	end
	if not node then
		table.insert(missing, screen .. "." .. path)
	end
	return node
end

-- valeur d'avant la pose (celle de la sauvegarde si elle existe, sinon l'actuelle, gardée au passage)
local function saved(o, id, key)
	local attr = key:gsub("@", "attr_")
	local keep = store and store:FindFirstChild(id)
	if keep and keep:GetAttribute(attr) ~= nil then
		local value = keep:GetAttribute(attr)
		return if value == "__nil" then nil else value
	end
	local now
	if key:sub(1, 1) == "@" then
		now = o:GetAttribute(key:sub(2))
	else
		now = (o :: any)[key]
	end
	if not DRY_RUN then
		if not backups then
			backups = Instance.new("Folder")
			backups.Name = "MapBackups"
			backups.Parent = ServerStorage
		end
		if not store then
			store = Instance.new("Folder")
			store.Name = BACKUP
			store.Parent = backups
		end
		if not keep then
			keep = Instance.new("Configuration")
			keep.Name = id
			keep.Parent = store
		end
		-- les énumérations et les nil sont gardés en texte
		keep:SetAttribute(attr, if now == nil then "__nil" elseif typeof(now) == "EnumItem" then now.Name else now)
	end
	return now
end

local ENUMS = { HorizontalAlignment = Enum.HorizontalAlignment }
local function write(o, key, value)
	if key:sub(1, 1) == "@" then
		o:SetAttribute(key:sub(2), value)
	else
		if ENUMS[key] and type(value) == "string" then
			value = ENUMS[key][value]
		end
		(o :: any)[key] = value
	end
end

-- props : valeur fixe, ou fonction(valeur d'avant) -> nouvelle valeur
local function set(o, id, props)
	if not o then
		return
	end
	for key, value in props do
		local before = saved(o, id, key)
		if REVERT then
			value = before
		elseif type(value) == "function" then
			value = value(before)
		end
		print(`{if DRY_RUN then "[essai] " else ""}{id} {key} -> {tostring(value)}`)
		if not DRY_RUN then
			write(o, key, value)
		end
		done += 1
	end
end

local recording = if DRY_RUN then nil else ChangeHistoryService:TryBeginRecording("HUD v2")
local function change(screen, path, props)
	set(find(screen, path), screen .. "__" .. path:gsub("%.", "_"), props)
end

-- cadeau, invitation, réglages : en haut à droite (le code ne les recale plus à gauche)
change("UI_HUD", "TopLeftRow", {
	["@FollowTopbarInset"] = false,
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -8, 0, -51),
})
local row = find("UI_HUD", "TopLeftRow")
set(row and row:FindFirstChildOfClass("UIListLayout"), "UI_HUD__TopLeftRow_list", { HorizontalAlignment = "Right" })

-- Display descend sur téléphone (place égale sur tablette), x2 Speed juste au-dessus
change("UI_HUD", "RightRailTouch.DisplayedButton", { Position = UDim2.new(1, 0, 0.214, 117) })
for _, name in { "SpeedBoostButton", "SleepButton" } do
	change("UI_HUD", "RightRailTouch." .. name, { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 10, 0.0667, 115) })
	change("UI_HUD", "RightRail." .. name, { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 20, 0.3454, -16) })
	-- dessin réduit, zone de toucher inchangée (142 × 44 au doigt)
	for _, rail in { "RightRailTouch", "RightRail" } do
		local button = find("UI_HUD", rail .. "." .. name)
		if button then
			for _, child in button:GetChildren() do
				if child:IsA("GuiObject") then
					local g = if child.Name == "Price" then F * 1.1 else F
					set(child, `UI_HUD__{rail}_{name}_{child.Name}`, {
						Position = function(p)
							return UDim2.new(0.5 + (p.X.Scale - 0.5) * F, p.X.Offset * F, 0.5 + (p.Y.Scale - 0.5) * F, p.Y.Offset * F)
						end,
						Size = function(z)
							return UDim2.new(z.X.Scale * g, z.X.Offset * g, z.Y.Scale * g, z.Y.Offset * g)
						end,
					})
				end
			end
		end
	end
end

-- carte de pub x2 Speed : réduite, au-dessus de x2 Speed
change(AD, "F2R_RailAnchor.AdCard", {
	Position = UDim2.new(1, 0, 0.9, -133), -- téléphone et tablette : 6 à 16 px au-dessus de x2 Speed (calculé)
	["@PcPosition"] = UDim2.new(1, -59, 0.320735991, -106),
})
change(AD, "F2R_RailAnchor.AdCard.Duration", { Text = "30 SEC", TextScaled = false, TextSize = 14 })
change(AD, "F2R_RailAnchor.AdCard.CloseButton", {
	Size = function(z) -- la croix garde ses 44 px dans la carte réduite
		return UDim2.new(z.X.Scale / F, z.X.Offset / F, z.Y.Scale / F, z.Y.Offset / F)
	end,
})
local card = find(AD, "F2R_RailAnchor.AdCard")
if card then
	local scale = card:FindFirstChild("PhoneShrink")
	if REVERT then
		if scale and not DRY_RUN then
			scale:Destroy()
		end
	elseif not DRY_RUN then
		if not scale then
			scale = Instance.new("UIScale")
			scale.Name = "PhoneShrink"
			scale.Parent = card
		end
		scale.Scale = F
	end
	print(`{if DRY_RUN then "[essai] " else ""}UIScale PhoneShrink {if REVERT then "retiré" else F} sur AdCard`)
end

-- barre d'objets : en bas, au centre exact
change("UI_Hotbar", "Bar", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -2) })
-- DROP au-dessus de la barre (PC) ; au doigt, le code lit PhonePosition
change("UI_HUD", "DropButton", {
	Position = UDim2.new(0.5, 0, 1, -113),
	["@PhonePosition"] = UDim2.new(0.5, 40, 0.934, -35),
})
-- force, vitesse, argent : à droite du joystick (lu par le code)
change("UI_HUD", "BottomLeft", { ["@PhonePosition"] = UDim2.new(0.2, -20, 1, -31) })
-- « Night in » : tout en bas à droite
change("UI_HUD", "NightCountdown", {
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -8, 1, -4),
	["@PhonePosition"] = UDim2.new(1, -8, 1, -4), -- lu au doigt ; petit téléphone : voir TEXTE_POUR_CANTIN
	["@PhoneAnchorPoint"] = Vector2.new(1, 1),
})

if recording then
	ChangeHistoryService:FinishRecording(recording, Enum.FinishRecordingOperation.Commit)
end
for _, name in missing do
	warn("introuvable : " .. name)
end
return `{if DRY_RUN then "ESSAI, rien écrit" else "écrit"} : {done} valeurs, {#missing} introuvables`

-- son_tapis_train_gain_tic.luau : le tic court remplace le blip de flipper de Train_Gain (tapis de course).
-- Clément, 10/12 : « un enfer sur Terre » pour le son actuel ; tic n° 1 de l'écoute _ECOUTE_TicTapis,
-- Roblox_UI_Small_Click (15675032796), déjà choisi le 28/11. Le nom de l'objet ne change pas.
-- La façon de le jouer (une voix, MinGap 0,3, PitchJitter 0) est du côté du code (liaison).
-- En Edit seulement, dans le DEV ou le LAB. DRY_RUN = true : il lit et décrit, sans rien changer.
-- Rejouable. L'ancienne valeur est gardée dans les attributs SoundId_Orig et Volume_Orig.
-- ROLLBACK = true remet l'ancienne valeur.

local DRY_RUN = true
local ROLLBACK = false

local NEW_ID = "rbxassetid://15675032796"
local NEW_VOLUME = 1.7 -- volume entendu 1,0 ÷ VolumeScale 0,6 du code

local RunService = game:GetService("RunService")
assert(not RunService:IsRunning(), "À lancer en Edit, pas en Play")
local placeId = game.PlaceId
assert(placeId == 131580149465482 or placeId == 97573431489081, "DEV ou LAB seulement")

local sounds = game:GetService("ReplicatedStorage"):FindFirstChild("Assets")
sounds = sounds and sounds:FindFirstChild("Sounds")
local folder = sounds and sounds:FindFirstChild("Training")
local s = folder and folder:FindFirstChild("Train_Gain")
if not (s and s:IsA("Sound")) then
	print("! Assets/Sounds/Training/Train_Gain introuvable : rien n'est fait")
	return
end

print(`Train_Gain : SoundId {s.SoundId}, Volume {s.Volume}`)
if ROLLBACK then
	local id, vol = s:GetAttribute("SoundId_Orig"), s:GetAttribute("Volume_Orig")
	if not id then
		print("! pas de SoundId_Orig : rien à remettre")
		return
	end
	print(`  remis : {id}, Volume {vol}{DRY_RUN and " (à blanc)" or ""}`)
	if not DRY_RUN then
		s.SoundId = id
		s.Volume = vol
	end
	return
end

if s.SoundId == NEW_ID and math.abs(s.Volume - NEW_VOLUME) < 1e-3 then
	print("  déjà à jour : rien à faire")
	return
end
print(`  devient : {NEW_ID}, Volume {NEW_VOLUME}{DRY_RUN and " (à blanc)" or ""}`)
if not DRY_RUN then
	if s:GetAttribute("SoundId_Orig") == nil then
		s:SetAttribute("SoundId_Orig", s.SoundId)
		s:SetAttribute("Volume_Orig", s.Volume)
	end
	s.SoundId = NEW_ID
	s.Volume = NEW_VOLUME
end

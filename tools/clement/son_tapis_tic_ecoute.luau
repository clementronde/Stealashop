-- Tic du tapis de course (Clément, 10/12 : le son actuel est « un enfer sur Terre » ; « un tic pour le tapis »).
-- À lancer dans le LAB, en Edit, avec le jeton LAB. Pose Workspace/_ECOUTE_TicTapis : le son actuel en « 0 » et 3 candidats.
-- Chaque son rejoue tout seul toutes les 0,3 s tant que Playing est coché : c'est la cadence proposée pour le tapis
-- (MinGap 0,3 au lieu de 0,25). Le volume posé = volume entendu en jeu (volume de l'objet × VolumeScale 0,6 du code).
-- Pistes de ChatGPT (6.2 Astra, 10/12) : bouton mat, touche de clavier amortie, petit tap de bois feutré ; 10 à 25 ms,
-- bas-médium, une seule frappe sans relâchement. Mesures en muet dans le LAB (10/12) en commentaire.
-- Aucun script, rien d'autre de touché. Relancer remplace seulement ce dossier.
--
-- Mode d'emploi (barre de commande du LAB) : coller le script, puis _G.TIC_TAPIS_ECOUTE()

local CADENCE = 0.3

-- { nom, id, volume entendu, début de la région }
local SONS = {
	{ "0_actuel_TrainGain", 16480579431, 0.21, 0 }, -- Roblox_Pinball_8Bit_Blip_05 : 0,9 s audible, 2,8 kHz ; 0,35 × 0,6 en jeu
	{ "1_PetitClicRoblox", 15675032796, 1.0, 0 }, -- Roblox_UI_Small_Click : environ 10 ms, très doux ; le tic choisi le 28/11
	{ "2_ToucheDeClavier", 9116158526, 1.5, 0.08 }, -- ProSoundEffects Keyboard Typing 4 : une frappe isolée, très courte, 3,4 kHz
	{ "3_TapFeutre", 9114072214, 0.17, 0.02 }, -- ProSoundEffects, dé sur une table de jeu en feutre : 80 ms, 1,5 kHz, mat
}


_G.TIC_TAPIS_ECOUTE = function()
	local old = workspace:FindFirstChild("_ECOUTE_TicTapis")
	if old then
		old:Destroy()
	end
	local root = Instance.new("Folder")
	root.Name = "_ECOUTE_TicTapis"
	for _, d in SONS do
		local s = Instance.new("Sound")
		s.Name = d[1]
		s.SoundId = "rbxassetid://" .. tostring(d[2])
		s.Volume = d[3]
		s.PlaybackSpeed = 1
		s.Looped = true
		s.PlaybackRegionsEnabled = true
		s.PlaybackRegion = NumberRange.new(d[4], d[4] + CADENCE)
		s.LoopRegion = NumberRange.new(d[4], d[4] + CADENCE)
		s.Parent = root
	end
	root.Parent = workspace
	local text = "_ECOUTE_TicTapis posé : " .. #SONS .. " Sound (0 = actuel)"
	print(text)
	return text
end

print("Tic du tapis chargé : _G.TIC_TAPIS_ECOUTE() pour poser Workspace/_ECOUTE_TicTapis.")

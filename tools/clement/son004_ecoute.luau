-- SON-004 : séance d'écoute n° 2 (sons refusés ou non compris le 10/12), à lancer dans le DEV, en Edit, sans Play,
-- par l'exécutant Studio (jeton DEV). Pose Workspace/_ECOUTE_Son004 : un dossier par moment du jeu, 3 Sound numérotés.
-- Aucun script, rien d'autre de touché. Les autres dossiers _ECOUTE_* ne bougent pas.
--
-- Mode d'emploi (barre de commande du DEV) : coller le script, puis _G.SON004_ECOUTE()
-- Relancer remplace _ECOUTE_Son004 (et seulement lui).
--
-- Sons : bibliothèque Roblox sous licence (comptes Roblox et ProSoundEffects), cherchés par mots-clés du son iconique
-- et mesurés en muet dans le DEV le 10/12 (v2072). Les volumes égalisent le niveau des candidats d'un même moment,
-- pour que Clément compare les sons et pas leur force. « rejoue » = le son repart tout seul en boucle tant que
-- Playing est coché, pour entendre le rythme du jeu.

-- { nom du Sound, id, volume, région (début, fin) ou nil, mode } ; mode : nil, "boucle" (Looped) ou un nombre
-- (rejoue toutes les N secondes).
local MOMENTS = {
	{ "01_Alarme_quand_tu_casses_la_vitrine", {
		{ "1_BipsRapidesAlarme", 9125556485, 0.8, nil, "boucle" },
		{ "2_SireneElectronique", 9119661877, 1.5, nil, "boucle" },
		{ "3_AlarmeBips8", 9113084401, 1.2, nil, "boucle" },
	} },
	{ "02_Eclair_quand_tu_cliques_une_bulle", {
		{ "1_SouffleQuiEnfle", 9120708843, 0.6, nil, nil },
		{ "2_SouffleCourt", 9120708588, 0.6, nil, nil },
		{ "3_DechargeElectrique", 9114277757, 0.6, nil, nil },
	} },
	{ "03_Ding_un_autre_joueur_ramene_un_objet", {
		{ "1_DingRoblox", 17208361335, 0.5, nil, nil },
		{ "2_DingAscenseur4", 9114302200, 0.8, { 0.15, 1.3 }, nil },
		{ "3_DingAscenseur11", 9114302479, 0.8, { 0.15, 1.3 }, nil },
	} },
	{ "04_Un_vigile_te_repere", {
		{ "1_SiffletCourt", 9125776367, 0.8, nil, nil },
		{ "2_SiffletPolice", 9117815224, 0.4, { 0.24, 1.0 }, nil },
		{ "3_Buzzer", 9113085764, 0.8, nil, nil },
	} },
	{ "05_Trappe_qui_s_ouvre_sous_tes_pieds", {
		{ "1_TrappeMetal2", 9116642648, 0.7, nil, nil },
		{ "2_TrappeMetal10", 9116643292, 0.6, nil, nil },
		{ "3_LevierQuiClaque", 9125626484, 1.2, { 0.2, 1.4 }, nil },
	} },
	{ "06_Ton_perso_se_met_en_position_avant_le_gros_coup", {
		{ "1_PiedQuiTape", 9125565386, 0.8, { 0.019, 0.331 }, nil },
		{ "2_CorpsQuiSeCale", 9113477342, 0.8, { 0.021, 0.614 }, nil },
		{ "3_CoupDeTalon", 9114523629, 0.8, { 0.019, 0.108 }, nil },
	} },
	{ "07_Grondement_pendant_que_tu_charges_le_coup", {
		{ "1_GrondementSourd", 9113200194, 0.5, { 0, 6 }, "boucle" },
		{ "2_TonnerreEtRugissement", 9126100301, 0.5, { 0, 4.518 }, "boucle" },
		{ "3_SouffleDeLion", 9116300501, 0.5, { 0, 6 }, "boucle" },
	} },
	{ "08_Bip_de_chaque_lettre_d_une_bulle_de_texte", {
		{ "1_ClicRobloxClair", 15675059323, 0.25, { 0, 0.08 }, 0.08 },
		{ "2_ClicFlipperDoux", 16480568148, 0.13, { 0.02, 0.1 }, 0.08 },
		{ "3_ToucheMachineAEcrire", 9120300134, 0.15, { 0.05, 0.13 }, 0.08 },
	} },
	{ "09_Tu_entres_dans_un_magasin", {
		{ "1_ClocheEntreeMagasin3", 9119643158, 1.5, { 0, 2.1 }, nil },
		{ "2_ClocheEntreeMagasin4", 9119642861, 5, { 0, 1.5 }, nil },
		{ "3_ClocheBoutiqueGrave", 9125934750, 1.0, { 0.3, 3.9 }, nil },
	} },
	{ "10_Tu_ressors_du_magasin", {
		{ "1_MemeClocheQuEntree", 9119643158, 1.2, { 0, 2.1 }, nil },
		{ "2_ClocheEntreeMagasin1", 9119642644, 5, { 0, 2.8 }, nil },
		-- 3 = rien : on ne pose pas de son
	} },
	{ "11_Tic_quand_tu_cours_sur_le_tapis", {
		{ "1_PetitClicRoblox", 15675032796, 1.5, { 0, 0.3 }, 0.3 },
		{ "2_ClicRobloxClair", 15675059323, 0.25, { 0, 0.3 }, 0.3 },
		{ "3_ToucheDeClavier", 9116158538, 3, { 0, 0.3 }, 0.3 },
	} },
	{ "12_Tu_arrives_dans_ta_boutique_avec_l_objet_vole", {
		{ "1_CaisseKaching", 9113728756, 0.8, nil, nil },
		{ "2_PoseEtouffee", 9120880067, 4, nil, nil },
		{ "3_SuccesRobloxDoux", 17208372272, 0.7, nil, nil },
	} },
	{ "13_Le_vigile_t_attrape", {
		{ "1_BonkDessinAnime", 9125746227, 0.5, { 0.15, 0.6 }, nil },
		{ "2_LongCoupDeSifflet", 9125775930, 1.2, nil, nil },
		{ "3_Plaquage", 9119331874, 0.6, nil, nil },
	} },
}

_G.SON004_ECOUTE = function()
	local old = workspace:FindFirstChild("_ECOUTE_Son004")
	if old then
		old:Destroy()
	end
	local root = Instance.new("Folder")
	root.Name = "_ECOUTE_Son004"
	local n = 0
	for _, m in MOMENTS do
		local f = Instance.new("Folder")
		f.Name = m[1]
		f.Parent = root
		for _, d in m[2] do
			local name, id, vol, region, mode = d[1], d[2], d[3], d[4], d[5]
			local s = Instance.new("Sound")
			s.Name = name
			s.SoundId = "rbxassetid://" .. tostring(id)
			s.Volume = vol
			s.PlaybackSpeed = 1
			if type(mode) == "number" then
				-- rejoue toutes les « mode » secondes tant que Playing est coché
				local a = region and region[1] or 0
				s.Looped = true
				s.PlaybackRegionsEnabled = true
				s.PlaybackRegion = NumberRange.new(a, a + mode)
				s.LoopRegion = NumberRange.new(a, a + mode)
			else
				s.Looped = mode == "boucle"
				if region then
					s.PlaybackRegionsEnabled = true
					s.PlaybackRegion = NumberRange.new(region[1], region[2])
				end
			end
			s.Parent = f
			n += 1
		end
	end
	root.Parent = workspace
	local text = "_ECOUTE_Son004 posé : " .. #MOMENTS .. " moments, " .. n .. " Sound"
	print(text)
	return text
end

print("SON-004 écoute chargé : _G.SON004_ECOUTE() pour poser Workspace/_ECOUTE_Son004.")

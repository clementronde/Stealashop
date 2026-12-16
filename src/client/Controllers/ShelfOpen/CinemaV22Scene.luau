--!strict
-- ShelfOpen/CinemaV22Scene (client, L-912 ; décision de Cantin du 15/12 : « copie conforme » ; Features.UnboxCinemaV22 /
-- UnboxCinemaV22Dev) : adaptateur mince entre RevealController et ShelfOpen/CinemaV22, la démo v22b de Clément reprise
-- telle quelle (tools/clement/colis_ouverture_v22_demo.luau). Module d'aide (sous-dossier : le Loader ne le démarre pas).
-- Rien n'est décidé ici : objet, rareté, poids, mutation, luck (base et après chaque réussite du crochetage) et « 1 IN »
-- viennent du serveur (RevealStarted, son plan, RevealPick) ; ce module ne fait que les ranger dans les options du film.
--
-- Choix du film (la démo n'en a que trois, tournés sur trois tirages) : selon le nombre de lignes du poids (paliers de
-- Config/Weight.Tiers franchis + le poids final, la règle de la démo) et la mutation d'effet :
--   Commun  sans mutation d'effet, 2 lignes au plus ;
--   Or      mutation d'effet, ou 3 à 5 lignes ;
--   Grosse  6 à 11 lignes.
-- Impossible (nil, l'ouverture d'aujourd'hui) : plus de 11 lignes (au-delà de 5 000 kg), objet hors de l'index de sa zone
-- (hors tirage, exclusif, sans modèle ou sans cote), colis sans modèle BOX_<Rareté> ou sans largeur mesurée par la démo.
-- Taps : une réussite du crochetage par coup fort de la démo (trois) ; avec quatre réussites, le troisième coup porte les
-- deux dernières (la LUCK arrive sur la luck du tirage).
-- Lot A du chantier de fidélité (16/12) :
--   F-002 (Features.CinemaV22AisleFix / CinemaV22AisleFixDev, lu à chaque ouverture) : options.degager (bloc ADAPT de la
--     démo à la place de son « Obstacle dans l'allée ») cache en local, par Reveal/HideShelves (sa règle « meuble » : sol,
--     murs et plafond jamais), ce qui coupe la vue entre la caméra du film et la scène, dans le magasin de l'ouverture ;
--     rendu après le film (fondu de sortie de HideShelves). Coupé : l'assert de la démo, comme avant ;
--   F-011 (Features.RevealHostFix1612 / RevealHostFix1612Dev) : options.hote, le film ne rend que le champ de vision en
--     fin de film ; RevealController rend la place, le type et le sujet de la caméra dans la même image ;
--   F-007 et F-004 (Features.UnboxV22Answers1612 / UnboxV22Answers1612Dev, réponses de Clément du 16/12, L-922 réponse 3) :
--     options.adapte ; le colis du film est le modèle de la zone du colis du rayon (Shared/BoxModel.Pick, attribut
--     BoxModelZone ; repli BOX_<Rareté>), à la largeur visée de sa rareté ; le flash blanc et le son de la mutation ne se
--     jouent que si le serveur a tiré une mutation d'effet. Coupé : BOX_<Rareté>, flash et son de la mutation du film ;
--   F-010 (Features.CinemaV22PlayerSettings / CinemaV22PlayerSettingsDev) : options.volume, le réglage SOUND EFFECTS du
--     joueur (attribut SfxVolume du Player, Config/Settings.SfxAttribute, de 0 à 1) sur le bus final du film (le film joue
--     par l'Audio API, hors du groupe SFX). Coupé : volume 1, comme avant. Version réduite (« Réduire les mouvements ») :
--     à définir par Clément.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Items = require(Config:WaitForChild("Items")) :: any
local Weight = require(Config:WaitForChild("Weight")) :: any
local UnboxPlan = require(Shared:WaitForChild("UnboxPlan")) :: any
local ItemOdds = require(Shared:WaitForChild("ItemOdds")) :: any
local BoxModel = require(Shared:WaitForChild("BoxModel")) :: any
local Film = require(script.Parent:WaitForChild("CinemaV22")) :: any
-- F-002 : Reveal/HideShelves (module voisin) ; absent (arbre d'un banc) : nil, l'assert de la démo.
local HideShelves: any = (function(): any
	local folder = script.Parent.Parent:FindFirstChild("Reveal")
	local module = if folder then folder:FindFirstChild("HideShelves") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

local CinemaV22Scene = {}

-- Plafond client d'une scène (s) : le plus long film (Grosse, 24,6 s) et l'attente des sons, avec de la marge.
CinemaV22Scene.MaxSeconds = 60

-- Lignes du poids que chaque film sait poser (tables `dates` de la démo : Commun 2, Or 5, Grosse 11).
CinemaV22Scene.Lines = { Commun = 2, Or = 5, Grosse = 11 }

local switch: (() -> boolean)? = nil
function CinemaV22Scene.Enabled(): boolean
	if switch == nil then
		local ok, fn = pcall(function(): () -> boolean
			local features = require(Config:WaitForChild("Features")) :: any
			local ids = Config:FindFirstChild("ProductIds")
			local isDev = false
			if ids ~= nil and ids:IsA("ModuleScript") then
				local okIds, result = pcall(require, ids :: any)
				isDev = okIds and type(result) == "table" and (result :: any).IsDev == true
			end
			return function(): boolean
				return features.UnboxCinemaV22 == true or (features.UnboxCinemaV22Dev == true and isDev)
			end
		end)
		switch = if ok then fn else function(): boolean
			return false
		end
	end
	return (switch :: () -> boolean)()
end

-- Lot A : interrupteur `name` (ou `name`Dev dans le jeu DEV, Config/ProductIds.IsDev), lu maintenant.
local function featureOn(name: string): boolean
	local ok, on = pcall(function(): boolean
		local features = require(Config:WaitForChild("Features")) :: any
		if features[name] == true then
			return true
		end
		if features[name .. "Dev"] ~= true then
			return false
		end
		local ids = Config:FindFirstChild("ProductIds")
		return ids ~= nil and ids:IsA("ModuleScript") and (require(ids :: any) :: any).IsDev == true
	end)
	return ok and on == true
end
CinemaV22Scene.FeatureOn = featureOn

-- F-010 : réglage SOUND EFFECTS du joueur (attribut du Player, de 0 à 1) ; absent ou illisible : 1.
local function sfxVolume(): number
	local ok, value = pcall(function(): any
		local settings = require(Config:WaitForChild("Settings")) :: any
		local player = game:GetService("Players").LocalPlayer
		return player:GetAttribute(settings.SfxAttribute)
	end)
	if ok and type(value) == "number" and value == value then
		return math.clamp(value, 0, 1)
	end
	return 1
end

-- Lignes du poids de la démo pour `kg` (ses paliers franchis, puis le poids final).
function CinemaV22Scene.LinesFor(kg: number): number
	local n = 1
	for _, tier in Weight.Tiers do
		if tier.Min > Weight.Min and tier.Min < kg then
			n += 1
		end
	end
	return n
end

export type Input = {
	ItemId: string,
	Weight: number,
	Effect: string?, -- mutation d'effet de RevealStarted (nil : aucune)
	Plan: any, -- UnboxPlan.parse du plan du serveur
	Lucks: { [number]: number }?, -- RevealPick : vraie luck après 0, 1, 2… réussites (nil : pas de crochetage)
	Scale: any, -- UnboxPlan.scaleOf (échelle d'affichage de la zone), nil : vraies valeurs
	Base: CFrame, -- pied du colis au sol de l'allée, LookVector vers l'allée (côté caméra)
	Store: Instance?, -- F-002 : le NPCStore de l'ouverture (meubles cachés seulement dedans) ; nil : l'assert de la démo
	Exclude: { Instance }?, -- F-002 : jamais cachés par le film (colis du rayon, perso)
	ShelfBox: Instance?, -- F-007 : le colis du rayon (attribut BoxModelZone : modèle de sa zone)
}

-- Options du film pour ce résultat, ou nil et la raison (l'ouverture d'aujourd'hui).
function CinemaV22Scene.Options(input: Input): (any?, string?)
	local plan = input.Plan
	if type(plan) ~= "table" or type(plan.Steps) ~= "table" or plan.Steps[1] == nil then
		return nil, "plan illisible"
	end
	local item = Items.ById[input.ItemId]
	if item == nil then
		return nil, "objet inconnu"
	end
	-- L'index de la démo : objets de la zone, en tirage, avec un modèle et une cote ; le gagnant doit y être.
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local models = if assets then assets:FindFirstChild("Items") else nil
	local boxes = if assets then assets:FindFirstChild("Boxes") else nil
	if not (item.DrawWeight > 0 and not item.Exclusive and not item.OutOfDraw and not item.TutorialOnly) then
		return nil, "objet hors tirage"
	end
	if models == nil or models:FindFirstChild(item.Asset, true) == nil or ItemOdds.OneIn(item.Id, {}) == nil then
		return nil, "objet sans modèle ou sans cote"
	end
	local boite: string = plan.Steps[1].Rarity
	local box = if boxes then boxes:FindFirstChild("BOX_" .. boite) else nil
	if Film.Largeurs[boite] == nil or box == nil or box:FindFirstChild("Body") == nil or box:FindFirstChild("Lid") == nil then
		return nil, "colis sans modèle"
	end
	-- F-007 : modèle de la zone du colis du rayon (même contrat : Body et Lid), sinon BOX_<Rareté>.
	local adapte = featureOn("UnboxV22Answers1612")
	local modele: Instance? = nil
	if adapte and boxes ~= nil and input.ShelfBox ~= nil then
		local shelf = input.ShelfBox :: Instance
		local okPick, picked = pcall(function(): Instance?
			local found: any = BoxModel.Pick(boxes, shelf:GetAttribute(BoxModel.ZoneAttribute), boite)
			if typeof(found) ~= "Instance" then
				return nil
			end
			local model = found :: Instance
			return if model:FindFirstChild("Body") ~= nil and model:FindFirstChild("Lid") ~= nil then model else nil
		end)
		if okPick then
			modele = picked
		end
	end
	local effet = if type(input.Effect) == "string" and input.Effect ~= "" then input.Effect else nil
	local lines = CinemaV22Scene.LinesFor(input.Weight)
	local rarete = if lines > CinemaV22Scene.Lines.Or then "Grosse" elseif effet ~= nil or lines > CinemaV22Scene.Lines.Commun then "Or" else "Commun"
	if lines > CinemaV22Scene.Lines[rarete] then
		return nil, "poids hors des films"
	end
	local scale = input.Scale
	local function shown(value: number): number
		return UnboxPlan.pickLuckShown(value, scale)
	end
	local lucks = input.Lucks or {}
	local hits = 0
	while lucks[hits + 1] ~= nil do
		hits += 1
	end
	local final: number = plan.Luck or lucks[hits] or 1
	local forts = #Film.Plans[rarete].forts
	local played = math.min(hits, forts)
	local taps, after = {}, {}
	for i = 1, played do
		taps[i] = "PERFECT"
		after[i] = shown(if i == played then final else lucks[i])
	end
	local zone = if scale then scale.Zone else item.Zone
	-- F-002 : meubles qui coupent la vue, cachés pour cette lecture seulement (session de Reveal/HideShelves), rendus par
	-- options.liberer (CinemaV22Scene.Start, après le film).
	local degager, liberer = nil, nil
	local store = input.Store
	if store ~= nil and HideShelves ~= nil and featureOn("CinemaV22AisleFix") then
		local session: any = nil
		degager = function(from: Vector3, targets: { Vector3 })
			if session == nil then
				local foot = input.Base.Position
				session = HideShelves.New({ store = store, floorY = foot.Y, keep = { foot }, exclude = input.Exclude or {} })
			end
			if session ~= nil then
				HideShelves.Claim(session, from, targets)
			end
		end
		liberer = function()
			if session ~= nil then
				pcall(HideShelves.Release, session)
			end
		end
	end
	return {
		rarete = rarete,
		boite = boite,
		zone = item.Zone,
		objet = item.Id,
		poids = input.Weight,
		effet = effet,
		cote = plan.Odds,
		depart = shown(if played > 0 then (lucks[0] or final) else final),
		taps = taps,
		apresTap = after,
		vue1in = function(value: number): number
			return UnboxPlan.itemOddsShown(zone, value, scale)
		end,
		base = input.Base,
		degager = degager, -- F-002 (nil : l'assert de la démo)
		liberer = liberer,
		hote = featureOn("RevealHostFix1612"), -- F-011
		adapte = adapte, -- F-004 : flash et son de la mutation seulement avec une mutation d'effet
		modele = modele, -- F-007 (nil : BOX_<Rareté>)
		volume = if featureOn("CinemaV22PlayerSettings") then sfxVolume() else nil, -- F-010 (nil : 1)
	}, nil
end

-- Une lecture (une ouverture) : ses options seules, jamais celles d'une autre. Deux lectures ne jouent jamais en même temps :
-- la suivante attend que la précédente ait rendu la main (arrêtée par RevealController.finish, elle se retire à l'image
-- suivante).
export type State = { fini: boolean, erreur: string?, arrete: boolean, joue: boolean }
local current: State? = nil

-- Lance le film dans son propre fil ; State.fini passe à true quand il rend la main (fini, arrêté ou en erreur).
function CinemaV22Scene.Start(options: any): State
	local state: State = { fini = false, erreur = nil, arrete = false, joue = false }
	local previous = current
	current = state
	task.spawn(function()
		local before = previous
		if before then
			while not before.fini do
				task.wait()
			end
		end
		if not state.arrete then
			state.joue = true
			local ok, err = pcall(Film.Jouer, options)
			if not ok then
				state.erreur = tostring(err)
				warn(`[CinemaV22] film arrêté : {state.erreur}`)
			end
		end
		if type(options.liberer) == "function" then
			pcall(options.liberer) -- F-002 : meubles rendus
		end
		state.fini = true
	end)
	return state
end

-- Arrête cette lecture (idempotent) : pas encore partie, elle ne part jamais ; en cours, le film se retire à l'image
-- suivante (sons en fondu, écran, colis et objets).
function CinemaV22Scene.Stop(state: State)
	if state.fini or state.arrete then
		return
	end
	state.arrete = true
	if state.joue then
		Film.Arreter()
	end
end

-- Comparaison démo / jeu (L-912, Cantin 15/12) : rejoue en DEV, en Play, un des trois films de la démo (« Commun », « Or »
-- ou « Grosse ») avec ses données à elle (supérette de la zone 1, colis Commun, taps PERFECT / GOOD / PERFECT, tirages de
-- tournage), pour le filmer et le comparer à ses films. Se placer dans la supérette, puis dans la barre de commande (côté
-- client) : require(game.Players.LocalPlayer.PlayerScripts.Client.Controllers.ShelfOpen.CinemaV22Scene).Reference("Or").
-- Le perso est caché et le HUD masqué pendant le film, puis rendus avec la caméra du joueur. Jamais appelé par le jeu.
function CinemaV22Scene.Reference(cas: string): State
	assert(CinemaV22Scene.Enabled(), "interrupteur UnboxCinemaV22 coupé dans ce jeu")
	assert(Film.Plans[cas] ~= nil, "film inconnu : Commun, Or ou Grosse")
	local Players = game:GetService("Players")
	local player = Players.LocalPlayer
	local character = player.Character
	local hidden: { [BasePart]: number } = {}
	if character then
		for _, part in character:GetDescendants() do
			if part:IsA("BasePart") then
				hidden[part] = part.LocalTransparencyModifier
				part.LocalTransparencyModifier = 1
			end
		end
	end
	local HudMask: any = nil
	pcall(function()
		HudMask = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("HudMask")) :: any
		HudMask.Push("CinemaV22Reference", { KeepScreens = {} })
	end)
	local state = CinemaV22Scene.Start({
		rarete = cas,
		reference = true,
		taps = { "PERFECT", "GOOD", "PERFECT" },
		vue1in = function(value: number): number
			return value
		end,
	})
	task.spawn(function()
		while not state.fini do
			task.wait()
		end
		for part, value in hidden do
			if part.Parent ~= nil then
				part.LocalTransparencyModifier = value
			end
		end
		if HudMask then
			pcall(HudMask.Pop, "CinemaV22Reference")
		end
		local camera = workspace.CurrentCamera
		local current = player.Character
		local humanoid = if current then current:FindFirstChildOfClass("Humanoid") else nil
		if camera then
			camera.CameraType = Enum.CameraType.Custom
			if humanoid then
				camera.CameraSubject = humanoid
			end
		end
	end)
	return state
end

return CinemaV22Scene

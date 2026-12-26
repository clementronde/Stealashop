--!strict
-- ShelfOpen/CinemaV29Scene (client, L-953 lot D ; Features.UnboxV29 / UnboxV29Dev, lu à chaque ouverture) : adaptateur
-- mince entre RevealController et le film d'ouverture V29 de Clément (ShelfOpen/V29/Rendu, PartitionArcade et Sons,
-- importés tels quels de tools/clement/ouverture-v29-f27/V29 ; contrat : Branchement.md du même dossier). Module d'aide
-- (sous-dossier : le Loader ne le démarre pas). Rien n'est décidé ici : objet, poids, mutation, cote et plan viennent du
-- serveur (RevealStarted) ; ce module range ce résultat dans `result`, prête au film sa vue (`view`) et le fait avancer.
-- Aucune durée, courbe, caméra ni son du film n'est touché.
--
-- result (Branchement.md) :
--   ItemId, Weight, Odds (cote finale du plan du serveur), Plan (plan relu par UnboxPlan.parse), Zone (zone de l'objet) ;
--   Mutation : { Size = taille de son poids, Effect = mutation d'effet du serveur } (format de Config/Mutations.Label) ;
--   Index : objets de la zone en tirage, avec un modèle et une cote (ItemOdds.OneIn sans mutation), triés par cote
--     croissante puis identifiant ; le gagnant y est une seule fois, sinon pas de film V29 (règle unique :
--     Shared/StoreSmash/Film.Pool, lue aussi par la casse F27 calée sur le film) ;
--     mutation d'effet (Cantin 17/12 tard : « l'effet de mutation n'est pas visible ») : à la révélation (onPose,
--     sample.age ≥ 0), l'objet gagnant que le film vient de poser dans sa scène (V29Scene, sa copie du gabarit) reçoit
--     l'attribut MutationEffect et le tag RevealItem : MutationFxController l'habille alors comme la copie des autres
--     cinématiques (a225 : FX_Mutation_<Id>, le rendu d'un objet posé ou porté, rhabillé pendant qu'il grossit, retiré
--     quand le film détruit sa copie). Le gabarit de l'Index n'est jamais marqué : le film en tire aussi la silhouette
--     noire du défilement (dernier cran), qui ne doit porter aucun effet. Sans mutation d'effet : rien n'est marqué.
--     La mutation de taille ne passe que par ScaleAt ;
--   Base : pied du colis au sol de l'allée, LookVector vers l'allée (le même que CinemaV22Scene) ;
--   ShelfBox : le modèle du colis du rayon dans Assets/Boxes (modèle de sa zone, Shared/BoxModel.Pick, attribut
--     BoxModelZone ; repli BOX_<Rareté> : ouverture sans magasin, L-953 suite), avec Body et Lid. V0 : le gabarit, pas l'instance posée sur le rayon (ses tags
--     et son invite suivraient la copie du film) ;
--   ScaleAt(kg) : l'échelle de portage du jeu (CarryService.scaleVisual et DisplayService.SizeScale, côté serveur ; même
--     règle que Shared/StoreSmash/Volume) : celle du poids (Config/Mutations.Scale, plafond Weight.CarryMaxScale avec
--     Weight.HugeSize), jamais sous la taille par rareté (Config/DisplaySize.BaseFactor × GrowthFor) quand
--     DisplaySize.Everywhere est allumé. À Weight, c'est la taille de l'objet porté après le film.
-- view : dossier local, PlayerGui, caméra du joueur, Atmosphere, Config/Unbox.RevealVfx.WeightColors, ItemWeight.Format,
--   cote à l'échelle de la zone (UnboxPlan.itemOddsShown) puis ItemOdds.Format, Mutations.Label, la partition ;
--   onCue : les sons de Sons.luau, au gain de la partition × le réglage SOUND EFFECTS du joueur (attribut SfxVolume,
--     comme CinemaV22Scene F-010), retirés à la fin de la lecture ;
--   onPose : meubles du magasin qui coupent la vue de la caméra du film cachés en local (Reveal/HideShelves, sa règle
--     « meuble » : sol, murs et plafond jamais), rendus à la fin ; cuts vide (pièces partagées avec la casse F27).
-- Troisième argument du film (mouvements réduits) : le réglage du joueur (RevealController.reducedMotion).
--
-- L-953 suite QTE (Features.UnboxV29Qte / UnboxV29QteDev, avec UnboxV29 ; dossier V29 = candidat V29-QTE de Clément importé
-- tel quel, Rendu et PartitionArcade remplacés ensemble ; le film d'avant gardé dans V29Avant) : Rendu et PartitionArcade du candidat pour le film (QteEnabled, ou Input.Qte après un crochetage V29), avec
-- PickScale ; PickStart / PickLuck / PickStop : le crochetage de l'ouvreur peint par Rendu.pick. Coupé : dossier V29Avant.
-- Film impossible (Options → nil et la raison) : RevealController joue la v22b avec le même résultat.
-- Une lecture : Start pose la première image tout de suite puis avance à chaque RenderStepped (temps écoulé depuis le
-- départ) ; Stop ferme tout de suite (caméra, champ de vision, écran et scène rendus par le film, idempotent).
-- Cantin 18/12 (Features.FilmEaseWalls / FilmEaseWallsDev, ShelfOpen/FilmEaseWalls) : après chaque image du crochetage V29
-- et du film, l'image montrée glisse en 0,35 s de la caméra du joueur vers celle du film (pas après un crochetage : même
-- plan) ; à la fin normale du film, retour en fondu vers la caméra du jeu (state.easeOut) ; murs entre la caméra et le
-- colis ou l'objet cachés en local, rendus à la fin, à l'annulation ou à la fin du retour. Le film avance à son heure.
-- L-953 V29-Selection (Clément 18/12, tools/clement/ouverture-v29-f27/V29-Selection/Raccord.md ; Features.UnboxV29Selection
-- / UnboxV29SelectionDev, lu avec UnboxV29 et UnboxV29Qte ; dossier V29 = Rendu et PartitionArcade du candidat, tels quels ;
-- coupé : le V29-QTE d'avant, dossier V29Qte) : Target, à l'affichage de l'invite d'un colis de rayon, prépare le clone du
-- colis hors champ (Rendu.prime : un seul ticket, celui de la cible courante, renouvelé avant ses 12 s) ; PickStart et
-- Options (sans crochetage) lui passent PickFrom (Rendu.capture du vrai colis du rayon, avant qu'il soit caché) et le
-- ticket, une seule fois ; après un crochetage, Grounded (la caisse est déjà au sol, même à zéro réussite).
-- Cantin 18/12 (Features.UnboxV29Everywhere / UnboxV29EverywhereDev, lu avec UnboxV29) : un objet de la caisse exclusive
-- prend le film avec l'Index des objets de la caisse (Monetization.Crate, cote de chaque case comme le serveur).
-- L-953 Audio61 (Clément 18/12, tools/clement/ouverture-v29-f27/V29-Audio61/Raccord.md ; Features.UnboxAudio61 /
-- UnboxAudio61Dev, dans tous les jeux depuis le 26/12, L-1057 ; ShelfOpen/V29/Audio61 de Clément, tel quel) : dans le film V29-Selection, onCue passe
-- chaque repère au routeur de Clément (I26 sur les crans Roll0 à Roll8, R21 à R27 sur Prize selon la rareté gagnée, son,
-- gain et vitesse) ; identifiants lus dans ReplicatedStorage.SAS61AudioDev (jamais dans Git). Sans configuration
-- ou coupé : les sons du kit, exactement comme avant. P29 (même dossier) au contact du colis, une fois : PickStart à
-- PickContact (0,54 s), chute directe du film à DropContact (0,32 s), rien après un crochetage (Grounded). Les 17 sons
-- préchargés dès l'arrivée de la configuration (Sound muets gardés sous SoundService).
-- L-1057 (Clément 26/12 ; Features.MomentSounds) : le son de la révélation (repère Prize) est le Sound Unbox_Reveal d'Assets/Sounds
-- (Config/Unbox.RevealSound), avec son volume et son départ, un cran plus haut par rareté. Pas posé ou pas chargé : Audio61, puis le kit.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Items = require(Config:WaitForChild("Items")) :: any
local Weight = require(Config:WaitForChild("Weight")) :: any
local Mutations = require(Config:WaitForChild("Mutations")) :: any
local DisplaySize = require(Config:WaitForChild("DisplaySize")) :: any
local UnboxConfig = require(Config:WaitForChild("Unbox")) :: any
local UnboxPlan = require(Shared:WaitForChild("UnboxPlan")) :: any
local ItemOdds = require(Shared:WaitForChild("ItemOdds")) :: any
local ItemWeight = require(Shared:WaitForChild("ItemWeight")) :: any
local Rarities = require(Config:WaitForChild("Rarities")) :: any
local BoxModel = require(Shared:WaitForChild("BoxModel")) :: any
local Film = require(Shared:WaitForChild("StoreSmash"):WaitForChild("Film")) :: any
local Lockpick = require(Shared:WaitForChild("Lockpick")) :: any
local LockpickSettings = require(Config:WaitForChild("Lockpick")) :: any

-- Les fichiers de Clément (dossier voisin V29 : son candidat V29-Selection du 18/12, Rendu et PartitionArcade remplacés
-- ensemble, CadranPC et Sons gardés ; V29-Selection coupé : V29Qte, le Rendu et la PartitionArcade du V29-QTE du 17/12 ;
-- L-953 suite QTE coupé : V29Avant, ceux du lot D) ; absents ou en erreur : nil, pas de film V29. Shared/StoreSmash/Film
-- lit V29/Rendu (chronologie de la masse et de la taille, la même dans V29-QTE et V29-Selection).
local function film(name: string, folderName: string?): any
	local folder = script.Parent:FindFirstChild(folderName or "V29")
	local module = if folder then folder:FindFirstChild(name) else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end
-- L-1057 (Shared/MomentSounds, Features.MomentSounds) ; absent (arbre d'un banc) : nil.
local moments: any = (function(): any
	local module = Shared:FindFirstChild("MomentSounds")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
-- Reveal/HideShelves (module voisin) ; absent (arbre d'un banc) : nil, rien n'est caché.
local HideShelves: any = (function(): any
	local folder = script.Parent.Parent:FindFirstChild("Reveal")
	local module = if folder then folder:FindFirstChild("HideShelves") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

-- ShelfOpen/FilmEaseWalls (module voisin, Features.FilmEaseWalls / FilmEaseWallsDev, Cantin 18/12) : fondus d'entrée et
-- de sortie, murs cachés entre la caméra et ce qu'elle filme ; absent (arbre d'un banc) : nil, comme avant.
local FilmEaseWalls: any = (function(): any
	local module = script.Parent:FindFirstChild("FilmEaseWalls")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

local CinemaV29Scene = {}

-- Marge du plafond client d'une scène (s) après la durée du film (14,40 s au plus).
CinemaV29Scene.Margin = 5
-- L-953 Audio61 (Raccord.md, « Contact du colis ») : contact du colis avec le sol, P29 joué une fois en le franchissant
-- (temps de session.step) : chute directe du film 0,32 s ; crochetage V29-Selection 0,22 s de levée + 0,32 s de chute.
CinemaV29Scene.DropContact = 0.32
CinemaV29Scene.PickContact = 0.54
-- La caméra du film doit avoir bougé d'autant (studs) pour un nouveau balayage des meubles.
CinemaV29Scene.SweepStep = 1
-- Ce que MutationFxController lit sur un objet à habiller (mêmes noms que RevealController.buildItem).
CinemaV29Scene.EffectAttribute = "MutationEffect"
CinemaV29Scene.EffectTag = "RevealItem"

-- Interrupteur `name` (ou `name`Dev dans le jeu DEV, Config/ProductIds.IsDev), lu maintenant.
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

function CinemaV29Scene.Enabled(): boolean
	return featureOn("UnboxV29")
end

-- L-953 suite (Features.UnboxV29Tutorial / UnboxV29TutorialDev, lu avec UnboxV29) : le film aussi dans le tuto.
function CinemaV29Scene.TutorialEnabled(): boolean
	return featureOn("UnboxV29") and featureOn("UnboxV29Tutorial")
end

-- L-953 suite QTE (Clément 17/12, tools/clement/ouverture-v29-f27/V29-QTE/Raccord.md ; Features.UnboxV29Qte /
-- UnboxV29QteDev, lu avec UnboxV29) : le candidat V29-QTE (dossier V29) : crochetage de l'ouvreur peint par Rendu.pick
-- (PickStart), film qui part de la caisse en l'air à sa taille de fin de crochetage (PickScale), 4 s au moins, roue plus
-- petite et à droite au clavier (CadranPC, LockpickController). Coupé : le V29 d'avant (dossier V29Avant), exactement.
function CinemaV29Scene.QteEnabled(): boolean
	return featureOn("UnboxV29") and featureOn("UnboxV29Qte")
end

-- L-953 V29-Selection (Features.UnboxV29Selection / UnboxV29SelectionDev, lu avec UnboxV29 et UnboxV29Qte) : dossier V29
-- (candidat V29-Selection) ; coupé : dossier V29Qte (le V29-QTE d'avant), exactement.
function CinemaV29Scene.SelectionEnabled(): boolean
	return CinemaV29Scene.QteEnabled() and featureOn("UnboxV29Selection")
end

-- Cantin 18/12 (Features.UnboxV29Everywhere / UnboxV29EverywhereDev, lu avec UnboxV29) : caisse exclusive dans le film,
-- ouvertures sans magasin sans côté dégagé pour la v22b quand même au film V29.
function CinemaV29Scene.EverywhereEnabled(): boolean
	return featureOn("UnboxV29") and featureOn("UnboxV29Everywhere")
end

-- Dossier des fichiers de Clément pour un film ou un crochetage : V29 (Selection), V29Qte (QTE d'avant) ou V29Avant.
local function folderFor(qte: boolean, selection: boolean): string
	return if not qte then "V29Avant" elseif selection then "V29" else "V29Qte"
end

-- Cantin 18/12 (Features.FilmEaseWalls / FilmEaseWallsDev, lu au départ de chaque crochetage et de chaque film) : fondus
-- et murs de ShelfOpen/FilmEaseWalls. Coupé (ou module absent) : coupes sèches et murs visibles, comme avant.
local function easeOn(): boolean
	if FilmEaseWalls == nil then
		return false
	end
	local ok, on = pcall(FilmEaseWalls.Enabled)
	return ok and on == true
end

-- Point que la caméra `cf` filme : sur son axe, à la profondeur de `anchor` (le colis, l'objet).
local function aimOf(cf: CFrame, anchor: Vector3): Vector3
	local look = cf.LookVector
	return cf.Position + look * math.max((anchor - cf.Position):Dot(look), 0.5)
end

-- Un retour en fondu encore en cours finit tout de suite (nouvelle ouverture : RevealController.begin).
function CinemaV29Scene.EndEase()
	if FilmEaseWalls ~= nil then
		pcall(FilmEaseWalls.Cancel)
	end
end

-- Réglage SOUND EFFECTS du joueur (attribut du Player, de 0 à 1) ; absent ou illisible : 1.
local function sfxVolume(): number
	local ok, value = pcall(function(): any
		local settings = require(Config:WaitForChild("Settings")) :: any
		return Players.LocalPlayer:GetAttribute(settings.SfxAttribute)
	end)
	if ok and type(value) == "number" and value == value then
		return math.clamp(value, 0, 1)
	end
	return 1
end

-- Les 25 sons du kit préchargés une fois (comme la démo avant son chronomètre), sans attendre : au chargement du
-- module si l'interrupteur est allumé, sinon à la première ouverture allumée. Les instances gardées ne sont jamais jouées.
local warmed: Instance? = nil
local function addSounds(holder: Instance, entries: any, list: { Instance }, done: { [string]: boolean }?)
	for name, id in entries do
		if type(id) == "string" and id ~= "" and not (done ~= nil and done[id]) then
			local sound = Instance.new("Sound")
			sound.Name = tostring(name)
			sound.SoundId = id
			sound.Volume = 0
			sound.Parent = holder
			table.insert(list, sound)
			if done ~= nil then
				done[id] = true
			end
		end
	end
end
local function preloadAll(list: { Instance })
	if #list == 0 then
		return
	end
	task.spawn(function()
		pcall(function()
			game:GetService("ContentProvider"):PreloadAsync(list)
		end)
	end)
end
local function warm(sons: any)
	if warmed ~= nil or type(sons) ~= "table" then
		return
	end
	local holder = Instance.new("Folder")
	warmed = holder
	local list: { Instance } = {}
	addSounds(holder, sons, list)
	preloadAll(list)
end

-- L-953 Audio61 (Features.UnboxAudio61 / UnboxAudio61Dev) : configuration privée de Clément
-- (ReplicatedStorage.SAS61AudioDev : I26_1 à I26_9, sept raretés, P29), jamais dans Git. Dès que la configuration est là
-- (chargement du module, son arrivée, ou à défaut l'invite et l'ouverture suivantes), ses 17 sons sont des Sound clients
-- muets et jamais joués, gardés dans un dossier local sous SoundService, et préchargés sans attendre (un son déjà passé
-- ne repasse pas). Le routeur de Clément (Audio61.bind) relit leur chargement au premier cran et à Prize.
local AUDIO61_CONFIG = "SAS61AudioDev"
-- Le module de Clément n'accepte que ce numéro de jeu (le DEV). L-1057 (Clément 26/12) : ses sons sortent dans tous les jeux ; son
-- fichier reste tel quel, on lui donne toujours ce numéro.
local AUDIO61_UNIVERSE = 10774974820
local audio61: any = nil -- routeur de Clément lié à la configuration, une fois
local audio61Holder: Instance? = nil
local audio61Done: { [string]: boolean } = {}
local function audio61On(): boolean
	return featureOn("UnboxAudio61")
end
-- P29 (contact du colis) : identifiant de la configuration, ou nil ; indépendant du routeur (Raccord.md, « Contact »).
local function contactId(config: Instance?): string?
	local value = if config ~= nil then config:GetAttribute("P29") else nil
	if type(value) == "string" and string.match(value, "^rbxassetid://[1-9]%d*$") then
		return value
	end
	return nil
end
-- Lie le routeur si possible et précharge ce qui ne l'est pas encore. Rend la configuration (ou nil : sons du kit).
local function bindAudio61(): Instance?
	if not audio61On() then
		return nil
	end
	local config = ReplicatedStorage:FindFirstChild(AUDIO61_CONFIG)
	if config == nil then
		return nil
	end
	if audio61 == nil then
		local module: any = film("Audio61")
		if module ~= nil and type(module.bind) == "function" then
			local ok, bound = pcall(module.bind, AUDIO61_UNIVERSE, config)
			if ok and type(bound) == "table" and type(bound.route) == "function" and type(bound.ids) == "table" then
				audio61 = bound
			end
		end
	end
	local entries: { [string]: string } = {}
	if audio61 ~= nil then
		for key, id in audio61.ids do
			entries[key] = id
		end
	end
	entries.P29 = contactId(config) :: any
	local holder = audio61Holder
	if holder == nil then
		local created = Instance.new("Folder")
		created.Name = "SAS61AudioDevSons"
		created.Parent = game:GetService("SoundService")
		audio61Holder = created
		holder = created
	end
	local list: { Instance } = {}
	addSounds(holder :: Instance, entries, list, audio61Done)
	preloadAll(list)
	return config
end
-- Son préchargé (ContentProvider : en Edit hors scène, IsLoaded reste faux malgré le chargement ; Raccord.md d'Audio61).
local function soundReady(id: string): boolean
	local ok, status = pcall(function(): any
		return game:GetService("ContentProvider"):GetAssetFetchStatus(id)
	end)
	return ok and status == Enum.AssetFetchStatus.Success
end
-- L-1057 : le son de révélation posé par Clément (nil : pas posé, ou coupé), préchargé une fois par identifiant.
local revealWarmed: { [string]: boolean } = {}
local function revealSound(): Sound?
	local found: Sound? = if moments ~= nil then moments.Find(UnboxConfig.RevealSound.Name) else nil
	if found ~= nil and found.SoundId ~= "" and not revealWarmed[found.SoundId] then
		revealWarmed[found.SoundId] = true
		preloadAll({ found })
	end
	return found
end
if featureOn("UnboxV29") then
	warm(film("Sons"))
	revealSound()
end
if audio61On() then
	-- Chargement dès l'arrivée de la configuration, sans attendre la sélection d'un colis.
	if bindAudio61() == nil then
		local waiting: RBXScriptConnection? = nil
		waiting = ReplicatedStorage.ChildAdded:Connect(function(child: Instance)
			if child.Name == AUDIO61_CONFIG and bindAudio61() ~= nil and waiting ~= nil then
				waiting:Disconnect()
				waiting = nil
			end
		end)
	end
end

-- Échelle de portage -------------------------------------------------------------------------------------------------

-- Plus grande dimension (studs) des pièces visibles d'un gabarit, dans le repère de son pivot (DisplayService.largestSide).
local function largestSide(template: Instance?): number
	if template == nil then
		return 0
	end
	if template:IsA("BasePart") then
		local size = template.Size
		return if template.Transparency < 1 then math.max(size.X, size.Y, size.Z) else 0
	end
	if not template:IsA("Model") then
		return 0
	end
	local pivot = template:GetPivot()
	local minX: number, minY: number, minZ: number = math.huge, math.huge, math.huge
	local maxX: number, maxY: number, maxZ: number = -math.huge, -math.huge, -math.huge
	for _, d in template:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 then
			local half = d.Size / 2
			for x = -1, 1, 2 do
				for y = -1, 1, 2 do
					for z = -1, 1, 2 do
						local p = pivot:PointToObjectSpace(d.CFrame * (half * Vector3.new(x, y, z)))
						minX, minY, minZ = math.min(minX, p.X), math.min(minY, p.Y), math.min(minZ, p.Z)
						maxX, maxY, maxZ = math.max(maxX, p.X), math.max(maxY, p.Y), math.max(maxZ, p.Z)
					end
				end
			end
		end
	end
	local low: any, high: any = { minX, minY, minZ }, { maxX, maxY, maxZ }
	if high[1] < low[1] then
		return 0
	end
	return math.max(high[1] - low[1], high[2] - low[2], high[3] - low[3])
end

-- Taille du modèle médian de chaque rareté (DisplayService.medianSideOf), mesurée une fois par rareté.
local sides: { [string]: number } = {}
local medians: { [string]: number } = {}
local function rarityFactor(models: Instance, item: any): number?
	if DisplaySize.Everywhere ~= true then
		return nil
	end
	if medians[item.Rarity] == nil then
		local list: { number } = {}
		for _, other in Items.ById do
			if other.Rarity == item.Rarity then
				local side = largestSide(models:FindFirstChild(other.Asset, true))
				sides[other.Id] = side
				if side > 0 then
					table.insert(list, side)
				end
			end
		end
		medians[item.Rarity] = DisplaySize.Median(list) or 0
	end
	return DisplaySize.BaseFactor(item.Rarity, sides[item.Id], medians[item.Rarity])
end

-- ScaleAt du film pour `item` : l'échelle (× le modèle natif) de l'objet porté qui pèse `kg`, avec `mutation`.
function CinemaV29Scene.CarryScale(models: Instance, item: any, mutation: any): (number) -> number
	local base = rarityFactor(models, item)
	local sizeId = if type(mutation) == "table" then mutation.Size else nil
	return function(kg: number): number
		local weight: number = ItemWeight.Effective(math.max(Weight.Min, kg), sizeId)
		local ratio: number = Mutations.Scale(mutation, weight, if Weight.HugeSize then Weight.CarryMaxScale else nil)
		if base then
			ratio = math.max(ratio, base * DisplaySize.GrowthFor(item.Rarity, weight))
		else
			ratio = math.min(ratio, Weight.CarryMaxScale)
		end
		return if math.abs(ratio - 1) < 1e-3 then 1 else ratio
	end
end

-- Résultat et vue ----------------------------------------------------------------------------------------------------

export type Input = {
	ItemId: string,
	Weight: number,
	Effect: string?, -- mutation d'effet de RevealStarted (nil : aucune)
	Plan: any, -- UnboxPlan.parse du plan du serveur
	Scale: any, -- UnboxPlan.scaleOf (échelle d'affichage de la zone), nil : vraies valeurs
	Base: CFrame, -- pied du colis au sol de l'allée, LookVector vers l'allée
	Store: Instance?, -- le NPCStore de l'ouverture (meubles cachés seulement dedans) ; nil : ouverture sans magasin
	Exclude: { Instance }?, -- jamais cachés par le film (colis du rayon, perso)
	ShelfBox: Instance?, -- le colis du rayon (attribut BoxModelZone : modèle de sa zone) ; nil : BOX_<Rareté>
	Folder: Instance, -- dossier local de Workspace où le film pose sa scène
	Reduced: boolean?, -- mouvements réduits (réglage du joueur)
	-- L-953 suite QTE : film qui suit le crochetage V29 de l'ouvreur (Handed) : true (même candidat que son crochetage) ;
	-- nil : l'interrupteur, lu maintenant (QteEnabled). PickScale : taille du colis à la fin du crochetage (nil : 1, tuto
	-- et ouvertures sans crochetage) ; Crate : le colis du crochetage (le même modèle aux deux phases).
	Qte: boolean?,
	PickScale: number?,
	Crate: Instance?,
}

local function inDraw(item: any): boolean
	return item.DrawWeight > 0 and not item.Exclusive and not item.OutOfDraw and not item.TutorialOnly
end

-- L'Index de la zone pour le film : trié par cote croissante puis identifiant ; nil si le gagnant n'y est pas une fois.
function CinemaV29Scene.Index(models: Instance, winner: any): { any }?
	return Film.Pool(models, winner)
end

-- Cantin 18/12 (UnboxV29Everywhere) : l'Index de la caisse exclusive, même forme que Film.Pool : ses objets
-- (Monetization.Crate.Items) avec un modèle, cote de chaque case comme le serveur (MonetizationService.crateOdds :
-- Formulas.UnboxOdds de sa chance sur le total), triés par cote croissante puis identifiant ; nil si le gagnant n'y
-- est pas une fois.
function CinemaV29Scene.CrateIndex(models: Instance, winner: any): { any }?
	local ok, crate, formulas = pcall(function(): (any, any)
		return (require(Config:WaitForChild("Monetization")) :: any).Crate, require(Config:WaitForChild("Formulas")) :: any
	end)
	if not ok or type(crate) ~= "table" or type(crate.Items) ~= "table" or type(crate.Odds) ~= "table" then
		return nil
	end
	local total = 0
	for index in crate.Items do
		local odds = crate.Odds[index]
		if type(odds) == "number" and odds > 0 and odds < math.huge then
			total += odds
		end
	end
	local pool: { any } = {}
	local found = 0
	for index, id in crate.Items do
		local item = Items.ById[id]
		local chance = crate.Odds[index]
		if item ~= nil and item.Exclusive and type(chance) == "number" and chance > 0 and chance < math.huge and total > 0 then
			local okOdds, odds = pcall(formulas.UnboxOdds, chance / total)
			local model = models:FindFirstChild(item.Asset, true)
			if okOdds and type(odds) == "number" and odds > 0 and model ~= nil and model:IsA("Model") then
				table.insert(pool, { Id = item.Id, DisplayName = item.DisplayName, Rarity = item.Rarity, Odds = odds, Model = model })
				if item.Id == winner.Id then
					found += 1
				end
			end
		end
	end
	if found ~= 1 then
		return nil
	end
	table.sort(pool, function(a: any, b: any): boolean
		if a.Odds == b.Odds then
			return a.Id < b.Id
		end
		return a.Odds < b.Odds
	end)
	return pool
end

-- L-953 V29-Selection : clone du colis préparé hors champ (Rendu.prime) ---------------------------------------------

-- Un seul ticket : celui de la cible courante (le colis du rayon dont l'invite s'affiche). Renouvelé avant ses 12 s
-- tant que l'invite reste affichée ; fermé au changement de cible ; passé une seule fois (crochetage, ou film sans
-- crochetage), puis oublié ici (le film le consomme, sinon il se nettoie seul au bout de 12 s).
CinemaV29Scene.PrimeRenew = 10
local preloaded: { [number]: boolean } = {} -- zones dont les modèles sont déjà chargés (une fois par zone)
local ticket: any = nil
local ticketShelf: Instance? = nil
local ticketShown = false
local ticketSerial = 0
local ticketAt = 0

local function dropTicket()
	local old = ticket
	ticket = nil
	ticketShelf = nil
	if old ~= nil and type(old.close) == "function" then
		pcall(old.close)
	end
end

-- Le ticket préparé pour le modèle catalogue `box`, une seule fois ; nil : aucun (le film clone le colis, comme avant).
local function takeTicket(box: Instance?): any
	local current = ticket
	if current == nil or box == nil or current.source ~= box or current.model == nil or current.model.Parent == nil then
		return nil
	end
	ticket = nil
	ticketShelf = nil
	return current
end

-- Modèles des objets de la zone `zone` (ceux que le film peut montrer), une fois par zone ; {} ensuite.
local function zoneModels(zone: number?): { Instance }
	local list: { Instance } = {}
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local models = if assets then assets:FindFirstChild("Items") else nil
	if type(zone) == "number" and models ~= nil and not preloaded[zone] then
		preloaded[zone] = true
		for _, item in Items.List do
			if item.Zone == zone and inDraw(item) then
				local model = models:FindFirstChild(item.Asset, true)
				if model ~= nil then
					table.insert(list, model)
				end
			end
		end
	end
	return list
end

-- L'invite du colis de rayon `shelf` (vrai modèle du rayon, attributs BoxRarity et BoxModelZone) s'affiche : son modèle
-- de zone (BoxModel.Pick, comme PickStart) cloné hors champ sous le sol dans `folder` (dossier local qui vit jusqu'à la
-- prise en charge), modèles de la zone `zone` chargés une fois. Même cible encore préparée : rien. Interrupteur coupé : rien.
function CinemaV29Scene.Target(shelf: Instance, zone: number?, folder: Instance)
	if not CinemaV29Scene.SelectionEnabled() then
		return
	end
	ticketShown = true
	local current = ticket
	if shelf == ticketShelf and current ~= nil and current.model ~= nil and os.clock() - ticketAt < CinemaV29Scene.PrimeRenew then
		return
	end
	dropTicket()
	local Rendu = film("Rendu", "V29")
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local boxes = if assets then assets:FindFirstChild("Boxes") else nil
	if Rendu == nil or type(Rendu.prime) ~= "function" or boxes == nil or not shelf:IsA("Model") then
		return
	end
	local okPick, picked = pcall(BoxModel.Pick, boxes, shelf:GetAttribute(BoxModel.ZoneAttribute), shelf:GetAttribute("BoxRarity"))
	if not okPick or typeof(picked) ~= "Instance" or not (picked :: Instance):IsA("Model") then
		return
	end
	warm(film("Sons"))
	bindAudio61()
	local entries: { any } = {}
	for _, model in zoneModels(zone) do
		table.insert(entries, { Model = model })
	end
	local okPrime, made = pcall(Rendu.prime, game:GetService("ContentProvider"), picked, entries, {
		parent = folder,
		position = (shelf :: Model):GetPivot().Position,
	})
	if not okPrime or type(made) ~= "table" then
		return
	end
	ticket = made
	ticketShelf = shelf
	ticketAt = os.clock()
	ticketSerial += 1
	local serial = ticketSerial
	task.delay(CinemaV29Scene.PrimeRenew, function()
		-- Toujours la même cible, invite encore affichée et ticket pas encore passé : renouvelé avant ses 12 s.
		if ticketSerial == serial and ticket == made and ticketShown then
			dropTicket()
			CinemaV29Scene.Target(shelf, zone, folder)
		end
	end)
end

-- L'invite s'est cachée (joueur parti, roue du crochetage) : plus de renouvellement ; le ticket finit ses 12 s.
function CinemaV29Scene.Untarget()
	ticketShown = false
end

-- Ce qu'il faut pour une lecture de ce résultat (film préparé, pas encore lancé), ou nil et la raison (la v22b).
function CinemaV29Scene.Options(input: Input): (any?, string?)
	local qte = if input.Qte ~= nil then input.Qte == true else CinemaV29Scene.QteEnabled()
	local selection = qte and CinemaV29Scene.SelectionEnabled()
	local folderName = folderFor(qte, selection)
	local Rendu, Arcade, Sons = film("Rendu", folderName), film("PartitionArcade", folderName), film("Sons")
	if Rendu == nil or Arcade == nil or Sons == nil or type(Rendu.play) ~= "function" then
		return nil, "film V29 absent"
	end
	warm(Sons)
	local plan = input.Plan
	if type(plan) ~= "table" or type(plan.Steps) ~= "table" or plan.Steps[1] == nil then
		return nil, "plan illisible"
	end
	if type(plan.Odds) ~= "number" or not (plan.Odds > 0 and plan.Odds < math.huge) then
		return nil, "plan sans cote"
	end
	local kg = input.Weight
	if type(kg) ~= "number" or not (kg > 0 and kg < math.huge) then
		return nil, "poids illisible"
	end
	local item = Items.ById[input.ItemId]
	if item == nil then
		return nil, "objet inconnu"
	end
	-- Cantin 18/12 (UnboxV29Everywhere) : un objet de la caisse exclusive passe, avec l'Index de la caisse.
	local crateItem = item.Exclusive == true and CinemaV29Scene.EverywhereEnabled()
	if not inDraw(item) and not crateItem then
		return nil, "objet hors tirage"
	end
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local models = if assets then assets:FindFirstChild("Items") else nil
	local boxes = if assets then assets:FindFirstChild("Boxes") else nil
	if models == nil or boxes == nil then
		return nil, "assets absents"
	end
	local index: { any }? = if crateItem then CinemaV29Scene.CrateIndex(models, item) else CinemaV29Scene.Index(models, item)
	if index == nil then
		return nil, "objet sans modèle ou sans cote"
	end
	-- Le colis : modèle de la zone du colis du rayon, sinon BOX_<Rareté> ; Body et Lid exigés par le film.
	local rarity: string = plan.Steps[1].Rarity
	local shelf: any = input.ShelfBox
	local zoneOfBox: any = nil
	if shelf ~= nil then
		zoneOfBox = shelf:GetAttribute(BoxModel.ZoneAttribute)
	end
	local okPick, picked = pcall(BoxModel.Pick, boxes, zoneOfBox, rarity)
	local box: Instance? = if okPick and typeof(picked) == "Instance" then picked :: any else nil
	if qte and input.Crate ~= nil then
		box = input.Crate -- L-953 suite QTE : le colis du crochetage
	end
	if box == nil or not box:IsA("Model") or box:FindFirstChild("Body") == nil or box:FindFirstChild("Lid") == nil then
		return nil, "colis sans modèle"
	end
	for _, track in Arcade do
		for _, cue in track do
			if type(Sons[cue[2]]) ~= "string" or Sons[cue[2]] == "" then
				return nil, `son absent ({tostring(cue[2])})`
			end
		end
	end
	local camera = Workspace.CurrentCamera
	local player = Players.LocalPlayer
	local gui = if player then player:FindFirstChildOfClass("PlayerGui") else nil
	local colors = if type(UnboxConfig.RevealVfx) == "table" then UnboxConfig.RevealVfx.WeightColors else nil
	if camera == nil or gui == nil or type(colors) ~= "table" or colors[1] == nil then
		return nil, "caméra, PlayerGui ou couleurs du poids absents"
	end
	local effect = if type(input.Effect) == "string" and input.Effect ~= "" then input.Effect else nil
	local mutation = Mutations.Sanitize({ Size = ItemWeight.SizeMutationFor(kg), Effect = effect })
	local scale = input.Scale
	local zone: number = if scale then scale.Zone else item.Zone
	local result = {
		ItemId = item.Id,
		Weight = kg,
		Mutation = mutation,
		Odds = plan.Odds,
		Plan = plan,
		Zone = item.Zone,
		Index = index,
		Base = input.Base,
		Store = input.Store,
		ShelfBox = box,
		ScaleAt = CinemaV29Scene.CarryScale(models, item, mutation),
		-- L-953 suite QTE : taille du colis à la sortie du crochetage (le film la reprend et la borne) ; sans crochetage : 1.
		PickScale = if qte then (if type(input.PickScale) == "number" then input.PickScale else 1) else nil,
	}
	-- L-953 V29-Selection (Raccord.md, point 3) : après un crochetage, la caisse est déjà au sol (Grounded, même à zéro
	-- réussite) ; sans crochetage (tuto, ouvertures sans magasin), la chute directe part du vrai colis du rayon (PickFrom,
	-- lu avant qu'il soit caché ; absent : au-dessus du sol) avec le clone préparé (ticket passé une seule fois).
	if selection then
		local fields: any = result
		local handed = qte and input.Crate ~= nil
		fields.Grounded = handed
		if not handed then
			local okFrom, from = pcall(Rendu.capture, input.ShelfBox)
			fields.PickFrom = if okFrom then from else nil
			fields.Warm = takeTicket(box)
		end
	end
	-- L-953 Audio61 (Features.UnboxAudio61 / UnboxAudio61Dev, V29-Selection seulement) : une fermeture de Clément par film,
	-- qui relit le chargement de ses sons au premier cran (roulement entier, même timbre jusqu'au bout) et à Prize ; nil :
	-- les sons du kit, comme avant. P29 : contact du colis dans la chute directe (0,32 s du film), jamais après un
	-- crochetage (Grounded : la caisse est déjà posée).
	local route: any = nil
	local config = if selection then bindAudio61() else nil
	if config ~= nil and audio61 ~= nil then
		local okRoute, made = pcall(audio61.route, AUDIO61_UNIVERSE, selection, result, item.Rarity, soundReady)
		route = if okRoute and type(made) == "function" then made else nil
	end
	local contact = if config ~= nil and (result :: any).Grounded ~= true then contactId(config) else nil
	-- Sons : une voix par repère, au gain de la partition × le réglage du joueur ; retirées à la fin de la lecture.
	-- Audio61 : le routeur choisit son, gain et vitesse avant le test du volume (le cran avance même volume coupé).
	local voices: Instance? = nil
	local function voice(name: string, id: string, volume: number, speed: number, from: Sound?)
		if volume <= 0 then
			return
		end
		local parent = voices
		if parent == nil then
			local created = Instance.new("Folder")
			created.Name = "V29Sons"
			created.Parent = input.Folder
			voices = created
			parent = created
		end
		local sound = if from ~= nil then from:Clone() else Instance.new("Sound")
		sound.Name = name
		sound.SoundId = id
		sound.PlaybackSpeed = speed
		sound.Volume = volume
		sound.Looped = false
		sound.Parent = parent
		sound:Play()
	end
	local reveal = revealSound()
	local function onCue(name: string, gain: number)
		if name == "Prize" and reveal ~= nil and soundReady(reveal.SoundId) then
			local rarity = Rarities.ById[item.Rarity]
			local steps = if rarity ~= nil then rarity.Order - 1 else 0
			voice(name, reveal.SoundId, reveal.Volume * sfxVolume(), reveal.PlaybackSpeed * UnboxConfig.RevealSound.Step ^ steps, reveal)
			return
		end
		local id, speed = Sons[name], 1
		if route ~= nil then
			local okCue, routedId, routedGain, routedSpeed = pcall(route, name, id, gain)
			if okCue and type(routedId) == "string" and type(routedGain) == "number" and type(routedSpeed) == "number" then
				id, gain, speed = routedId, routedGain, routedSpeed
			end
		end
		voice(name, id, gain * sfxVolume(), speed)
	end
	-- P29 au contact (Start, une fois) : pas chargé ou volume coupé : silence pour ce geste.
	local function onContact()
		if contact ~= nil and soundReady(contact) then
			voice("P29", contact, sfxVolume(), 1)
		end
	end
	-- Meubles qui coupent la vue : balayage depuis la caméra du film vers le pied et le milieu de l'objet.
	local hide: any = nil
	local hideFailed = false
	local swept: Vector3? = nil
	local winnerHeight = 0
	local winnerName: string? = nil
	for _, entry in index do
		if entry.Id == item.Id then
			winnerName = (entry.Model :: Instance).Name
			local okHeight, size = pcall(function(): Vector3
				return (entry.Model :: Model):GetExtentsSize()
			end)
			winnerHeight = if okHeight and typeof(size) == "Vector3" then size.Y else 0
		end
	end
	local foot = input.Base.Position
	-- Mutation d'effet : une fois, à la révélation, l'objet gagnant de la scène du film est marqué pour MutationFxController.
	local shownEffect: string? = if mutation ~= nil and type(mutation.Effect) == "string" then mutation.Effect else nil
	local function dress(sample: any)
		if shownEffect == nil or winnerName == nil or type(sample) ~= "table" or type(sample.age) ~= "number" or sample.age < 0 then
			return
		end
		local id = shownEffect
		shownEffect = nil
		pcall(function()
			local root = input.Folder:FindFirstChild("V29Scene")
			local shown = if root then root:FindFirstChild(winnerName :: string) else nil
			if shown ~= nil and shown:IsA("Model") then
				shown:SetAttribute(CinemaV29Scene.EffectAttribute, id)
				CollectionService:AddTag(shown, CinemaV29Scene.EffectTag)
			end
		end)
	end
	-- Cantin 18/12 (FilmEaseWalls) : murs entre la caméra montrée et le colis, puis l'objet ; les meubles restent à
	-- Reveal/HideShelves (sa règle), jamais pris par cette séance.
	local ease = easeOn()
	local middle = foot + Vector3.new(0, 1.2, 0)
	local walls: any = nil
	if ease then
		local exclude: { Instance? } = { input.Folder }
		local given = input.Exclude
		if given ~= nil then
			for _, inst in given do
				table.insert(exclude, inst)
			end
		end
		walls = FilmEaseWalls.Walls({
			store = input.Store,
			exclude = exclude,
			skip = function(part: BasePart): boolean
				local session = hide
				return session ~= nil and HideShelves ~= nil and HideShelves.Resolve(session, part) ~= nil
			end,
		})
	end
	local function onPose(sample: any)
		dress(sample)
		local k = if type(sample) == "table" and type(sample.k) == "number" then sample.k else 1
		middle = foot + Vector3.new(0, math.max(1.2, winnerHeight * k * 0.5), 0)
		local store = input.Store
		if HideShelves == nil or store == nil or hideFailed then
			return
		end
		local from = camera.CFrame.Position
		if swept ~= nil and (from - swept).Magnitude < CinemaV29Scene.SweepStep then
			return
		end
		swept = from
		local ok = pcall(function()
			if hide == nil then
				hide = HideShelves.New({ store = store, floorY = foot.Y, keep = { foot }, exclude = input.Exclude or {} })
			end
			if hide ~= nil then
				HideShelves.Claim(hide, from, { foot + Vector3.new(0, 1.2, 0), middle })
			end
		end)
		if not ok then
			hideFailed = true
		end
	end
	local function clear()
		local folder = voices
		voices = nil
		if folder then
			folder:Destroy()
		end
		local session = hide
		hide = nil
		if session ~= nil then
			pcall(HideShelves.Release, session)
		end
		if walls ~= nil and not walls.keep then
			FilmEaseWalls.Release(walls) -- fin, arrêt ou erreur ; fin normale : rendus à la fin du retour en fondu
		end
	end
	local view = {
		parent = input.Folder,
		gui = gui,
		camera = camera,
		atmosphere = game:GetService("Lighting"):FindFirstChildOfClass("Atmosphere"),
		colors = colors,
		formatWeight = ItemWeight.Format,
		formatOdds = function(value: number): string
			return ItemOdds.Format(UnboxPlan.itemOddsShown(zone, value, scale))
		end,
		mutationLabel = Mutations.Label,
		arcade = Arcade,
		sounds = Sons,
		onCue = onCue,
		onPose = onPose,
		clear = clear, -- rendu par session.close (le film le tient)
	}
	-- Le film valide ici le résultat et sa partition (aucune instance avant le premier pas) ; refus : la v22b.
	local okPlay, played = pcall(Rendu.play, view, result, input.Reduced == true)
	local session: any = played
	if not okPlay or type(session) ~= "table" then
		return nil, `film V29 refusé ({tostring(session)})`
	end
	return {
		session = session,
		view = view,
		result = result,
		maxSeconds = session.duration + CinemaV29Scene.Margin,
		qte = qte,
		-- L-953 Audio61 : instant du contact du colis dans le film (chute directe), nil : aucun son de contact.
		contactAt = if contact ~= nil then CinemaV29Scene.DropContact else nil,
		onContact = onContact,
		-- Cantin 18/12 (FilmEaseWalls) : fondus et murs ; handed : le film suit le crochetage V29 (même plan, sans fondu
		-- d'entrée) ; aims : ce que la caméra `cf` filme (le colis, puis le milieu de l'objet).
		ease = ease,
		walls = walls,
		handed = qte and input.Crate ~= nil,
		aims = function(cf: CFrame): { Vector3 }
			return { aimOf(cf, foot + Vector3.new(0, 1.5, 0)), foot + Vector3.new(0, 1.2, 0), middle }
		end,
		-- Meubles et décor que Reveal/HideShelves tient en ce moment (toutes ouvertures) : jamais pris par les murs.
		shelves = function(): { Instance }?
			local session = hide
			if session == nil or HideShelves == nil then
				return nil
			end
			local ok, list = pcall(HideShelves.Look, session, foot, {}, 0)
			return if ok and type(list) == "table" then list else nil
		end,
	}, nil
end

-- Crochetage V29 (L-953 suite QTE) ------------------------------------------------------------------------------------

-- Modèles des objets de la zone `zone` (ceux que le film peut montrer) et le colis, chargés pendant le crochetage sans
-- attendre (Raccord.md : sans eux, la première copie du tricorne s'est montrée blanche). Une fois par zone (zones déjà
-- chargées par Target comprises).
local function preload(zone: number?, box: Instance)
	local list: { Instance } = { box }
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local models = if assets then assets:FindFirstChild("Items") else nil
	if type(zone) == "number" and models ~= nil and not preloaded[zone] then
		preloaded[zone] = true
		for _, item in Items.List do
			if item.Zone == zone and inDraw(item) then
				local model = models:FindFirstChild(item.Asset, true)
				if model ~= nil then
					table.insert(list, model)
				end
			end
		end
	end
	task.spawn(function()
		pcall(function()
			game:GetService("ContentProvider"):PreloadAsync(list)
		end)
	end)
end

-- Plafond client d'une scène de crochetage V29 (s) : la série la plus longue et son filet serveur (+ 2 s), le résultat de la
-- roue (OnOpen.ResultHold + Skin.FadeTime, que le serveur attend avant le tirage), la marge.
function CinemaV29Scene.PickMaxSeconds(): number
	local okCap, cap = pcall(Lockpick.OpenMaxSeconds)
	local onOpen = LockpickSettings.OnOpen
	local skin = LockpickSettings.Skin
	local hold = (if type(onOpen) == "table" and type(onOpen.ResultHold) == "number" then onOpen.ResultHold else 0)
		+ (if type(skin) == "table" and type(skin.FadeTime) == "number" then skin.FadeTime else 0)
	local series = if okCap and type(cap) == "number" and cap > 0 and cap < 120 then cap else 30
	return series + 2 + hold + CinemaV29Scene.Margin
end

export type PickInput = {
	Base: CFrame, -- le même pied que le film (Unbox.Place), LookVector vers l'allée
	ShelfBox: Instance?, -- le colis du rayon (attribut BoxModelZone : modèle de sa zone) ; nil : BOX_<Rareté>
	Rarity: string, -- rareté du colis (RevealPick)
	Luck: number, -- luck de base de l'ouverture (RevealPick, 0 réussite)
	Scale: any, -- UnboxPlan.scaleOf (échelle d'affichage de la zone), nil : vraies valeurs
	Zone: number?, -- zone des objets préchargés (attribut Zone du magasin)
	Folder: Instance,
	Reduced: boolean?,
	Store: Instance?, -- Cantin 18/12 (FilmEaseWalls) : le magasin de l'ouverture (ses murs testés même sans CanQuery)
	Exclude: { Instance? }?, -- jamais cachés par les murs (colis du rayon, perso)
}
-- fini : le crochetage a rendu la main (fermé ou en erreur) ; ratio : taille du colis (1 à 1,32) ; hits et luck : la
-- dernière paire confirmée (RevealPick), luck à l'échelle de la zone (celle du compteur de Reveal/Unbox).
export type PickState = {
	fini: boolean,
	erreur: string?,
	ratio: number,
	hits: number,
	luck: number,
	crate: Instance,
	base: CFrame,
	shown: (number) -> number,
	fermer: () -> (),
}

-- Le crochetage V29 de l'ouvreur : Rendu.pick de Clément, première image tout de suite puis une à chaque RenderStepped
-- (temps écoulé depuis le départ, dernière paire confirmée). nil et la raison : la scène de crochetage d'aujourd'hui.
function CinemaV29Scene.PickStart(input: PickInput): (PickState?, string?)
	local selection = CinemaV29Scene.SelectionEnabled()
	local Rendu = film("Rendu", folderFor(true, selection))
	if Rendu == nil or type(Rendu.pick) ~= "function" then
		return nil, "crochetage V29 absent"
	end
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local boxes = if assets then assets:FindFirstChild("Boxes") else nil
	if boxes == nil then
		return nil, "assets absents"
	end
	local shelf: any = input.ShelfBox
	local okPick, picked = pcall(BoxModel.Pick, boxes, if shelf ~= nil then shelf:GetAttribute(BoxModel.ZoneAttribute) else nil, input.Rarity)
	local box: Instance? = if okPick and typeof(picked) == "Instance" then picked :: any else nil
	if box == nil or not box:IsA("Model") or box:FindFirstChild("Body") == nil or box:FindFirstChild("Lid") == nil then
		return nil, "colis sans modèle"
	end
	local camera = Workspace.CurrentCamera
	local player = Players.LocalPlayer
	local gui = if player then player:FindFirstChildOfClass("PlayerGui") else nil
	local colors = if type(UnboxConfig.RevealVfx) == "table" then UnboxConfig.RevealVfx.WeightColors else nil
	if camera == nil or gui == nil or type(colors) ~= "table" or colors[1] == nil then
		return nil, "caméra, PlayerGui ou couleurs du poids absents"
	end
	warm(film("Sons"))
	preload(input.Zone, box :: Instance)
	-- L-953 Audio61 : P29 au contact du colis (PickContact), une fois, V29-Selection seulement.
	local config = if selection then bindAudio61() else nil
	local contact = contactId(config)
	local view = { parent = input.Folder, gui = gui, camera = camera, colors = colors, short = Lockpick.Short }
	local pickInput: any = { ShelfBox = box, Base = input.Base }
	if selection then
		-- L-953 V29-Selection (Raccord.md, point 2) : départ sur le vrai colis du rayon (lu avant qu'il soit caché), clone
		-- préparé à l'affichage de l'invite (Target) ; absent : le film clone le colis, comme avant.
		local okFrom, from = pcall(Rendu.capture, input.ShelfBox)
		pickInput.PickFrom = if okFrom then from else nil
		pickInput.Warm = takeTicket(box)
	end
	local okSession, made = pcall(Rendu.pick, view, pickInput, input.Reduced == true)
	local session: any = made
	if not okSession or type(session) ~= "table" then
		return nil, `crochetage V29 refusé ({tostring(session)})`
	end
	local base = math.max(if type(input.Luck) == "number" and input.Luck == input.Luck then input.Luck else 1, 1)
	local scale = input.Scale
	-- Luck montrée pour la vraie luck `luck` : celle du compteur de Reveal/Unbox pendant la série (Unbox.pickShown).
	local function shown(luck: number): number
		local okShown, value = pcall(Lockpick.OpenShown, base, luck, if scale then scale.Zone else nil)
		if okShown and type(value) == "number" then
			return value
		end
		local okPlain, plain = pcall(UnboxPlan.pickLuckShown, luck, scale)
		return if okPlain and type(plain) == "number" then plain else luck
	end
	local connection: RBXScriptConnection? = nil
	local state: PickState
	-- Cantin 18/12 (FilmEaseWalls) : entrée en fondu depuis la caméra du joueur ; murs entre la caméra et le colis en l'air.
	local entry: any = nil
	local walls: any = nil
	if easeOn() then
		entry = FilmEaseWalls.In(camera)
		local exclude: { Instance? } = { input.Folder }
		local given = input.Exclude
		if given ~= nil then
			for _, inst in given do
				table.insert(exclude, inst)
			end
		end
		walls = FilmEaseWalls.Walls({ store = input.Store, exclude = exclude })
	end
	local crateAt = input.Base.Position + Vector3.new(0, 2, 0)
	local function close()
		if state.fini then
			return
		end
		state.fini = true
		if connection then
			connection:Disconnect()
			connection = nil
		end
		local ok, err = pcall(session.close)
		if not ok then
			warn(`[CinemaV29] sortie du crochetage incomplète : {tostring(err)}`)
		end
		if walls ~= nil then
			FilmEaseWalls.Release(walls) -- passage au film (qui reprend ses murs dans la même image), annulation, fin
		end
	end
	state = ({
		fini = false,
		erreur = nil,
		ratio = 1,
		hits = 0,
		luck = shown(base),
		crate = box :: Instance,
		base = input.Base,
		shown = shown,
		fermer = close,
	} :: any) :: PickState
	local epoch = os.clock()
	local function frame()
		if state.fini then
			return
		end
		if Workspace.CurrentCamera ~= camera then
			close()
			return
		end
		local elapsed = math.max(os.clock() - epoch, 0)
		local ok, value = pcall(session.step, elapsed, state.hits, state.luck)
		if not ok then
			state.erreur = tostring(value)
			warn(`[CinemaV29] crochetage arrêté : {state.erreur}`)
			close()
			return
		elseif type(value) == "number" then
			state.ratio = value
		end
		if contact ~= nil and elapsed >= CinemaV29Scene.PickContact then
			local id = contact
			contact = nil
			local volume = sfxVolume()
			if volume > 0 and soundReady(id) then
				local sound = Instance.new("Sound")
				sound.Name = "P29"
				sound.SoundId = id
				sound.Volume = volume
				sound.Looped = false
				sound.Parent = input.Folder
				sound:Play()
				game:GetService("Debris"):AddItem(sound, 2)
			end
		end
		local shot = camera.CFrame
		if entry ~= nil then
			pcall(FilmEaseWalls.ApplyIn, entry, camera, elapsed)
		end
		if walls ~= nil then
			-- L-953 V29-Selection : la caisse là où le film la peint (session.center), sinon au-dessus du pied.
			local aim = crateAt
			if type(session.center) == "function" then
				local okCenter, center = pcall(session.center)
				if okCenter and typeof(center) == "Vector3" then
					aim = center
				end
			end
			pcall(FilmEaseWalls.Clear, walls, camera.CFrame.Position, { aimOf(shot, aim), aim })
		end
	end
	frame()
	if not state.fini then
		connection = RunService.RenderStepped:Connect(frame)
	end
	return state, nil
end

-- RevealPick confirmé : `hits` réussites, vraie luck `luck`. Seule une paire au moins aussi avancée est gardée (jamais le
-- numéro du test : les réussites viennent du serveur).
function CinemaV29Scene.PickLuck(state: PickState, luck: number, hits: number)
	if state.fini or type(luck) ~= "number" or luck ~= luck or type(hits) ~= "number" or hits < state.hits then
		return
	end
	state.hits = hits
	state.luck = state.shown(luck)
end

-- Fin du crochetage (idempotent : passage au film, annulation, fin de scène) : rend la taille du colis à ce moment.
function CinemaV29Scene.PickStop(state: PickState): number
	state.fermer()
	return state.ratio
end

-- Lecture ------------------------------------------------------------------------------------------------------------

-- fini : le film a rendu la main (fini, arrêté ou en erreur) ; v29 : marque de ce film pour RevealController ; easeOut
-- (Cantin 18/12, FilmEaseWalls) : fin normale suivie du retour en fondu, qui tient la caméra jusqu'à ce que la caméra du
-- jeu reprenne (RevealController ne repose pas la caméra d'avant le film).
export type State = { fini: boolean, erreur: string?, arrete: boolean, v29: boolean, duree: number, fermer: () -> (), easeOut: boolean? }

function CinemaV29Scene.Start(options: any): State
	local session: any = options.session
	local camera = options.view.camera
	local connection: RBXScriptConnection? = nil
	local state: State
	-- Cantin 18/12 (FilmEaseWalls) : entrée en fondu depuis la caméra du joueur (pas après un crochetage V29 : même plan).
	local ease = options.ease == true and FilmEaseWalls ~= nil
	local walls: any = if ease then options.walls else nil
	local entry: any = if ease and options.handed ~= true then FilmEaseWalls.In(camera) else nil
	local function close()
		if state.fini then
			return
		end
		state.fini = true
		if connection then
			connection:Disconnect()
			connection = nil
		end
		local ok, err = pcall(session.close)
		if not ok then
			warn(`[CinemaV29] sortie incomplète : {tostring(err)}`)
		end
	end
	state = ({ fini = false, erreur = nil, arrete = false, v29 = true, duree = session.duration, fermer = close } :: any) :: State
	local epoch = os.clock()
	local contactAt: number? = if type(options.contactAt) == "number" then options.contactAt else nil
	local function frame()
		if state.fini then
			return
		end
		if Workspace.CurrentCamera ~= camera then
			close() -- la caméra du joueur a changé : le film n'écrit plus dedans
			return
		end
		local elapsed = math.max(os.clock() - epoch, 0)
		local ok, done = pcall(session.step, elapsed)
		local at = contactAt
		if ok and at ~= nil and elapsed >= at then
			contactAt = nil -- L-953 Audio61 : P29 au contact de la chute directe, une fois
			pcall(options.onContact)
		end
		if not ok then
			state.erreur = tostring(done)
			warn(`[CinemaV29] film arrêté : {state.erreur}`)
			close()
		elseif done and ease then
			-- Fin normale : le dernier plan, puis le retour en fondu vers la caméra du jeu (murs gardés jusqu'à sa fin).
			local last, lastFov = camera.CFrame, camera.FieldOfView
			if walls ~= nil then
				walls.keep = true
			end
			close()
			local okOut, out = pcall(FilmEaseWalls.Out, {
				camera = camera,
				from = last,
				fov = lastFov,
				home = camera.CFrame, -- la caméra d'avant le film, que le film vient de rendre
				homeFov = camera.FieldOfView,
				walls = walls,
			})
			state.easeOut = okOut and out == true
			if not okOut and walls ~= nil then
				FilmEaseWalls.Release(walls)
			end
		elseif done then
			close()
		elseif ease then
			local shot = camera.CFrame
			if entry ~= nil then
				pcall(FilmEaseWalls.ApplyIn, entry, camera, elapsed)
			end
			if walls ~= nil then
				pcall(FilmEaseWalls.Clear, walls, camera.CFrame.Position, options.aims(shot), options.shelves())
			end
		end
	end
	frame() -- première image tout de suite (scène, caméra et écran posés)
	if not state.fini then
		connection = RunService.RenderStepped:Connect(frame)
	end
	return state
end

-- Arrête cette lecture tout de suite (idempotent) : caméra, champ de vision, écran, scène, sons et meubles rendus.
function CinemaV29Scene.Stop(state: State)
	if state.fini then
		return
	end
	state.arrete = true
	state.fermer()
end

return CinemaV29Scene

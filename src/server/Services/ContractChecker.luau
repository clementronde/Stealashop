--!strict
-- ContractChecker (DEV-005) : à chaque test lancé dans Studio, vérifie que la place
-- respecte le contrat entre le code et le visuel (doc, sections 2.1, 2.2, 2.4, 10.3 et
-- 10.4 ; liaison, sections 3.2 et 3.3) et écrit un rapport lisible par Clément.
--
-- Quatre sortes de lignes, toutes préfixées « [Contrat] » (à taper dans le filtre de la
-- sortie), regroupées par catégorie :
--   - problème (warn, orange) : quelque chose de livré ne respecte pas le contrat ;
--   - avertissement (warn, orange, pas compté comme un problème) : un élément facultatif du
--     contrat manque et le code se rabat sur autre chose (InfoPoint d'un magasin, L-044 ; ShopPad
--     d'un comptoir du hub, L-071) ;
--   - pas encore livré (print) : un écran, un modèle ou une animation n'existe pas encore,
--     une seule ligne pour un écran ou un modèle entièrement absent ;
--   - note (print) : ce que le vérificateur n'a pas pu contrôler.
-- Dernière ligne : « Contrat : N problème(s) » ou « Contrat : OK », suivie du nombre
-- d'avertissements et de points pas encore livrés. Zéro problème = livrable.
--
-- Ne tourne qu'en Studio, côté serveur, et ne modifie jamais rien dans la place.
-- Les noms vérifiés viennent tous de ReplicatedStorage/Shared/Contract (et du catalogue d'objets,
-- Config/Items, pour les ITM_ et leurs icônes ICON_).

local AnimationClipProvider = game:GetService("AnimationClipProvider")
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ContractFolder = Shared:WaitForChild("Contract")
local Animations = require(ContractFolder:WaitForChild("Animations"))
local Attributes = require(ContractFolder:WaitForChild("Attributes"))
local Find = require(ContractFolder:WaitForChild("Find"))
local Icons = require(ContractFolder:WaitForChild("Icons"))
local Models = require(ContractFolder:WaitForChild("Models"))
local Tags = require(ContractFolder:WaitForChild("Tags"))
local UI = require(ContractFolder:WaitForChild("UI"))
-- Catalogue d'objets : icônes attendues, une par objet, dans l'ordre du catalogue (L-055).
local Items = require(Shared:WaitForChild("Config"):WaitForChild("Items"))
-- Autres icônes lues par le code, même règle (Contract/Icons) : outils de casse (WeaponShopController,
-- L-090, `ICON_TOOL_<Id>`), batte (`ICON_TOOL_Bat`, livrée par Clément, carte Tool_Bat de l'inventaire, L-092 2a) et colis
-- (`ICON_BOX_<Tier>`, L-089 ; vague 52 : plus dans l'inventaire ni la barre, seulement le repli de
-- UI_Escape.BoxIcon, a154).
local Tools = require(Shared:WaitForChild("Config"):WaitForChild("Tools"))
-- L-993 (23/12) : icônes des armes des zones 8 à 12, acceptées avant l'ouverture de leur zone.
local OTHER_ICON_IDS: { string } = { "TOOL_Bat", "BOX_Standard", "BOX_Premium", "BOX_Luxe", "TOOL_FishBone", "TOOL_SailAxe", "TOOL_GoldKhopesh", "TOOL_MorningStar", "TOOL_GoldTrident" }
-- Icônes de colis par rareté (a79, L-097 point 3 : ICON_BOX_<Rareté>, sinon ICON_BOX_<Tier>), de Common à
-- Divine (Config/Rarities, L-106).
local Rarities = require(Shared:WaitForChild("Config"):WaitForChild("Rarities"))
-- L-771 (12/12) : zones allumées (Config/Zones : 6, 7 avec Features.Zone7). Un exemplaire d'un tag par zone (NPCStore,
-- ZoneGate) d'une zone préparée mais pas encore allumée (Zone = 7, interrupteur éteint) n'est pas compté : Clément pose la
-- zone 7 avant qu'on l'allume, sans ligne rouge. Module absent (bancs) : 6.
local ZONE_COUNT: number = (function(): number
	local module = Shared:WaitForChild("Config"):FindFirstChild("Zones")
	if module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" and #result > 0 then
			return #result
		end
	end
	return 6
end)()
for _, rarity in Rarities.List do
	table.insert(OTHER_ICON_IDS, "BOX_" .. rarity.Id)
end
-- L-1034 (24/12) : icônes des armes neuves des zones 7 à 12, acceptées avant leur modèle et leur zone.
for _, weapon in Animations.ZoneWeapons3 do
	table.insert(OTHER_ICON_IDS, "TOOL_" .. weapon.Id)
end
-- Vague 56 (a181, L-171) : icônes de boutique des traînées et des auras (AuraShopController) : ICON_Trail_<Nom> et
-- ICON_Aura_<Nom>, <Nom> = Texture de Config/Cosmetics sans « FX_<Kind>_ ». Pas des objets du catalogue.
local Cosmetics = require(Shared:WaitForChild("Config"):WaitForChild("Cosmetics"))
for _, list in { Cosmetics.Auras, Cosmetics.Trails } do
	for _, def in list do
		local texture: string = def.Texture
		table.insert(OTHER_ICON_IDS, if string.sub(texture, 1, 3) == "FX_" then string.sub(texture, 4) else texture)
	end
end
-- Vague 63 (a210, L-206) : en plus, tout nom qui commence par ICON_Aura_ ou ICON_Trail_ est une icône de boutique (les
-- 8 icônes d'auras de L-179 avant Features.NewAuras comprises) : jamais « hors catalogue », seulement un Decal.
-- L-864 : de même ICON_SKILL_ (tuiles de l'arbre, BoxLuck, OfflineTime) et ICON_WHEEL_ (segments de la roue).
local SHOP_ICON_PREFIXES: { string } = { "ICON_Aura_", "ICON_Trail_", "ICON_SKILL_", "ICON_WHEEL_" }
-- Modèle du vigile de nuit (Assets/Guards/NightGuard, nom lu aussi par GuardService) : sa liste
-- d'animations a Arrest en plus (Animations.NightGuard, L-076).
local NIGHT_GUARD_NAME = "NightGuard"
-- a539 (L-506) : gardes de boutique (Contract/Models.ShopGuards), vérifiés avec Animations.ShopGuard, pas les vigiles.
local SHOP_GUARD_NAMES: { string } = Models.ShopGuards.Names or { "NPC_Bodyguard", "NPC_DoorGuard" }
-- Témoins de Clément (Map/Zone_<n>/Witnesses/NPC_Witness_Z<n>_0<k>, L-111) : leur liste est Animations.Witness.
local WITNESS_PREFIX = "NPC_Witness"
-- Foule de Clément (Assets/Crowd/Models/NPC_Crowd_01 à _12, L-223) : leur liste est Animations.Crowd.
local CROWD_PREFIX = "NPC_Crowd"
-- 01/12 (L-585, L-587) : passants de Clément (Assets/Passersby/Models/NPC_Passerby_Z<n>_<NN>) : Animations.Passerby.
local PASSERBY_PREFIX = "NPC_Passerby"

type Anim = typeof(Animations.Player[1])
type Part = typeof(Models.Store.Parts[1])
type ModelSpec = typeof(Models.Store)
type Screen = typeof(UI.Screens[1])

type Kind = "problem" | "warning" | "pending" | "note"
type Line = { kind: Kind, text: string }
type Job = { shown: string, id: string, spec: Anim }
type ClipResult = { ok: boolean, value: any }

local ContractChecker = {}
-- Démarre avant les autres services : la place est lue telle que Clément l'a livrée.
ContractChecker.Priority = 1

local PREFIX = "[Contrat]"
local CATEGORIES = { "Tags", "Magasins PNJ", "Parcelles", "Boutiques d'achat", "Hub", "UI", "Billboards", "Animations", "Objets", "Événements", "Scripts" }
local INBOX_NAME = "_INBOX_CLEMENT" -- livraisons : vérifiées, mais pas comptées dans la map
local SANDBOX_NAME = "_SANDBOX_IRONIX" -- tests d'Ironix : ignorés
-- a436 (check-up a417 I12) : « dans la map jouée », règle commune à tout le code (hors des dossiers de travail en « _ »).
local inMap = Find.inMap

-- Lecture du contenu des animations (priorité, boucle, marqueur) par AnimationClipProvider.
-- À passer à false si cette lecture ne marche pas côté serveur.
local CHECK_ANIMATION_CONTENT = true
local CLIP_TIMEOUT = 20 -- secondes d'attente au plus pour lire toutes les animations
local LIST_MAX = 6 -- noms affichés au plus dans une liste « pas encore livrés »
local MISSING_PER_LINE = 3 -- au-delà, les manques d'un même modèle tiennent sur une ligne
-- Règle des jambes (29/11) : une animation UpperBodyOnly au contrat 2.4 (CarryIdle, CarryRun, HoldItem) n'a aucune Pose
-- de jambe de poids > 0. Ordre du rapport : celui-ci.
local LEG_JOINTS = { "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot" }

-- Reconnaître un vendeur d'un vigile : nom du modèle, sinon place sous une boutique.
local VENDOR_WORDS = { "vendeur", "vendor", "seller", "shopkeeper", "noob" } -- noob du hub (a160) : Idle et Wave, comme un vendeur
local GUARD_WORDS = { "vigile", "guard" }
local VENDOR_SHOP_TAGS = { "WeaponShop", "AuraShop", "RobuxShop" }

local CLASS_LABELS: { [string]: string } = {
	GuiButton = "bouton (TextButton ou ImageButton)",
}

local RESERVED: { [string]: boolean } = {}
for _, name in UI.ReservedNames do
	RESERVED[name] = true
end

-- État d'une vérification, remis à zéro par run().
local lines: { [string]: { Line } } = {}
local counts: { [string]: number } = { problem = 0, warning = 0, pending = 0, note = 0 }
local indexCache: { [Instance]: { [string]: { Instance } } } = {}
local contractModels: { [Instance]: boolean } = {}
-- Clips déjà lus dans cette session (ce serveur de Play), par AnimationId : un 2e passage du vérificateur ne relit pas un
-- Id déjà lu. Seulement les lectures réussies et non vides (une 1re lecture rend parfois une animation vide). Pas remis à
-- zéro par run(). Une nouvelle version d'une animation = un nouvel AnimationId (contrat 2.4), donc un clip relu. Cache de
-- session et non attribut sur l'objet Animation : un attribut posé en Play disparaît à l'arrêt du Play (la place jouée
-- est une copie), et l'objet est à Clément (Assets) ; ni l'un ni l'autre ne survit d'un Play à l'autre.
local clipCache: { [string]: ClipResult } = {}
local assetRoots: { Instance } = {}
local inbox: Instance? = nil
local sandbox: Instance? = nil

-- Rapport ---------------------------------------------------------------------

local function add(kind: Kind, category: string, text: string)
	local list = lines[category] or {}
	lines[category] = list
	table.insert(list, { kind = kind, text = text })
	counts[kind] += 1
end

local function problem(category: string, text: string)
	add("problem", category, text)
end

local function warning(category: string, text: string)
	add("warning", category, text)
end

local function pending(category: string, text: string)
	add("pending", category, text)
end

local function note(category: string, text: string)
	add("note", category, text)
end

local function printReport()
	print(`{PREFIX} Vérification du contrat code ↔ visuel (doc 2.1, 2.2, 2.4, 10.4 ; liaison 3.2, 3.3)`)
	for _, category in CATEGORIES do
		local list = lines[category]
		if list then
			for _, kind in { "problem", "warning", "pending", "note" } :: { Kind } do
				for _, line in list do
					if line.kind == kind then
						local text = `{PREFIX} {category} · {line.text}`
						if kind == "problem" or kind == "warning" then
							warn(text)
						else
							print(text)
						end
					end
				end
			end
		end
	end
	local warnings = if counts.warning > 0 then ` · {counts.warning} avertissement(s)` else ""
	local later = if counts.pending > 0 then ` · {counts.pending} point(s) pas encore livré(s)` else ""
	if counts.problem > 0 then
		warn(`{PREFIX} Contrat : {counts.problem} problème(s){warnings}{later}`)
	else
		print(`{PREFIX} Contrat : OK{warnings}{later}`)
	end
end

-- Outils ----------------------------------------------------------------------

-- Nom sans casse ni ponctuation, pour reconnaître une faute de frappe.
local function normalize(name: string): string
	return (string.gsub(string.lower(name), "[^%w]", ""))
end

local function listNames(names: { string }): string
	if #names <= LIST_MAX then
		return table.concat(names, ", ")
	end
	return `{table.concat(names, ", ", 1, LIST_MAX)}… ({#names} en tout)`
end

local function startsWith(text: string, prefix: string): boolean
	return string.sub(text, 1, #prefix) == prefix
end

local function isInside(inst: Instance, folder: Instance?): boolean
	return folder ~= nil and inst:IsDescendantOf(folder)
end

local function isCharacter(inst: Instance): boolean
	for _, player in Players:GetPlayers() do
		local character = player.Character
		if character and (inst == character or inst:IsDescendantOf(character)) then
			return true
		end
	end
	return false
end

-- Fait partie de la place livrée (Workspace ou Assets), hors bac à sable et personnages.
local function isScanned(inst: Instance): boolean
	if isInside(inst, sandbox) then
		return false
	end
	if inst:IsDescendantOf(Workspace) then
		return not isCharacter(inst)
	end
	for _, root in assetRoots do
		if inst:IsDescendantOf(root) then
			return true
		end
	end
	return false
end

-- Suit un chemin d'enfants directs depuis `root`.
local function walk(root: Instance, segments: { string }): Instance?
	local current: Instance? = root
	for _, segment in segments do
		current = if current then current:FindFirstChild(segment) else nil
	end
	return current
end

-- a42 : `inst` est-il dans un personnage rangé sous `root` (un Model avec un Humanoid, comme les
-- conducteurs du camion, L-071) ? Les pièces d'un rig R15 (son Motor6D « Root »…) ne sont pas des
-- éléments du modèle qui le contient.
local function insideNestedRig(inst: Instance, root: Instance): boolean
	local parent = inst.Parent
	while parent and parent ~= root do
		if parent:IsA("Model") and parent:FindFirstChildOfClass("Humanoid") then
			return true
		end
		parent = parent.Parent
	end
	return false
end

-- Index nom → descendants de `root`, calculé une fois par vérification.
local function indexOf(root: Instance): { [string]: { Instance } }
	local cached = indexCache[root]
	if cached then
		return cached
	end
	local index: { [string]: { Instance } } = {}
	for _, descendant in root:GetDescendants() do
		if insideNestedRig(descendant, root) then
			continue -- a42 : pièces d'un conducteur
		end
		local list = index[descendant.Name] or {}
		index[descendant.Name] = list
		table.insert(list, descendant)
	end
	indexCache[root] = index
	return index
end

-- Une clé de `names` qui ne diffère de `name` que par la casse ou la ponctuation.
local function nearName(names: { [string]: any }, name: string): string?
	local target = normalize(name)
	for candidate in names do
		if candidate ~= name and normalize(candidate) == target then
			return candidate
		end
	end
	return nil
end

local function hint(near: string?, name: string): string
	return if near then ` (« {near} » trouvé : le renommer en {name})` else ""
end

local function hasTagInside(inst: Instance, tag: string): boolean
	if inst:HasTag(tag) then
		return true
	end
	for _, descendant in inst:GetDescendants() do
		if descendant:HasTag(tag) then
			return true
		end
	end
	return false
end

local function hasTaggedAncestor(inst: Instance, tags: { string }): boolean
	local parent = inst.Parent
	while parent and parent ~= game do
		for _, tag in tags do
			if parent:HasTag(tag) then
				return true
			end
		end
		parent = parent.Parent
	end
	return false
end

-- Tags et attributs -----------------------------------------------------------

local function checkAttributes(scanned: { Instance })
	local zone = Attributes.Zone
	for _, inst in scanned do
		local zoneValue = inst:GetAttribute(zone.Name)
		if zoneValue ~= nil then
			if type(zoneValue) ~= "number" then
				problem(
					"Tags",
					`{inst:GetFullName()} : attribut Zone de type {typeof(zoneValue)}, attendu un nombre (number) de {zone.Min} à {zone.Max}`
				)
			elseif zoneValue % 1 ~= 0 or zoneValue < zone.Min or zoneValue > zone.Max then
				problem("Tags", `{inst:GetFullName()} : Zone = {zoneValue}, attendu un entier de {zone.Min} à {zone.Max}`)
			end
		end
		local itemId = inst:GetAttribute(Attributes.ItemId.Name)
		if itemId ~= nil and (type(itemId) ~= "string" or itemId == "") then
			problem("Objets", `{inst:GetFullName()} : attribut ItemId vide ou qui n'est pas un texte`)
		end
	end
	-- a436 (check-up a417 P4) : attributs retirés du contrat (Contract/Attributes.Retired, ex. Tier) encore posés sur un
	-- objet de la map jouée : orange, une ligne par attribut (le code ne les lit plus sur la map).
	local retired = (Attributes :: any).Retired
	if type(retired) ~= "table" then
		return -- contrat d'avant a436 (bancs)
	end
	local names: { string } = {}
	for name in retired do
		table.insert(names, name)
	end
	table.sort(names)
	for _, name in names do
		local found: { string } = {}
		for _, inst in scanned do
			if inst:GetAttribute(name) ~= nil and inMap(inst) then
				table.insert(found, inst:GetFullName())
			end
		end
		if #found > 0 then
			warning("Objets", `Attribut {name} encore posé sur {#found} objet(s) de la map, plus au contrat ({retired[name]}) : à retirer : {listNames(found)}`)
		end
	end
end

-- Parcelles : chacune porte un PlotIndex entier de 1 à 6, chaque numéro une seule fois
-- (liaison L-015 et L-017). Les parcelles hors de la map jouée (inbox, dossiers de travail en « _ ») sont ignorées.
local function checkPlotIndex()
	local spec = Attributes.PlotIndex
	local byIndex: { [number]: { string } } = {}
	for _, plot in CollectionService:GetTagged("PlayerPlot") do
		if not inMap(plot) then -- a436 : hors de la map jouée (dossiers de travail en « _ » compris)
			continue
		end
		local value = plot:GetAttribute(spec.Name)
		if value == nil then
			problem("Parcelles", `{plot:GetFullName()} : attribut {spec.Name} manquant (entier de {spec.Min} à {spec.Max}, le numéro écrit sur la parcelle)`)
		elseif type(value) ~= "number" or value % 1 ~= 0 or value < spec.Min or value > spec.Max then
			problem("Parcelles", `{plot:GetFullName()} : {spec.Name} = {tostring(value)}, attendu un entier de {spec.Min} à {spec.Max}`)
		else
			local list = byIndex[value] or {}
			table.insert(list, plot:GetFullName())
			byIndex[value] = list
		end
	end
	for index, list in byIndex do
		if #list > 1 then
			problem("Parcelles", `{spec.Name} = {index} posé sur {#list} parcelles (une seule attendue) : {table.concat(list, ", ")}`)
		end
	end
	-- L-174 : AssignOrder facultatif (orange), l'ordre des PlotIndex sert de secours.
	local order = Attributes.AssignOrder
	for _, plot in CollectionService:GetTagged("PlayerPlot") do
		if not inMap(plot) then -- a436 : hors de la map jouée (dossiers de travail en « _ » compris)
			continue
		end
		local value = plot:GetAttribute(order.Name)
		if value == nil then
			pending("Parcelles", `{plot:GetFullName()} : attribut {order.Name} absent (facultatif, entier de {order.Min} à {order.Max}, L-174 ; ordre des {spec.Name} en secours)`)
		elseif type(value) ~= "number" or value % 1 ~= 0 or value < order.Min or value > order.Max then
			warning("Parcelles", `{plot:GetFullName()} : {order.Name} = {tostring(value)}, attendu un entier de {order.Min} à {order.Max}`)
		end
	end
end

-- a280 (vague GC2, lot C ; L-277, règle de L-294) : chaque Model Floor_2 (2e étage, Contract/Models.Floor2 pour ses
-- places) : DisplaySlot_39 et _40 plus lus (8 places depuis L-294, orange) ; rangé dans le gabarit PLOT_Shop ou dans une
-- boutique PlayerPlot, sinon le code ne le lit pas (orange). Gabarit PLOT_Shop : looks Look_0 à Look_5 facultatifs
-- (orange s'ils manquent, L-294 Q3). Attribut HideFromSkill (Contract/Attributes, ShopWallsService) sur toute pièce :
-- "<Id>" ou "<Id> <niveau>" d'une compétence de Config/SkillTree, sinon orange (la pièce est laissée telle quelle).
local function checkFloor2(scanned: { Instance })
	local floorSpec = (Models :: any).Floor2
	local hideSpec = (Attributes :: any).HideFromSkill
	if floorSpec == nil or hideSpec == nil then
		return -- contrat d'avant a280
	end
	local names: { string } = floorSpec.Names
	local skills = require(Shared:WaitForChild("Config"):WaitForChild("SkillTree")) :: any
	for _, inst in scanned do
		local hide = inst:GetAttribute(hideSpec.Name)
		if hide ~= nil then
			local id = string.match(if type(hide) == "string" then hide else "", "^%s*(%w+)%s*%d*%s*$")
			if id == nil or skills.ById[id] == nil then
				warning("Parcelles", `{inst:GetFullName()} : {hideSpec.Name} = « {tostring(hide)} », attendu "<Id>" ou "<Id> <niveau>" d'une compétence (ex. "GlassThickness 2", L-294)`)
			end
		end
		if inst.Name == "PLOT_Shop" and inst:IsA("Model") then
			local missing: { string } = {}
			for n = 0, 5 do
				if inst:FindFirstChild(`Look_{n}`, true) == nil then
					table.insert(missing, `Look_{n}`)
				end
			end
			if #missing > 0 then
				warning("Parcelles", `{inst:GetFullName()} : {table.concat(missing, ", ")} introuvable(s) (facultatifs : looks de résistance, L-294)`)
			end
		end
		if not (inst:IsA("PVInstance") or inst:IsA("Folder")) or not table.find(names, inst.Name) then
			continue
		end
		local label = inst:GetFullName()
		for _, index in { 39, 40 } do
			if inst:FindFirstChild(string.format("DisplaySlot_%02d", index), true) then
				warning("Parcelles", `{label} : DisplaySlot_{index} n'est plus lu (8 places à l'étage, DisplaySlot_31 à _38, L-294)`)
			end
		end
		local parent = inst.Parent
		local inPlot = false
		while parent and parent ~= game do
			if parent.Name == "PLOT_Shop" or parent:HasTag("PlayerPlot") then
				inPlot = true
				break
			end
			parent = parent.Parent
		end
		if not inPlot then
			warning("Parcelles", `{label} : ni dans le gabarit PLOT_Shop ni dans une boutique PlayerPlot : le code ne le lit pas (L-277)`)
		end
	end
end

-- a315 (L-291) : vitres des boutiques de joueurs (Contract/Models.ShopGlass), lues par GlassThrowService. Contrat voulu,
-- pas encore livré : tout est en orange (jamais un problème). Sans aucune vitre taguée dans une boutique, le code se
-- rabat sur les noms Pane_* (une ligne « pas encore livré ») ; vitre taguée sans GlassSide : idem (côté déduit) ;
-- GlassSide faux ou tag sur autre chose qu'une pièce : avertissement.
local function checkShopGlass()
	local spec = (Models :: any).ShopGlass
	local side = (Attributes :: any).GlassSide
	if type(spec) ~= "table" or type(side) ~= "table" then
		return -- ancien Contract (bancs)
	end
	local untagged: { string } = {}
	local noSide = 0
	for _, plot in CollectionService:GetTagged("PlayerPlot") do
		if not inMap(plot) then -- a436 : hors de la map jouée (dossiers de travail en « _ » compris)
			continue
		end
		local tagged = 0
		for _, inst in CollectionService:GetTagged(spec.Tag) do
			if not inst:IsDescendantOf(plot) then
				continue
			end
			if not inst:IsA("BasePart") then
				warning("Parcelles", `{inst:GetFullName()} : tag {spec.Tag} sur un {inst.ClassName}, attendu sur la pièce de verre (L-291)`)
				continue
			end
			tagged += 1
			local value = inst:GetAttribute(side.Name)
			if value == nil then
				noSide += 1
			elseif type(value) ~= "string" or table.find(side.Values, value) == nil then
				warning("Parcelles", `{inst:GetFullName()} : {side.Name} = {tostring(value)}, attendu {table.concat(side.Values, ", ")}`)
			end
		end
		if tagged == 0 then
			local named = 0
			for _, inst in plot:GetDescendants() do
				if inst:IsA("BasePart") and startsWith(inst.Name, spec.NamePrefix) then
					named += 1
				end
			end
			if named > 0 then
				table.insert(untagged, plot.Name)
			end
		end
	end
	if #untagged > 0 then
		pending("Parcelles", `Vitres pas encore taguées {spec.Tag} (repli par nom {spec.NamePrefix}*, L-291) : {listNames(untagged)}`)
	end
	if noSide > 0 then
		pending("Parcelles", `{noSide} vitre(s) {spec.Tag} sans attribut {side.Name} (côté déduit du nom ou de la place, L-291)`)
	end
end

-- Cantin 09/12 (Features.NightRoutes) : attributs facultatifs des points NightPatrol (Contract/Attributes.NightPatrol) :
-- Route, Mode, Pause, Look. Absents : rien (la ronde d'avant) ; valeur fausse : orange, jamais rouge.
local function checkNightRoutes()
	local spec = (Attributes :: any).NightPatrol
	if type(spec) ~= "table" then
		return -- ancien Contract (bancs)
	end
	local routes: { [string]: boolean } = {}
	local count = 0
	for _, inst in CollectionService:GetTagged("NightPatrol") do
		if not inMap(inst) then
			continue
		end
		local label = inst:GetFullName()
		local route = inst:GetAttribute(spec.Route.Name)
		if route ~= nil then
			if type(route) ~= "string" or route == "" then
				warning("Tags", `{label} : {spec.Route.Name} = {tostring(route)}, attendu un texte non vide (nom de la ronde)`)
			else
				local key = `{tostring(inst:GetAttribute(Attributes.Zone.Name))}/{route}`
				if not routes[key] then
					routes[key] = true
					count += 1
				end
			end
		end
		local mode = inst:GetAttribute(spec.Mode.Name)
		if mode ~= nil and (type(mode) ~= "string" or table.find(spec.Mode.Values, mode) == nil) then
			warning("Tags", `{label} : {spec.Mode.Name} = {tostring(mode)}, attendu {table.concat(spec.Mode.Values, ", ")}`)
		end
		local pause = inst:GetAttribute(spec.Pause.Name)
		if pause ~= nil and (type(pause) ~= "number" or pause ~= pause or pause < spec.Pause.Min or pause > spec.Pause.Max) then
			warning("Tags", `{label} : {spec.Pause.Name} = {tostring(pause)}, attendu un nombre de {spec.Pause.Min} à {spec.Pause.Max} (s)`)
		end
		local look = inst:GetAttribute(spec.Look.Name)
		if look ~= nil and (type(look) ~= "number" or look ~= look or math.abs(look) == math.huge) then
			warning("Tags", `{label} : {spec.Look.Name} = {tostring(look)}, attendu un nombre (degrés, Orientation Y)`)
		end
	end
	if count > 0 then
		note("Tags", `Rondes nommées des vigiles de nuit (attribut Route) : {count} route(s)`)
	end
end

-- L-1019 : objets des zones allumées encore dans ServerStorage/_ZonesAVenir, par tag voulu (TagsAPoser). En jeu, ils sont
-- déjà dans la map : table vide. ZoneMapService absent ou en erreur (bancs) : table vide.
local function waitingTags(): { [string]: { Instance } }
	local byTag: { [string]: { Instance } } = {}
	local parent = script.Parent
	local module = if parent then parent:FindFirstChild("ZoneMapService") else nil
	if module == nil then
		return byTag
	end
	local ok, ZoneMap = pcall(require, module :: any)
	if not ok or type(ZoneMap) ~= "table" then
		return byTag
	end
	for value = 7, ZONE_COUNT do
		local root: Instance? = (ZoneMap :: any).Waiting(value)
		if root then
			note("Tags", `zone {value} allumée, encore rangée ({root:GetFullName()}) : posée dans la map au démarrage du serveur, comptée ici`)
			for _, inst in root:GetDescendants() do
				for _, tag in (ZoneMap :: any).TagsOf(inst) do
					local list = byTag[tag] or {}
					byTag[tag] = list
					table.insert(list, inst)
				end
			end
		end
	end
	return byTag
end

-- L-1017 : attribut facultatif GuardModel d'un magasin PNJ (GuardService._StoreTemplate) : un modèle d'Assets/Guards avec
-- Humanoid et HumanoidRootPart. Sinon une seule ligne orange, tous magasins compris : ils gardent le vigile de leur zone.
local function checkGuardModels()
	local spec = (Attributes :: any).GuardModel
	if type(spec) ~= "table" then
		return -- ancien Contract (bancs)
	end
	local function usable(name: any): boolean
		for _, root in assetRoots do
			local folder = root:FindFirstChild("Guards")
			local model = if folder and type(name) == "string" then folder:FindFirstChild(name) else nil
			if model and model:IsA("Model") and model:FindFirstChildOfClass("Humanoid") then
				local part = model:FindFirstChild("HumanoidRootPart")
				return part ~= nil and part:IsA("BasePart") -- le premier trouvé, comme GuardService
			end
		end
		return false
	end
	local wrong: { string } = {}
	for _, store in CollectionService:GetTagged("NPCStore") do
		local name = store:GetAttribute(spec.Name)
		if name ~= nil and inMap(store) and not usable(name) then
			table.insert(wrong, `{store.Name} = « {tostring(name)} »`)
		end
	end
	if #wrong > 0 then
		table.sort(wrong)
		warning("Magasins PNJ", `Attribut {spec.Name} sans modèle utilisable dans Assets/Guards (Humanoid et HumanoidRootPart) : vigile de la zone gardé : {table.concat(wrong, ", ")}`)
	end
end

local function checkTags()
	local zone = Attributes.Zone
	local known: { [string]: string } = {}
	local absent: { string } = {}
	local waiting = waitingTags()
	for _, spec in Tags.List do
		known[normalize(spec.Tag)] = spec.Tag
		local live: { Instance } = {}
		local inInbox = 0
		local inWork = 0 -- a436 : dans un autre dossier de travail en « _ » (vitrine, prototypes…), pas compté
		local inLater = 0 -- L-771 : zone préparée, pas encore allumée (Zone > ZONE_COUNT), pas comptée
		for _, inst in CollectionService:GetTagged(spec.Tag) do
			if isInside(inst, sandbox) or not inst:IsDescendantOf(Workspace) then
				continue -- un modèle rangé dans Assets n'est pas dans la map
			end
			if isInside(inst, inbox) then
				inInbox += 1
			elseif inMap(inst) then
				local zoneOf = if spec.PerZone then inst:GetAttribute(zone.Name) else nil
				if type(zoneOf) == "number" and zoneOf > ZONE_COUNT and zoneOf <= zone.Max then
					inLater += 1
					continue
				end
				table.insert(live, inst)
			else
				inWork += 1
				continue -- a436 : copie de travail, jamais lue par le jeu (pas d'erreur rouge)
			end
			if spec.NeedsZone and inst:GetAttribute(zone.Name) == nil then
				problem(
					"Tags",
					`{inst:GetFullName()} : attribut Zone manquant (tag {spec.Tag}, entier de {zone.Min} à {zone.Max})`
				)
			end
		end

		-- L-1019 : contrôle lancé en Edit, zone allumée encore rangée (ZoneMapService ne la pose qu'au démarrage du serveur).
		local stored = waiting[spec.Tag]
		if stored then
			table.move(stored, 1, #stored, #live + 1, live)
		end

		local n = #live
		-- L-771 : un tag par zone attend PerZone exemplaires par zone allumée (12 magasins et 6 arches avec 6 zones).
		local count = if spec.PerZone and spec.Count then spec.PerZone * ZONE_COUNT else spec.Count
		local inboxText = if inInbox > 0 then `, + {inInbox} dans {INBOX_NAME} (non compté)` else ""
		if inLater > 0 then
			inboxText ..= `, + {inLater} d'une zone pas encore allumée (non compté)`
		end
		if inWork > 0 then
			inboxText ..= `, + {inWork} dans un dossier de travail en « _ » (non compté)`
		end
		if n == 0 and inInbox == 0 and inWork == 0 then
			table.insert(absent, if count then `{spec.Tag} ({count})` else spec.Tag)
		elseif count and n > count then
			problem("Tags", `Tag {spec.Tag} ({spec.For}) : {n} posés dans la map, {count} attendu(s)`)
		elseif count and n < count then
			pending("Tags", `Tag {spec.Tag} ({spec.For}) : {n} sur {count} posé(s) dans la map{inboxText}`)
		elseif n == 0 then
			pending("Tags", `Tag {spec.Tag} ({spec.For}) : aucun posé dans la map{inboxText}`)
		end

		local perZone = spec.PerZone
		if perZone then
			local byZone: { [number]: number } = {}
			for _, inst in live do
				local value = inst:GetAttribute(zone.Name)
				if type(value) == "number" then
					byZone[value] = (byZone[value] or 0) + 1
				end
			end
			for value = zone.Min, zone.Max do
				local c = byZone[value] or 0
				if c > perZone then
					problem("Tags", `Tag {spec.Tag} : {c} avec Zone = {value}, {perZone} attendu(s) par zone`)
				end
			end
		end
	end
	if #absent > 0 then
		pending("Tags", `Tags pas encore posés dans la map (nombre attendu) : {table.concat(absent, ", ")}`)
	end

	-- Tag mal écrit : même nom à la casse ou à la ponctuation près.
	for _, tag in CollectionService:GetAllTags() do
		local exact = known[normalize(tag)]
		if exact and exact ~= tag then
			local n = #CollectionService:GetTagged(tag)
			problem("Tags", `Tag « {tag} » posé sur {n} objet(s) : le nom exact du contrat est {exact}`)
		end
	end

	-- a436 (check-up a417 P4) : tags posés dans la map jouée qui ne sont ni au contrat ni posés par le code
	-- (Contract/Tags.CodeTags). Un tag retiré du contrat (Tags.Retired : Bench, CashPad) : une ligne orange chacun, à
	-- retirer quand Clément veut. Les autres : une ligne orange « inconnus » (à retirer, ou à annoncer dans la liaison
	-- s'il doit servir). Un tag de travail dont le nom commence par « _ » : une note seulement. Jamais un problème ; ce
	-- qui n'est posé que dans les dossiers de travail ou dans Assets est ignoré.
	local codeTags = (Tags :: any).CodeTags
	local retiredTags = (Tags :: any).Retired
	if type(codeTags) ~= "table" or type(retiredTags) ~= "table" then
		return -- contrat d'avant a436 (bancs)
	end
	local skip: { [string]: boolean } = {}
	for _, tag in codeTags do
		skip[tag] = true
	end
	local unknown: { string } = {}
	local work: { string } = {}
	local all = CollectionService:GetAllTags()
	table.sort(all)
	for _, tag in all do
		if known[normalize(tag)] or skip[tag] then
			continue -- au contrat (ou mal écrit, déjà signalé), ou posé par le code
		end
		local n = 0
		for _, inst in CollectionService:GetTagged(tag) do
			if inMap(inst) then
				n += 1
			end
		end
		if n == 0 then
			continue
		end
		local why = retiredTags[tag]
		if why then
			warning("Tags", `Tag {tag} encore posé sur {n} objet(s) de la map, plus au contrat ({why}) : à retirer`)
		elseif startsWith(tag, "_") then
			table.insert(work, `{tag} ({n})`)
		else
			table.insert(unknown, `{tag} ({n})`)
		end
	end
	if #unknown > 0 then
		warning("Tags", `Tags inconnus du contrat posés dans la map (nombre d'objets), ni au contrat ni lus par le code : à retirer, ou à annoncer dans la liaison s'ils doivent servir : {listNames(unknown)}`)
	end
	if #work > 0 then
		note("Tags", `Tags de travail en « _ » posés dans la map (pas lus par le jeu) : {listNames(work)}`)
	end
end

-- Modèles (10.4) ---------------------------------------------------------------

local function seriesName(part: Part, i: number): string
	return string.format(part.Name, i)
end

local function hasAnyPart(root: Instance, parts: { Part }): boolean
	local index = indexOf(root)
	for _, part in parts do
		local from = part.From
		if part.Silent then
			continue -- L-086 : un élément sur le départ ne fait pas d'un bloc un modèle livré
		end
		if from then
			for i = from, part.To or from do
				if index[seriesName(part, i)] then
					return true
				end
			end
		elseif index[part.Name] then
			return true
		end
	end
	return false
end

local checkParts: (category: string, root: Instance, label: string, parts: { Part }) -> ()

-- Vague 42 (InBounds) : position de l'élément, et s'il est dans la boîte englobante de `root`.
local function inBoundsOf(root: Instance, inst: Instance): boolean
	local position: Vector3? = nil
	if inst:IsA("Attachment") then
		position = (inst :: Attachment).WorldPosition
	elseif inst:IsA("PVInstance") then
		position = (inst :: PVInstance):GetPivot().Position
	end
	if position == nil or not (root:IsA("Model") or root:IsA("BasePart")) then
		return true -- rien à mesurer
	end
	local cframe: CFrame, size: Vector3
	if root:IsA("Model") then
		cframe, size = (root :: Model):GetBoundingBox()
	else
		cframe, size = (root :: BasePart).CFrame, (root :: BasePart).Size
	end
	local p = cframe:PointToObjectSpace(position :: Vector3)
	local margin = 1e-3
	return math.abs(p.X) <= size.X / 2 + margin and math.abs(p.Y) <= size.Y / 2 + margin and math.abs(p.Z) <= size.Z / 2 + margin
end

local function checkFound(category: string, inst: Instance, shown: string, part: Part, root: Instance)
	if part.InBounds and not inBoundsOf(root, inst) then
		warning(category, `{shown} est hors de la boîte du modèle : il doit être à l'intérieur`)
	end
	local class = part.Class
	if class and not inst:IsA(class) then
		problem(category, `{shown} doit être un {class} (trouvé : {inst.ClassName})`)
	end
	if part.Invisible and inst:IsA("BasePart") and (inst :: BasePart).Transparency < 1 then
		problem(category, `{shown} doit être invisible (Transparency = 1)`)
	end
	local tag = part.Tag
	if tag and not hasTagInside(inst, tag) then
		problem(category, `{shown} : tag {tag} manquant (sur lui ou une de ses pièces)`)
	end
	local inside = part.Inside
	if inside then
		checkParts(category, inst, shown, inside)
	end
end

-- Série numérotée (ShelfSlot_01 à _10…). Renvoie « ShelfSlot_01 à ShelfSlot_10 » quand
-- toute la série obligatoire manque, pour le regrouper avec les autres manques du modèle.
local function checkSeries(category: string, root: Instance, label: string, part: Part): string?
	local index = indexOf(root)
	local from = part.From or 1
	local to = part.To or from
	local min = part.Min or to
	if part.Silent then
		min = from - 1 -- L-086 : aucun numéro obligatoire, rien d'écrit s'ils manquent
	end
	local missing: { string } = {}
	for i = from, to do
		local name = seriesName(part, i)
		local found = index[name]
		if found == nil then
			if i <= min then
				table.insert(missing, name)
			end
		else
			if #found > 1 then
				problem(category, `{label} : {#found} éléments nommés {name}, un seul attendu`)
			end
			checkFound(category, found[1], `{label}.{name}`, part, root)
		end
	end

	local noteText = if part.Note then ` ({part.Note})` else ""
	if #missing > 0 and part.Optional then
		-- Vague 42 : série facultative, le code a un repli : un avertissement (orange), jamais un problème.
		local whole = #missing == min - from + 1
		local names = if whole then `{seriesName(part, from)} à {seriesName(part, min)}` else listNames(missing)
		warning(category, `{label} : {names} introuvable(s){noteText}`)
	elseif #missing > 0 and #missing == min - from + 1 then
		return `{seriesName(part, from)} à {seriesName(part, min)}`
	elseif #missing > 0 then
		problem(category, `{label} : {listNames(missing)} introuvable(s){noteText}`)
	end

	return nil
end

-- Écrit les manques d'un même modèle ou écran : une ligne chacun, ou une seule ligne
-- quand ils sont nombreux. Un manque au pluriel est une série entière.
type Missing = { name: string, detail: string, plural: boolean }

local function reportMissing(category: string, label: string, missing: { Missing })
	if #missing > MISSING_PER_LINE then
		local texts: { string } = {}
		for _, entry in missing do
			table.insert(texts, entry.name .. entry.detail)
		end
		problem(category, `{label} : {#missing} éléments introuvables : {table.concat(texts, ", ")}`)
	else
		for _, entry in missing do
			local word = if entry.plural then "introuvables" else "introuvable"
			problem(category, `{label}.{entry.name} {word}{entry.detail}`)
		end
	end
end

checkParts = function(category: string, root: Instance, label: string, parts: { Part })
	local index = indexOf(root)
	local missing: { Missing } = {}
	for _, part in parts do
		if part.From then
			local whole = checkSeries(category, root, label, part)
			if whole then
				table.insert(missing, { name = whole, detail = if part.Note then ` ({part.Note})` else "", plural = true })
			end
		else
			local found = index[part.Name]
			if found == nil then
				local noteText = if part.Note then ` ({part.Note})` else ""
				local near = nearName(index, part.Name)
				if part.Silent then
					-- L-086 : sur le départ, rien à écrire.
				elseif part.Optional and near == nil then
					-- Facultatif et vraiment absent : le code a un repli, ce n'est pas un problème.
					warning(category, `{label}.{part.Name} introuvable{noteText}`)
				else
					table.insert(missing, { name = part.Name, detail = `{hint(near, part.Name)}{noteText}`, plural = false })
				end
			else
				-- Homonymes d'une autre classe ignorés (ex. le WrapTarget « Head » rangé dans la Head d'un avatar).
				local class = part.Class
				if class and #found > 1 then
					local same: { Instance } = {}
					for _, inst in found do
						if inst:IsA(class) then
							table.insert(same, inst)
						end
					end
					if #same > 0 then
						found = same
					end
				end
				if #found > 1 then
					problem(category, `{label} : {#found} éléments nommés {part.Name}, un seul attendu`)
				end
				checkFound(category, found[1], `{label}.{part.Name}`, part, root)
			end
		end
	end
	reportMissing(category, label, missing)
end

-- Préfixe de nommage, sur le modèle le plus haut (pas sur ses sous-modèles).
local function isPrefixed(inst: Instance, prefix: string): boolean
	if not startsWith(inst.Name, prefix) then
		return false
	end
	if not (inst:IsA("PVInstance") or inst:IsA("Accoutrement")) then
		return false -- une image ou un son nommé ITM_… n'est pas un modèle
	end
	local parent = inst.Parent
	while parent and parent ~= game do
		if startsWith(parent.Name, prefix) then
			return false
		end
		parent = parent.Parent
	end
	return true
end

-- Tous les éléments du contrat sont facultatifs. Avec WarnWhenEmpty (comptoirs du hub et leur ShopPad,
-- L-071), un modèle qui n'en a aucun n'est pas un bloc de greybox : chaque élément absent est un
-- avertissement. Sans (arches et leur InfoPoint), il reste « pas encore livré ».
local function allOptional(parts: { Part }): boolean
	for _, part in parts do
		if not part.Optional then
			return false
		end
	end
	return true
end

-- Vérifie un modèle. Renvoie false s'il n'a aucun élément du contrat (bloc de greybox).
local function checkModel(spec: ModelSpec, inst: Instance): boolean
	local category = spec.Category
	local label = inst:GetFullName()
	contractModels[inst] = true
	if spec.Tag and #spec.Parts > 0 and not (spec.WarnWhenEmpty and allOptional(spec.Parts)) and not hasAnyPart(inst, spec.Parts) then
		return false
	end

	local class = spec.Class
	if class and not inst:IsA(class) then
		problem(category, `{label} doit être un {class} (trouvé : {inst.ClassName})`)
	end
	local tag = spec.Tag
	if tag and spec.Prefix and inst:IsDescendantOf(Workspace) and not inst:HasTag(tag) then
		problem(category, `{label} : tag {tag} manquant (le code ne trouve ces modèles que par leur tag)`)
	end
	local primary = spec.PrimaryPart
	if primary and inst:IsA("Model") then
		local current = (inst :: Model).PrimaryPart
		if current == nil then
			problem(category, `{label} : PrimaryPart vide, choisir la pièce {primary}`)
		elseif current.Name ~= primary then
			problem(category, `{label} : PrimaryPart = {current.Name}, attendu la pièce {primary}`)
		end
	end
	local attributes = spec.Attributes
	if attributes then
		for _, name in attributes do
			if inst:GetAttribute(name) == nil then
				problem(category, `{label} : attribut {name} manquant`)
			end
		end
	end
	checkParts(category, inst, label, spec.Parts)
	if spec.BodyAttachment then
		local handle = inst:FindFirstChild("Handle")
		if handle and handle:FindFirstChildWhichIsA("Attachment") == nil then
			problem(category, `{label}.Handle : attachment de corps manquant (HatAttachment, BodyFrontAttachment…)`)
		end
	end
	return true
end

-- a306 (L-284, « Script timeout ») : plus de 2 s d'un trait en Play (Workspace de 90 000 instances) ; entre deux
-- étapes, la vérification rend la main dès qu'elle a calculé SLICE_SECONDS sans yield, pour ne jamais approcher
-- ScriptTimeoutLength (10 s en Studio). Une vérification rapide (bancs) ne cède pas.
-- a448 : aussi entre deux modèles de checkModels (24/11 : 182 000 instances lues, 0,5 s par modèle, environ 15 s d'un
-- trait pour les 30 modèles : Start coupé, plus de ligne « Contrat : »).
local SLICE_SECONDS = 1
local sliceStartedAt = 0
local function breathe()
	if os.clock() - sliceStartedAt >= SLICE_SECONDS then
		task.wait()
		sliceStartedAt = os.clock()
	end
end

local function checkModels(scanned: { Instance })
	for _, spec in Models.List do
		breathe() -- a448
		local seen: { [Instance]: boolean } = {}
		local list: { Instance } = {}
		local function push(inst: Instance)
			if not seen[inst] then
				seen[inst] = true
				table.insert(list, inst)
			end
		end
		local tag = spec.Tag
		if tag then
			for _, inst in CollectionService:GetTagged(tag) do
				if isScanned(inst) then
					push(inst)
				end
			end
		end
		local prefix = spec.Prefix
		if prefix then
			-- Vague 73 (a251) : ExceptPrefix = noms au même préfixe qui relèvent d'un autre contrat (TOOL_Unbox_*).
			local except: string? = (spec :: any).ExceptPrefix
			for _, inst in scanned do
				if isPrefixed(inst, prefix) and not (except and startsWith(inst.Name, except)) then
					push(inst)
				end
			end
		end
		-- Noms exacts (camion de l'événement, sa traînée : L-049) : le modèle lui-même, pas une pièce
		-- ou une image qui porterait le même nom.
		local exactNames = spec.Names
		if exactNames then
			-- a446 : ou de la classe du contrat (FX_Outline, FX_OutlineFocus : des Highlight, Models.Outline).
			local namedClass = spec.Class
			for _, inst in scanned do
				if
					(inst:IsA("PVInstance") or inst:IsA("Folder") or (namedClass ~= nil and inst:IsA(namedClass)))
					and table.find(exactNames, inst.Name)
				then
					push(inst)
				end
			end
		end

		local empty: { string } = {}
		local names: { [string]: boolean } = {}
		for _, inst in list do
			names[inst.Name] = true
			if not checkModel(spec, inst) then
				table.insert(empty, inst.Name)
			end
		end
		if #empty > 0 then
			pending(
				spec.Category,
				`{spec.Label} sans aucun élément du contrat 10.4 ({#empty}, blocs de greybox ?) : {listNames(empty)}`
			)
		end

		local expected = spec.Expected
		local expectedCount = spec.ExpectedCount
		if expected then
			local missing: { string } = {}
			for _, name in expected do
				if not names[name] then
					table.insert(missing, name)
				end
			end
			if #missing > 0 then
				pending(spec.Category, `{spec.Label} pas encore livrés : {listNames(missing)}`)
			end
		elseif expectedCount then
			-- Noms différents seulement (un objet livré dans l'inbox et rangé dans Assets compte une
			-- fois), et, si le contrat les donne, seulement les noms acceptés (checkItems signale les autres).
			local known = spec.Known
			local delivered = 0
			for name in names do
				if known == nil or known[name] then
					delivered += 1
				end
			end
			if delivered < expectedCount then
				pending(spec.Category, `{spec.Label} {prefix or ""}* : {delivered} sur {expectedCount} livrés`)
			end
		elseif tag == nil and #list == 0 then
			pending(spec.Category, `{spec.Label} {prefix or ""}* : aucun livré`)
		end
	end
end

-- Objets ITM_ (catalogue v2 et animation idle, liaisons L-045 et L-055) -------------------------

-- Préfixe de pièce mobile (Spin_, Wave_) par lequel commence le nom de `inst`, ou nil.
local function moverPrefix(inst: Instance, prefixes: { string }): string?
	for _, prefix in prefixes do
		if startsWith(inst.Name, prefix) then
			return prefix
		end
	end
	return nil
end

-- Premier ancêtre de `inst`, sous `model`, qui est une pièce mobile (Spin_ ou Wave_).
local function moverAncestor(inst: Instance, model: Instance, prefixes: { string }): Instance?
	local parent = inst.Parent
	while parent and parent ~= model do
		if moverPrefix(parent, prefixes) then
			return parent
		end
		parent = parent.Parent
	end
	return nil
end

local function isInsideOrSelf(inst: Instance?, root: Instance): boolean
	return inst ~= nil and (inst == root or inst:IsDescendantOf(root))
end

-- Pièces d'une soudure (Weld, Motor6D, WeldConstraint…), nil si ce n'en est pas une.
local function jointParts(inst: Instance): (Instance?, Instance?)
	if inst:IsA("JointInstance") then
		local joint = inst :: JointInstance
		return joint.Part0, joint.Part1
	elseif inst:IsA("WeldConstraint") then
		local weld = inst :: WeldConstraint
		return weld.Part0, weld.Part1
	end
	return nil, nil
end

-- Modèle ITM_ qui contient `inst` (pas lui-même), ou nil.
local function itemAncestor(inst: Instance, prefix: string): Instance?
	local parent = inst.Parent
	while parent and parent ~= game do
		if isPrefixed(parent, prefix) then
			return parent
		end
		parent = parent.Parent
	end
	return nil
end

-- L-785 (Cantin 22/12) : zone d'un objet `Z<n>_<Nom>` posé d'avance pour une zone préparée mais pas encore allumée
-- (ZONE_COUNT < n ≤ LAST_PREPARED_ZONE), ou nil. Zone dont Config/Items connaît déjà les objets (Items.OtherAssets, zone 7) :
-- ses noms seulement, une faute de frappe reste rouge. Zone sans objets au code (9) : tout nom Z<n>_.
local LAST_PREPARED_ZONE = 12 -- zones 7 à 12 préparées (docs/claude/notes/2026-12-22_calage_zones_7_a_12.md)
local function preparedZone(id: string): number?
	local zone = tonumber(string.match(id, "^Z(%d+)_.") or "")
	if zone == nil or zone <= ZONE_COUNT or zone > LAST_PREPARED_ZONE then
		return nil
	end
	if Items.OtherAssets[`ITM_{id}`] then
		return zone
	end
	for asset in Items.OtherAssets do
		if startsWith(asset, `ITM_Z{zone}_`) then
			return nil -- la liste de cette zone est au code, et ce nom n'y est pas
		end
	end
	return zone
end

-- Compte de ces objets et icônes, par zone : une note, jamais un problème.
local preparedCounts: { [number]: { Items: number, Icons: number } } = {}
local function countPrepared(zone: number, key: "Items" | "Icons")
	local entry = preparedCounts[zone] or { Items = 0, Icons = 0 }
	preparedCounts[zone] = entry
	if key == "Items" then
		entry.Items += 1
	else
		entry.Icons += 1
	end
end

local function reportPrepared()
	for zone = ZONE_COUNT + 1, LAST_PREPARED_ZONE do
		local entry = preparedCounts[zone]
		if entry then
			note("Objets", `zone {zone} préparée, pas encore allumée : {entry.Items} objet(s) et {entry.Icons} icône(s) posés d'avance, comptés à part (L-785)`)
		end
	end
	table.clear(preparedCounts)
end

-- Pour chaque modèle ITM_ : nom du catalogue (Config/Items, par Contract/Models), anciens noms du
-- catalogue v1 refusés, ItemId = nom sans ITM_, un seul Root, ni pièce mobile (Spin_, Wave_) ni
-- dans une pièce mobile, pièces mobiles = BasePart ou Model, sans soudure vers le reste du modèle,
-- attribut Idle à une valeur connue. Un attribut Idle posé sur une pièce d'un ITM_ est signalé (le
-- code ne le lit que sur le modèle) ; ailleurs, il n'est pas regardé (les copies exposées le gardent).
local function checkItems(scanned: { Instance })
	local spec = Models.Item
	local prefix = spec.Prefix or "ITM_"
	local movers = { spec.SpinPrefix or "Spin_", spec.WavePrefix or "Wave_" }
	-- a285 : les objets de la caisse exclusive (Items.Exclusives, hors du catalogue des colis) sont des noms
	-- reconnus ; leur livraison est suivie par checkIcons (« pas encore livré »).
	local known: { [string]: boolean } = table.clone(spec.Known or {})
	for _, item in Items.Exclusives do
		known[item.Asset] = true
	end
	local renamed = spec.Renamed or {}
	local retired = spec.Retired or {}
	local tolerated = spec.Tolerated or {} -- a429 : modèles de l'autre catalogue d'objets (Items.OtherAssets)
	local idleSpec = Attributes.Idle
	local idleValues = `{table.concat(idleSpec.Values, ", ")} ou rien`
	for _, inst in scanned do
		local isItem = isPrefixed(inst, prefix)
		local idle = inst:GetAttribute(idleSpec.Name)
		if idle ~= nil and not isItem then
			local holder = itemAncestor(inst, prefix)
			if holder then
				problem(
					"Objets",
					`{inst:GetFullName()} : attribut Idle ignoré par le code ici, le poser sur le modèle {holder.Name} lui-même (L-045)`
				)
			end
		end
		if not isItem then
			continue
		end
		if idle ~= nil and (type(idle) ~= "string" or table.find(idleSpec.Values, idle) == nil) then
			problem("Objets", `{inst:GetFullName()} : Idle = « {tostring(idle)} », attendu {idleValues} (L-045)`)
		end

		local label = inst:GetFullName()
		local name = inst.Name
		local laterZone = if known[name] then nil else preparedZone(string.sub(name, #prefix + 1))
		if laterZone then
			countPrepared(laterZone, "Items") -- L-785
		elseif not known[name] and not tolerated[name] then
			local newName = renamed[name]
			if newName then
				problem("Objets", `{label} : objet renommé au catalogue v2 (L-045), le renommer {newName} (ItemId compris)`)
			elseif retired[name] then
				problem("Objets", `{label} : objet retiré du catalogue v2 (L-045), le jeu ne l'utilise plus`)
			else
				local near = nearName(known, name)
				local fix = if near then ` : le renommer {near}` else ""
				problem("Objets", `{label} : {name} n'est pas au catalogue d'objets (Config/Items){fix}`)
			end
		end

		local itemId = inst:GetAttribute(Attributes.ItemId.Name)
		local expectedId = string.sub(name, #prefix + 1)
		if type(itemId) == "string" and itemId ~= "" and itemId ~= expectedId then
			problem("Objets", `{label} : ItemId = « {itemId} », attendu « {expectedId} » (le nom du modèle sans {prefix}, 10.3)`)
		end

		local primary = spec.PrimaryPart or "Root"
		-- a429 (L-339) : seules les pièces (BasePart) comptent ; l'os Root du squelette d'un objet animé (un Bone dans son
		-- MeshPart) n'est pas un doublon.
		local roots: { Instance } = {}
		local named: { Instance } = indexOf(inst)[primary] or {}
		for _, candidate in named do
			if candidate:IsA("BasePart") then
				table.insert(roots, candidate)
			end
		end
		if #roots > 1 then
			problem("Objets", `{label} : {#roots} éléments nommés {primary}, un seul attendu (la pièce PrimaryPart)`)
		end
		for _, root in roots do
			local holder = moverAncestor(root, inst, movers)
			if holder then
				problem(
					"Objets",
					`{label}.{primary} est dans {holder.Name} : une pièce {moverPrefix(holder, movers)} bouge, le pivot du modèle bougerait avec elle (L-045)`
				)
			end
		end

		local pieces: { Instance } = {}
		for _, descendant in inst:GetDescendants() do
			local moverName = moverPrefix(descendant, movers)
			if moverName then
				if descendant:IsA("BasePart") or descendant:IsA("Model") then
					table.insert(pieces, descendant)
				else
					problem(
						"Objets",
						`{label}.{descendant.Name} : une pièce {moverName} doit être une pièce (BasePart) ou un Model (trouvé : {descendant.ClassName})`
					)
				end
			end
		end
		if #pieces > 0 then
			for _, descendant in inst:GetDescendants() do
				local part0, part1 = jointParts(descendant)
				if part0 and part1 then
					for _, piece in pieces do
						if isInsideOrSelf(part0, piece) ~= isInsideOrSelf(part1, piece) then
							problem(
								"Objets",
								`{label}.{piece.Name} : soudée au reste du modèle par {descendant.Name} ({descendant.ClassName}), elle ne pourrait pas bouger seule : retirer la soudure (L-045)`
							)
						end
					end
				end
			end
		end
	end
end

-- Icônes ICON_<ItemId> (liaison L-055, doc 10.3) : une par objet du catalogue, trouvée par le code
-- (Contract/Icons : un Decal à Texture non vide, dans ReplicatedStorage/Assets). Pas encore livrées :
-- une ligne « pas encore livré » avec les noms qui manquent. Un nom ICON_ hors catalogue (faute de
-- frappe, ancien objet) ou qui n'est pas un Decal, dans la place ou les assets : un problème.
local function checkIcons(scanned: { Instance })
	local iconPrefix = Icons.Prefix
	local missing: { string } = {}
	local names: { [string]: boolean } = {}
	for _, item in Items.List do
		local name = Icons.name(item.Id)
		names[name] = true
		if Icons.find(item.Id) == nil then
			table.insert(missing, name)
		end
	end
	-- a285 (21/11) : objets de la caisse exclusive (Items.Exclusives) : icône ICON_Exclusive_<Nom> et modèle
	-- ITM_Exclusive_<Nom> ; tant qu'ils manquent, la caisse montre l'image de la maquette et l'objet exposé est un
	-- bloc à la couleur de sa rareté : une ligne « pas encore livré », jamais un problème.
	local exclusiveMissing: { string } = {}
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	for _, item in Items.Exclusives do
		local name = Icons.name(item.Id)
		names[name] = true
		if Icons.find(item.Id) == nil then
			table.insert(exclusiveMissing, name)
		end
		if assets == nil or assets:FindFirstChild(item.Asset, true) == nil then
			table.insert(exclusiveMissing, item.Asset)
		end
	end
	if #exclusiveMissing > 0 then
		pending("Objets", `caisse exclusive (boutique Robux) : pas encore livré : {listNames(exclusiveMissing)}`)
	end
	-- Icônes d'outils et de colis : reconnues, mais facultatives (jamais « pas encore livrées »).
	for _, tool in Tools.List do
		names[Icons.name("TOOL_" .. tool.Id)] = true
	end
	names[Icons.name("TOOL_" .. Tools.NightWeapon.Id)] = true -- L-1043 : acceptée avant son modèle
	names[Icons.name("FX_AilesNuit")] = true -- L-1043 : les ailes de la 2e nuit (Config/NightQuests.Wings), même avant leur modèle
	for _, id in OTHER_ICON_IDS do
		names[Icons.name(id)] = true
	end
	-- L-1034 : armes neuves pas encore en vente, et ce qui manque à chacune (Features.ZoneWeapons3 coupé : aucune).
	local waiting: { string } = {}
	for id, what in Tools.Waiting do
		table.insert(waiting, `{id} ({table.concat(what, ", ")})`)
	end
	if #waiting > 0 then
		table.sort(waiting)
		pending("Objets", `armes des zones 7 à 12 pas encore en vente, il leur manque : {table.concat(waiting, " ; ")}`)
	end
	-- a429 (L-339) : icônes de l'autre catalogue d'objets (v2 quand la v3 est allumée) : reconnues, jamais attendues.
	for asset in Items.OtherAssets do
		names[Icons.name(string.sub(asset, 5))] = true
	end
	for _, inst in scanned do
		local name = inst.Name
		if not startsWith(name, iconPrefix) then
			continue
		end
		local label = inst:GetFullName()
		local shopIcon = false
		for _, prefix in SHOP_ICON_PREFIXES do
			shopIcon = shopIcon or startsWith(name, prefix)
		end
		local laterZone = preparedZone(string.sub(name, #iconPrefix + 1)) -- L-785 (un objet allumé est de zone ≤ ZONE_COUNT)
		if not inst:IsA("Decal") then
			problem("Objets", `{label} : une icône d'objet doit être un Decal (trouvé : {inst.ClassName}, 10.3)`)
		elseif laterZone then
			countPrepared(laterZone, "Icons")
		elseif not names[name] and not shopIcon then
			local near = nearName(names, name)
			local fix = if near then ` : la renommer {near}` else ""
			problem("Objets", `{label} : {string.sub(name, #iconPrefix + 1)} n'est pas au catalogue d'objets (Config/Items){fix}`)
		end
	end
	if #missing > 0 then
		local folder = `ReplicatedStorage.{table.concat(Icons.Folder, ".")}`
		pending("Objets", `icônes ICON_* : {#Items.List - #missing} sur {#Items.List} livrées dans {folder} (manquent : {listNames(missing)})`)
	end
end

-- UI (2.2) ---------------------------------------------------------------------

-- Doublons voulus (UI.Twins, L-099 point 1) : `name` de cet écran apparaît au plus une fois dans
-- chaque cadre de Containers (LeftRail, LeftRailTouch, RightRail, RightRailTouch), et chaque exemplaire est dans l'un d'eux.
local function wantedTwins(screenName: string, name: string, matches: { Instance }): boolean
	local twins = (UI :: any).Twins
	local spec = if type(twins) == "table" then twins[screenName] else nil
	if spec == nil or table.find(spec.Names, name) == nil then
		return false
	end
	local used: { [string]: boolean } = {}
	for _, match in matches do
		local container: string? = nil
		for _, candidate in spec.Containers do
			if match:FindFirstAncestor(candidate) ~= nil then
				container = candidate
				break
			end
		end
		if container == nil or used[container] then
			return false
		end
		used[container] = true
	end
	return true
end

-- L-483, L-519 : un Template rangé dans un autre Template (la ligne de mutation dans la carte de l'Index) n'est pas un
-- doublon : le code clone la carte, puis cherche la ligne dedans.
local TEMPLATE_NAME = "Template"
local function withoutNestedTemplates(root: Instance, segment: string, matches: { Instance }): { Instance }
	if segment ~= TEMPLATE_NAME or #matches < 2 then
		return matches
	end
	local kept: { Instance } = {}
	for _, match in matches do
		local parent = match.Parent
		while parent ~= nil and parent ~= root and parent.Name ~= TEMPLATE_NAME do
			parent = parent.Parent
		end
		if parent == nil or parent == root then
			table.insert(kept, match)
		end
	end
	return kept
end

-- L-1017 (Clément, 24/12) : quand un seul enfant direct de `root` porte le nom, le code prend toujours celui-là (Find.path :
-- FindFirstChild récursif regarde les enfants directs avant de descendre, mesuré dans Studio). Le même nom répété plus bas
-- (« Pop » d'une carte et « Pop » de sa ligne) n'est donc pas un doublon. nil : aucun enfant direct, ou plusieurs.
local function onlyDirectChild(root: Instance, matches: { Instance }): Instance?
	local direct: Instance? = nil
	for _, match in matches do
		if match.Parent == root then
			if direct ~= nil then
				return nil
			end
			direct = match
		end
	end
	return direct
end

local function checkScreen(category: string, gui: Instance, screen: Screen)
	local reported: { [string]: boolean } = {}
	local missing: { Missing } = {}
	for _, element in screen.Elements do
		local current: Instance = gui
		local walked = ""
		local found = true
		for segment in string.gmatch(element.Path, "[^%.]+") do
			walked = if walked == "" then segment else `{walked}.{segment}`
			local matches = withoutNestedTemplates(current, segment, Find.all(current, segment))
			if #matches == 0 then
				-- Un parent manquant compte une fois, pas une fois par élément qu'il contient.
				if element.Optional then
					-- a125 : élément facultatif, le code ne fait rien sans lui (avertissement orange).
					local note = if element.Note then ` : {element.Note}` else ""
					warning(category, `{screen.Name}.{element.Path} absent (facultatif){note}`)
				elseif not reported[walked] then
					reported[walked] = true
					local detail = hint(nearName(indexOf(current), segment), segment)
					table.insert(missing, { name = walked, detail = detail, plural = false })
				end
				found = false
				break
			end
			local direct = onlyDirectChild(current, matches)
			if #matches > 1 and direct == nil and not reported[walked .. "*"] and not wantedTwins(screen.Name, segment, matches) then
				reported[walked .. "*"] = true
				problem(category, `{screen.Name}.{walked} : {#matches} éléments portent ce nom, le code n'en prendra qu'un`)
			end
			current = direct or matches[1]
		end
		if found then
			local shown = `{screen.Name}.{element.Path}`
			local class = element.Class
			if class and not current:IsA(class) then
				problem(category, `{shown} doit être un {CLASS_LABELS[class] or class} (trouvé : {current.ClassName})`)
			end
			if element.Template and current:IsA("GuiObject") and (current :: GuiObject).Visible then
				problem(category, `{shown} doit être caché (Visible = false) : le code le clone`)
			end
		end
	end
	reportMissing(category, screen.Name, missing)

	for _, descendant in gui:GetDescendants() do
		if RESERVED[descendant.Name] then
			problem(
				category,
				`{descendant:GetFullName()} : « {descendant.Name} » est aussi une propriété Roblox, le renommer (Label, ItemName…) (2.2)`
			)
		end
	end
end

-- F-048 (chantier de fidélité du 16/12, lot L ; Features.FallbackSignal / …Dev, Shared/FallbackSignal) : les replis connus du
-- code (FallbackSignal.Known), annoncés au début du Play : asset absent = avertissement (le repli gris s'affichera), asset
-- présent mais d'une autre classe ou sans ses éléments indispensables (Need) = problème (le code le remplace en entier par
-- son repli). Les replis d'éléments (Where = "Element") et ceux pas encore branchés (Later) se disent seulement en jeu, une
-- fois, par FallbackSignal.Report. Interrupteur coupé ou module absent (bancs) : rien, comme avant.
local function checkFallbacks()
	local module = Shared:FindFirstChild("FallbackSignal")
	local ok, signal = pcall(function(): any
		return if module then (require :: any)(module) else nil
	end)
	if not ok or type(signal) ~= "table" or type(signal.Known) ~= "table" or not signal.On() then
		return
	end
	local billboardPath = `ReplicatedStorage.{table.concat(UI.BillboardFolder, ".")}`
	local billboards = walk(ReplicatedStorage, UI.BillboardFolder)
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	for _, entry in signal.Known do
		if entry.Later ~= nil then
			continue
		end
		local root: Instance? = nil
		local rootPath = ""
		local category = "UI"
		if entry.Where == "StarterGui" then
			root, rootPath = StarterGui, "StarterGui"
		elseif entry.Where == "Billboards" then
			root, rootPath, category = billboards, billboardPath, "Billboards"
		elseif entry.Where == "Assets" then
			root, rootPath = assets, "ReplicatedStorage.Assets"
			category = if entry.Class == "BillboardGui" then "Billboards" else "Objets"
		else
			continue
		end
		local file = string.match(entry.File, "([^/]+)%.luau$") or entry.File
		local found = if root then root:FindFirstChild(entry.Asset, entry.Where ~= "StarterGui") else nil
		if found == nil then
			warning(category, `Replis · {entry.Asset} absent de {rootPath} : {file} affichera son repli gris (F-048)`)
		elseif entry.Class ~= nil and not found:IsA(entry.Class) then
			problem(
				category,
				`Replis · {found:GetFullName()} est un {found.ClassName}, attendu {entry.Class} : {file} le remplace par son repli gris (F-048)`
			)
		elseif entry.Need ~= nil then
			local missing: { string } = {}
			for _, path in entry.Need do
				if Find.path(found, path) == nil then
					table.insert(missing, path)
				end
			end
			if #missing > 0 then
				problem(
					category,
					`Replis · {found:GetFullName()} présent mais incomplet ({listNames(missing)} manquant) : {file} le remplace en entier par son repli gris (F-048)`
				)
			end
		end
	end
end

-- Un écran rangé ailleurs que là où le code le cherche.
local function findElsewhere(name: string): Instance?
	for _, root in { StarterGui, ReplicatedStorage, ServerStorage, Workspace } :: { Instance } do
		local found = root:FindFirstChild(name, true)
		if found and found:IsA("LayerCollector") then
			return found
		end
	end
	return nil
end

-- `deep` : l'écran peut être rangé dans un sous-dossier du conteneur.
local function checkGuiSet(
	category: string,
	screens: { Screen },
	container: Instance?,
	containerPath: string,
	what: string,
	deep: boolean
)
	local known: { [string]: string } = {}
	for _, screen in screens do
		known[normalize(screen.Name)] = screen.Name
		local gui = if container then container:FindFirstChild(screen.Name, deep) else nil
		if gui == nil and screen.Optional then
			continue -- écran de repli retiré : rien à dire
		elseif gui == nil then
			local elsewhere = findElsewhere(screen.Name)
			local parent = if elsewhere then elsewhere.Parent else nil
			if parent then
				problem(category, `{screen.Name} trouvé dans {parent:GetFullName()}, attendu dans {containerPath}`)
			else
				pending(category, `{screen.Name} absent : {what} pas encore livré`)
			end
		elseif not gui:IsA(screen.Class) then
			problem(category, `{screen.Name} doit être un {screen.Class} (trouvé : {gui.ClassName})`)
		else
			checkScreen(category, gui, screen)
		end
	end

	-- Écran mal nommé : même nom qu'un écran du contrat, à la casse ou à la ponctuation près.
	for _, name in UI.Later do
		known[normalize(name)] = name
	end
	if container then
		local children = if deep then container:GetDescendants() else container:GetChildren()
		for _, child in children do
			local exact = known[normalize(child.Name)]
			if exact and exact ~= child.Name and child:IsA("LayerCollector") then
				problem(category, `{child:GetFullName()} : le nom exact du contrat est {exact}`)
			end
		end
	end
end

-- Vague 52 (a170) : éléments d'UI sortis du contrat (UI.Retired) encore livrés : une note, jamais un problème.
local function checkRetiredUi(category: string, retired: { [string]: string }?, container: Instance?, containerPath: string)
	if retired == nil or container == nil then
		return
	end
	for path, why in retired do
		if Find.path(container, path) ~= nil then
			note(category, `{containerPath}.{path} : {why}, plus lu par le code ; peut être retiré`)
		end
	end
end

-- Animations (2.4) -------------------------------------------------------------

local function checkAnimFolder(folder: Instance, specs: { Anim }, jobs: { Job })
	local label = folder:GetFullName()
	local byName: { [string]: boolean } = {}
	local expectedNames: { string } = {}
	for _, spec in specs do
		byName[spec.Name] = true
		table.insert(expectedNames, spec.Name)
	end

	local seen: { [string]: number } = {}
	for _, child in folder:GetChildren() do
		seen[child.Name] = (seen[child.Name] or 0) + 1
		local retiredWhy = if specs == Animations.Player then Animations.Retired[child.Name] else nil
		if not byName[child.Name] and retiredWhy ~= nil then
			note("Animations", `{label}.{child.Name} : {retiredWhy}, plus lue par le code ; peut être retirée (L-157)`)
		elseif not byName[child.Name] then
			local near = nearName(byName, child.Name)
			if near then
				problem("Animations", `{label}.{child.Name} : le nom exact du contrat est {near}`)
			else
				problem(
					"Animations",
					`{label}.{child.Name} : animation hors contrat 2.4 (nom mal écrit ? attendus : {table.concat(expectedNames, ", ")})`
				)
			end
		end
	end

	local missing: { string } = {}
	for _, spec in specs do
		local inst = folder:FindFirstChild(spec.Name)
		local shown = `{label}.{spec.Name}`
		if inst == nil then
			table.insert(missing, spec.Name)
		elseif not inst:IsA("Animation") then
			problem("Animations", `{shown} doit être un objet Animation (trouvé : {inst.ClassName})`)
		else
			if (seen[spec.Name] or 0) > 1 then
				problem("Animations", `{shown} : {seen[spec.Name]} objets portent ce nom, un seul attendu`)
			end
			local id = (inst :: Animation).AnimationId
			if string.match(id, "%d+") == nil then
				problem("Animations", `{shown} : AnimationId vide, y coller l'ID publié au nom du groupe`)
			else
				table.insert(jobs, { shown = shown, id = id, spec = spec })
			end
		end
	end
	if #missing > 0 then
		pending("Animations", `{label} : pas encore livrée(s) : {table.concat(missing, ", ")}`)
	end
end

local function checkPlayerAnimations(jobs: { Job })
	local folder = walk(ReplicatedStorage, Animations.PlayerFolder)
	if folder == nil then
		local path = `ReplicatedStorage.{table.concat(Animations.PlayerFolder, ".")}`
		pending("Animations", `{path} absent : les {#Animations.Player} animations du joueur ne sont pas encore livrées`)
	else
		checkAnimFolder(folder, Animations.Player, jobs)
	end
end

local function containsWord(name: string, words: { string }): boolean
	local lower = string.lower(name)
	for _, word in words do
		if string.find(lower, word, 1, true) then
			return true
		end
	end
	return false
end

-- Noms propres aux vendeurs (Wave), absents des vigiles.
local function vendorOnlyNames(): { string }
	local guard: { [string]: boolean } = {}
	for _, spec in Animations.Guard do
		guard[spec.Name] = true
	end
	local only: { string } = {}
	for _, spec in Animations.Vendor do
		if not guard[spec.Name] then
			table.insert(only, spec.Name)
		end
	end
	return only
end

local function isVendor(model: Instance, folder: Instance?): boolean
	if containsWord(model.Name, VENDOR_WORDS) then
		return true
	end
	if containsWord(model.Name, GUARD_WORDS) then
		return false
	end
	if hasTaggedAncestor(model, VENDOR_SHOP_TAGS) then
		return true
	end
	if folder then
		for _, name in vendorOnlyNames() do
			if folder:FindFirstChild(name) then
				return true
			end
		end
	end
	return false
end

-- Conducteur du camion de l'événement (L-071, point 7 ; a42) : un Model avec Humanoid rangé dans le
-- camion de Clément (ou dans sa copie posée par TruckEventService). Son seul contrat : Idle, facultatif.
local DRIVER_HOLDERS = { "ENV_Event_Truck", "EventTruck" }

local function isDriver(model: Instance): boolean
	local parent = model.Parent
	while parent and parent ~= game do
		-- a79 : aussi les camions par rareté (ENV_Event_Truck_<Rareté>)
		if table.find(DRIVER_HOLDERS, parent.Name) or string.sub(parent.Name, 1, 16) == "ENV_Event_Truck_" then
			return true
		end
		parent = parent.Parent
	end
	return false
end

-- L-656 : Features.WitnessPasserby, ou WitnessPasserbyDev dans le jeu DEV (Config/ProductIds.IsDev), comme WitnessService.
-- Lu à chaque vérification ; require protégés (faux arbres des bancs sans ces modules : éteint).
local function witnessPasserbyOn(): boolean
	local ok, on = pcall(function(): boolean
		local config = Shared:FindFirstChild("Config")
		local module = if config then config:FindFirstChild("Features") else nil
		if config == nil or module == nil then
			return false
		end
		local features = require(module :: any) :: any
		if features.WitnessPasserby == true then
			return true
		end
		local ids = config:FindFirstChild("ProductIds")
		return features.WitnessPasserbyDev == true and ids ~= nil and (require(ids :: any) :: any).IsDev == true
	end)
	return ok and on == true
end

-- Modèle animé = Model avec un Humanoid, rangé dans Assets ou livré dans _INBOX_CLEMENT,
-- ou posé dans la map avec un dossier Animations (un mannequin d'échelle est ignoré).
local function checkAnimatedModels(scanned: { Instance }, jobs: { Job })
	local models = 0
	local passerbyOn = witnessPasserbyOn() -- L-656
	for _, inst in scanned do
		if not inst:IsA("Model") then
			continue
		end
		local humanoid = inst:FindFirstChildOfClass("Humanoid")
		local folder = inst:FindFirstChild(Animations.FolderName)
		local placed = inst:IsDescendantOf(Workspace) and not isInside(inst, inbox)
		if humanoid == nil or (placed and folder == nil) then
			continue
		end
		models += 1
		contractModels[inst] = true
		local label = inst:GetFullName()
		local vendor = isVendor(inst, folder)
		local driver = isDriver(inst) -- a42 : conducteur du camion, Idle seulement
		local witness = string.sub(inst.Name, 1, #WITNESS_PREFIX) == WITNESS_PREFIX -- L-111
		local crowd = string.sub(inst.Name, 1, #CROWD_PREFIX) == CROWD_PREFIX -- L-223
		local passerby = string.sub(inst.Name, 1, #PASSERBY_PREFIX) == PASSERBY_PREFIX -- L-587
		local shopGuard = table.find(SHOP_GUARD_NAMES, inst.Name) ~= nil -- a539 (L-506) : Animations.ShopGuard
		if humanoid:FindFirstChildOfClass("Animator") == nil then
			problem("Animations", `{label}.Humanoid : Animator manquant (10.4)`)
		end
		if humanoid.RigType ~= Enum.HumanoidRigType.R15 then
			problem("Animations", `{label}.Humanoid : rig {humanoid.RigType.Name}, attendu R15 (2.4)`)
		end
		if folder == nil then
			local specs = if driver
				then Animations.Driver
				elseif witness then Animations.Witness
				elseif crowd then Animations.Crowd
				elseif passerby then Animations.Passerby
				elseif vendor then Animations.Vendor
				elseif shopGuard then Animations.ShopGuard
				elseif inst.Name == NIGHT_GUARD_NAME then Animations.NightGuard
				elseif inst.Name == "NPC_Police" then Animations.Police
				else Animations.Guard
			local names: { string } = {}
			for _, spec in specs do
				table.insert(names, spec.Name)
			end
			local kind = if driver then "conducteur" elseif witness then "témoin" elseif crowd then "foule" elseif passerby then "passant" elseif vendor then "vendeur" elseif shopGuard then "garde de boutique" else "vigile"
			pending(
				"Animations",
				`{label}.{Animations.FolderName} absent : animations de {kind} pas encore livrées ({table.concat(names, ", ")})`
			)
		elseif witness and passerbyOn and (folder :: Instance):FindFirstChild("CallPolice") == nil then
			-- L-656 : passant seulement (pingouin de Noël) : Idle et Walk attendues, les autres animations du témoin
			-- seulement si elles sont là ; une ligne orange qui l'explique, au lieu de « pas encore livrée(s) ».
			local animFolder = folder :: Instance
			local specs: { Anim } = {}
			for _, spec in Animations.Witness do
				if spec.Name == "Idle" or spec.Name == "Walk" or animFolder:FindFirstChild(spec.Name) ~= nil then
					table.insert(specs, spec)
				end
			end
			warning(
				"Animations",
				`{label} : passant seulement (pas de CallPolice dans {Animations.FolderName}, L-656) : il se balade (Idle, Walk), n'appelle jamais la police ni ne photographie`
			)
			checkAnimFolder(animFolder, specs, jobs)
		else
			checkAnimFolder(
				folder,
				if driver
					then Animations.Driver
					elseif witness then Animations.Witness
					elseif crowd then Animations.Crowd
					elseif passerby then Animations.Passerby
					elseif vendor then Animations.Vendor
					elseif shopGuard then Animations.ShopGuard
					elseif inst.Name == NIGHT_GUARD_NAME then Animations.NightGuard
					elseif inst.Name == "NPC_Police" then Animations.Police
					else Animations.Guard,
				jobs
			)
		end
	end
	if models == 0 then
		pending("Animations", "Vigiles et vendeurs (modèles avec Humanoid) : aucun livré")
	end
end

local function readClip(id: string): ClipResult
	local ok, value = pcall(function()
		return AnimationClipProvider:GetAnimationClipAsync(id)
	end)
	return { ok = ok, value = value }
end

local function isEmptyClip(clip: any): boolean
	if typeof(clip) ~= "Instance" then
		return false
	end
	local instance = clip :: Instance
	return instance:IsA("KeyframeSequence") and #instance:GetChildren() == 0
end

-- Règle des jambes : true pour une animation UpperBodyOnly au contrat.
local function upperBodyOnly(job: Job): boolean
	return (job.spec :: any).UpperBodyOnly == true
end

-- Clip pas lu (délai, erreur, contenu vide) ou en courbes : règle des jambes non vérifiée, sans rouge de plus.
local function legsUnchecked(job: Job, why: string)
	if upperBodyOnly(job) then
		note("Animations", `{job.shown} : {why} ; règle du haut du corps (aucune clé sur les jambes) non vérifiée`)
	end
end

-- Règle des jambes sur un clip lu (KeyframeSequence) : rouge, avec le clip et chaque articulation, dès qu'une Pose d'une
-- jambe a un poids > 0. Le clip est celui déjà lu pour boucle, priorité et marqueur : rien de plus n'est chargé.
local function checkLegs(job: Job, clip: AnimationClip)
	if not upperBodyOnly(job) then
		return
	end
	if not clip:IsA("KeyframeSequence") then
		legsUnchecked(job, "animation en courbes")
		return
	end
	local keyed: { [string]: boolean } = {}
	for _, descendant in clip:GetDescendants() do
		if descendant:IsA("Pose") and (descendant :: Pose).Weight > 0 then
			keyed[descendant.Name] = true
		end
	end
	local legs: { string } = {}
	for _, joint in LEG_JOINTS do
		if keyed[joint] then
			table.insert(legs, joint)
		end
	end
	if #legs > 0 then
		problem(
			"Animations",
			`{job.shown} (clip {clip.Name}) : clé sur {table.concat(legs, ", ")} (poids > 0) ; n'anime que le haut du corps, aucune pose de jambe (2.4)`
		)
	end
end

local function compareClip(job: Job, clip: AnimationClip)
	local spec = job.spec
	if clip.Loop ~= spec.Loop then
		local got = if clip.Loop then "en boucle" else "sans boucle"
		local want = if spec.Loop then "en boucle" else "sans boucle"
		problem("Animations", `{job.shown} : {got}, attendu {want} (2.4)`)
	end
	if clip.Priority.Name ~= spec.Priority then
		problem("Animations", `{job.shown} : priorité {clip.Priority.Name}, attendu {spec.Priority} (2.4)`)
	end
	checkLegs(job, clip)
	local marker = spec.Marker
	if marker == nil then
		return
	end
	local markers: { [string]: boolean } = {}
	local keyframes: { [string]: boolean } = {}
	for _, descendant in clip:GetDescendants() do
		if descendant:IsA("KeyframeMarker") or descendant:IsA("MarkerCurve") then
			markers[descendant.Name] = true
		elseif descendant:IsA("Keyframe") then
			keyframes[descendant.Name] = true
		end
	end
	if markers[marker] then
		return
	end
	if clip:IsA("KeyframeSequence") then
		local extra = if keyframes[marker]
			then ` (« {marker} » est le nom d'une image clé : poser plutôt un marqueur, Add Animation Event)`
			else ""
		problem("Animations", `{job.shown} : marqueur {marker} absent{extra} (2.4)`)
	else
		note("Animations", `{job.shown} : animation en courbes, marqueur {marker} à vérifier dans l'éditeur`)
	end
end

-- Lit le contenu de chaque animation (une fois par ID), en parallèle, puis compare
-- boucle, priorité et marqueur au contrat. Peut attendre jusqu'à CLIP_TIMEOUT secondes.
local function checkClips(jobs: { Job })
	if not CHECK_ANIMATION_CONTENT or #jobs == 0 then
		return
	end
	local results: { [string]: ClipResult } = {}
	local started: { [string]: boolean } = {}
	local remaining = 0
	for _, job in jobs do
		local id = job.id
		if not started[id] then
			started[id] = true
			local cached = clipCache[id]
			if cached then
				results[id] = cached -- déjà lu dans cette session : pas relu
				continue
			end
			remaining += 1
			task.spawn(function()
				local result = readClip(id)
				if result.ok and isEmptyClip(result.value) then
					result = readClip(id) -- une 1re lecture rend parfois une animation vide
				end
				results[id] = result
				if result.ok and not isEmptyClip(result.value) then
					clipCache[id] = result
				end
				remaining -= 1
			end)
		end
	end
	local deadline = os.clock() + CLIP_TIMEOUT
	while remaining > 0 and os.clock() < deadline do
		task.wait(0.2)
	end

	for _, job in jobs do
		local result = results[job.id]
		if result == nil then
			note("Animations", `{job.shown} : contenu non lu en {CLIP_TIMEOUT} s ; boucle, priorité et marqueur non vérifiés`)
			legsUnchecked(job, "contenu non lu")
		elseif not result.ok then
			local reason = string.match(tostring(result.value), "[^\n]+") or "erreur inconnue"
			problem(
				"Animations",
				`{job.shown} : animation illisible ({reason}) ; ID faux, ou publiée sur un compte perso au lieu du groupe (2.4)`
			)
			legsUnchecked(job, "animation illisible")
		elseif isEmptyClip(result.value) then
			note("Animations", `{job.shown} : contenu vide à la lecture ; boucle, priorité et marqueur non vérifiés`)
			legsUnchecked(job, "contenu vide")
		else
			compareClip(job, result.value)
		end
	end
end

-- Scripts (2.2, liaison 3.3) ---------------------------------------------------

local function ownerOf(inst: Instance): Instance?
	local parent = inst.Parent
	while parent and parent ~= game do
		if contractModels[parent] then
			return parent
		end
		parent = parent.Parent
	end
	return nil
end

local function checkScript(inst: Instance)
	local path = inst:GetFullName()
	if inst:IsDescendantOf(StarterGui) then
		problem("Scripts", `{path} : aucun script dans l'UI (2.2), même un FX_ (liaison 3.3)`)
		return
	end
	local owner = ownerOf(inst)
	if owner then
		problem("Scripts", `{path} : aucun script dans {owner.Name}, modèle répété ou animé (liaison 3.3, règle 7)`)
	elseif not inst:IsDescendantOf(Workspace) then
		problem("Scripts", `{path} : aucun script dans les assets ; un FX_ ne vit que dans le décor unique (liaison 3.3)`)
	elseif not startsWith(inst.Name, "FX_") then
		problem(
			"Scripts",
			`{path} : script hors du code d'Ironix (venu du Creator Store ?) ; seuls les FX_ du décor sont permis (liaison 3.3)`
		)
	elseif inst.ClassName ~= "Script" or (inst :: Script).RunContext ~= Enum.RunContext.Client then
		problem("Scripts", `{path} : un FX_ doit être un Script avec RunContext = Client (liaison 3.3, règle 3)`)
	end
end

local function checkScripts(scanned: { Instance })
	for _, inst in scanned do
		if inst:IsA("LuaSourceContainer") then
			checkScript(inst)
		end
	end
	for _, inst in StarterGui:GetDescendants() do
		if inst:IsA("LuaSourceContainer") then
			checkScript(inst)
		end
	end
end

-- Vérification complète ----------------------------------------------------------

local function run()
	sliceStartedAt = os.clock()
	lines = {}
	counts = { problem = 0, warning = 0, pending = 0, note = 0 }
	indexCache = {}
	contractModels = {}
	inbox = Workspace:FindFirstChild(INBOX_NAME)
	sandbox = Workspace:FindFirstChild(SANDBOX_NAME)
	assetRoots = {}
	for _, service in { ReplicatedStorage, ServerStorage } :: { Instance } do
		local assets = service:FindFirstChild("Assets")
		if assets then
			table.insert(assetRoots, assets)
		end
	end

	local scanned: { Instance } = {}
	for _, inst in Workspace:GetDescendants() do
		if not isInside(inst, sandbox) and not isCharacter(inst) then
			table.insert(scanned, inst)
		end
	end
	for _, root in assetRoots do
		for _, inst in root:GetDescendants() do
			table.insert(scanned, inst)
		end
	end

	breathe()
	checkAttributes(scanned)
	checkTags()
	checkPlotIndex()
	checkShopGlass() -- a315 (L-291)
	checkNightRoutes() -- Cantin 09/12 (Features.NightRoutes)
	checkGuardModels() -- L-1017
	breathe()
	checkModels(scanned)
	checkFloor2(scanned) -- a280
	breathe()
	checkItems(scanned)
	checkIcons(scanned)
	reportPrepared()
	breathe()
	checkGuiSet("UI", UI.Screens, StarterGui, "StarterGui", "écran", false)
	local billboardPath = `ReplicatedStorage.{table.concat(UI.BillboardFolder, ".")}`
	checkGuiSet("Billboards", UI.Billboards, walk(ReplicatedStorage, UI.BillboardFolder), billboardPath, "billboard", true)
	local retired = (UI :: any).Retired -- vague 52 : absent d'un ancien Contract/UI (bancs), rien
	if type(retired) == "table" then
		checkRetiredUi("UI", retired.Screens, StarterGui, "StarterGui")
		checkRetiredUi("Billboards", retired.Billboards, walk(ReplicatedStorage, UI.BillboardFolder), billboardPath)
	end
	checkFallbacks() -- F-048
	local jobs: { Job } = {}
	breathe()
	checkPlayerAnimations(jobs)
	checkAnimatedModels(scanned, jobs)
	breathe()
	checkScripts(scanned)
	checkClips(jobs) -- seule étape qui attend
	printReport()
end

function ContractChecker.Start()
	if not RunService:IsStudio() then
		return
	end
	run()
end

return ContractChecker

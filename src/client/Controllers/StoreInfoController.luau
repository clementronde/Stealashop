--!strict
-- StoreInfoController (DEV-030, client) : panneau d'approche au-dessus de la vitrine de chaque
-- magasin PNJ (Partie 1, section 5.3, point 1 ; liaison L-044 ; contrat UI 2.2 et 10.4).
--
-- Un panneau par magasin PNJ de la map, même règle que WindowService : Model taggé NPCStore, dans le
-- Workspace hors _INBOX_CLEMENT, attribut Zone de 1 à 6. Le panneau est une copie du billboard de
-- Clément ReplicatedStorage/Assets/UI/BB_StoreInfo, rangée dans le PlayerGui : seul le joueur local
-- le voit, avec ses couleurs à lui. Rien n'est envoyé au serveur.
--
-- Textes, en anglais (L-036), nombres par Shared/Format, valeurs de Config/Zones (section 4) :
--   StoreName  nom anglais du magasin (Stores), retrouvé par le nom du modèle STORE_Z<n>_<Id>
--              (StoreIds ; une variante STORE_Z<n>_<Id>_<Variante> est reconnue, 10.3). Un nom
--              inconnu affiche le nom de la zone (Theme), avec une ligne en Studio ;
--   HP         « HP 35 » : PV de la vitrine (WindowHP), écrits comme sur la barre de PV BB_WindowHP
--              (Format.hp : « 2800 », « 21K », « 1.4M ») ; caché par Clément depuis L-108 (BB_WindowHP
--              montre déjà les PV), le texte est écrit quand même ;
--   Damage     « Strength 1 » (L-108 point 5, avant « Damage 1 ») : dégâts par coup conseillés
--              (AdvisedDamage, la force requise), écrits comme sur le HUD
--              (Format.short : « 600 », « 5K ») ;
--   Speed      « Speed 16 » : vitesse conseillée (AdvisedSpeed, un WalkSpeed), Format.short.
--
-- Couleur du texte de Damage et de Speed, chez le joueur local (5.3 : « verts si le joueur les
-- atteint, orange entre 50 et 99 %, rouges en dessous ») : vert, orange ou rouge d'après les
-- attributs Damage et WalkSpeed du Player. Règle, couleurs et textes sont communs avec les panneaux
-- des arches (ZoneGateController) : Shared/AdvicePanel. Les couleurs sont refaites dès que l'un de
-- ces attributs change : outil équipé, aura, trail, entraînement.
--
-- Point d'accroche :
--   - l'Attachment InfoPoint du magasin (10.4, facultatif), posé par Clément au-dessus de la
--     vitrine : le panneau garde tous les décalages du modèle ;
--   - sans InfoPoint (L-044 : « le code le pose au-dessus de Window ») : la pièce de la vitre Window,
--     celle où WindowController accroche la barre de PV BB_WindowHP, avec un décalage ajouté au
--     StudsOffset du modèle (repère de la caméra, comme la barre). Le bas du panneau passe
--     FALLBACK_GAP au-dessus du haut de la barre (décalage et hauteur en studs de son modèle ; sans
--     lui, le haut de la vitre). S'il tombe alors sur l'enseigne SignPart, il passe FALLBACK_GAP
--     au-dessus d'elle, comme les InfoPoint de Clément. Il avance aussi de FALLBACK_FORWARD vers la
--     caméra, pour ne pas entrer dans la façade ;
--   - ni l'un ni l'autre : pas de panneau, jusqu'à leur arrivée.
-- Streaming : un magasin qui sort du streaming perd son panneau, refait à son retour. Tant qu'il est
-- là, l'arrivée ou le départ d'InfoPoint, de Window ou de SignPart refait l'accroche.
-- Seuls les textes, la couleur du texte de Damage et Speed, l'accroche et, sans InfoPoint, le
-- StudsOffset de la copie sont touchés : ni taille, ni position d'élément, ni style de Clément.
--
-- L-1050 point 19 (Clément, 25/12 ; Features.StoreInfoNear / …Dev) : hors du tuto, plus rien de loin. Le panneau d'un magasin se
-- montre à moins de Shatter.OnGlass.DistHide studs de sa vitrine (la distance où se montre sa barre de PV, WindowController,
-- L-889), juste au-dessus de cette barre et qui la suit : même point de la vitre (le plus proche du joueur, HeadLift au-dessus de
-- lui), même hauteur à l'écran, NEAR_GAP_PX px plus haut. Une valeur que le joueur n'a pas est rouge (plus d'orange). Vitrine
-- cassée ou cachée au joueur : pas de panneau, comme la barre. Pendant le tuto (TutorialStep > 0) : le panneau d'avant, de loin,
-- à l'InfoPoint. Taille et style de Clément inchangés. Coupé : comme avant, exactement.
--
-- Retour de Clément du 25/12, seulement si son modèle porte l'attribut ValuesOnly = true (sinon rien ne change) : Damage et Speed
-- n'écrivent que le nombre (« 320K », l'icône dit déjà Strength ou Speed) ; de près, le panneau grossit depuis son centre en
-- APPEAR s et sort en fondu comme la barre de PV (OnGlass.FadeOut) ; un magasin en remplace un autre : l'ancien finit sa sortie
-- à sa place pendant que le nouveau entre.
--
-- API (client) :
--   StoreInfoController.StoreNameOf(store, zone) -> string
--       Nom anglais du magasin (ou de la zone), le même pour le panneau planté StoreReqSign.
--   StoreInfoController.GetPanels() -> { PanelInfo }
--       Panneaux du joueur local, triés par nom de magasin, pour un test dans Studio (barre de
--       commande côté client) : { Store, Zone, Anchor ("InfoPoint", "Window", ou nil quand le
--       magasin n'a pas encore de panneau), Damage et Speed ("Green", "Orange" ou "Red") }.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Contract = Shared:WaitForChild("Contract")
local Zones = require(Config:WaitForChild("Zones"))
local Attributes = require(Contract:WaitForChild("Attributes"))
local Find = require(Contract:WaitForChild("Find"))
local UI = require(Contract:WaitForChild("UI"))
local Format = require(Shared:WaitForChild("Format"))
-- Textes, couleurs et modèles communs avec les panneaux des arches (ZoneGateController).
local AdvicePanel = require(Shared:WaitForChild("AdvicePanel"))
local SignPose = require(Shared:WaitForChild("SignPose"))
local OnGlass = require(Config:WaitForChild("Shatter")).OnGlass

export type Level = AdvicePanel.Level
export type AnchorKind = "InfoPoint" | "Window"

export type PanelInfo = {
	Store: string,
	Zone: number,
	Anchor: AnchorKind?,
	Damage: Level?,
	Speed: Level?,
}

type Fade = { Object: Instance, Property: string, Value: number }
-- Entrée et sortie douces d'un panneau de près (ValuesOnly) : tailles et transparences du modèle, avancement.
type Soft = {
	Size: UDim2,
	SizeOffset: Vector2,
	Fades: { Fade },
	Point: Attachment?, -- le sien : il reste en place pendant sa sortie
	Grow: number, -- 0 à 1
	Alpha: number, -- 1 à 0
}

type Panel = {
	Store: Model,
	Zone: number,
	Gui: BillboardGui?,
	Soft: Soft?,
	Damage: TextLabel?,
	Speed: TextLabel?,
	DamageLevel: Level?,
	SpeedLevel: Level?,
	Anchor: Instance?, -- InfoPoint, ou la pièce de la vitre (repli)
	AnchorKind: AnchorKind?,
	Pending: boolean, -- accroche à refaire au prochain tour (task.defer)
	Connections: { RBXScriptConnection },
}

local STORE_TAG = "NPCStore" -- contrat 2.1
local INBOX_NAME = "_INBOX_CLEMENT" -- livraisons pas encore posées : ignorées, comme dans WindowService
local TEMPLATE_NAME = "BB_StoreInfo" -- contrat 2.2 (L-044)
local HP_BAR_NAME = "BB_WindowHP" -- barre de PV de Clément (WindowController) : jamais recouverte
local INFO_POINT_NAME = "InfoPoint" -- contrat 10.4, facultatif (L-044)
local WINDOW_NAME = "Window" -- contrat 10.4
local SIGN_NAME = "SignPart" -- contrat 10.4 : l'enseigne du magasin
-- Suivis dans le magasin : leur arrivée ou leur départ refait l'accroche.
local WATCHED: { [string]: boolean } = {
	[INFO_POINT_NAME] = true,
	[WINDOW_NAME] = true,
	[SIGN_NAME] = true,
	[SignPose.POINT_NAME] = true, -- L-772 : un ReqSignPoint Flat cache le panneau
}
-- Texte de L-044 (exemples de Clément : « Mini Mart », « HP 35 », « Damage 1 », « Speed 16 » ;
-- ceux de Damage et de Speed sont dans Shared/AdvicePanel).
local HP_TEXT = "HP %s"
-- Nom d'un magasin : STORE_Z<n>_<Id>, puis une variante éventuelle (_<Variante>, 10.3).
local STORE_NAME_PATTERN = "^STORE_Z%d+_(.+)$"

-- V0 proposé, absent du doc : repli sans InfoPoint, d'après les InfoPoint posés par Clément (relevé
-- Studio du 2026-11-07) : 0,4 stud au-dessus de l'enseigne (zones 2 à 4), 3,05 studs devant la vitre.
local FALLBACK_GAP = 0.4
local FALLBACK_FORWARD = 3.05
-- Cantin 14/12 (Features.StoreInfoFar / …Dev) : distance d'affichage du panneau × 2.
local FAR_FACTOR = 2
-- L-1050 point 19 (V0) : écart entre le haut de la barre de PV et le bas du panneau, à l'écran ; s entre deux recherches du
-- magasin proche.
local NEAR_GAP_PX = 8
local NEAR_CHECK = 0.2
local NEAR_POINT_NAME = "BB_StoreInfo_Aim" -- notre Attachment local de Workspace.Terrain
local TUTORIAL_ATTRIBUTE = "TutorialStep"
local VALUES_ONLY = "ValuesOnly" -- attribut du modèle de Clément (25/12)
local APPEAR = 0.2 -- s, Quad Out (Clément 25/12)
local APPEAR_FROM = 0.05
-- Transparences du fondu de sortie, les mêmes que la barre de PV (WindowController).
local FADE_PROPS = {
	{ "GuiObject", "BackgroundTransparency" },
	{ "TextLabel", "TextTransparency" },
	{ "TextLabel", "TextStrokeTransparency" },
	{ "ImageLabel", "ImageTransparency" },
	{ "UIStroke", "Transparency" },
}
local Features = require(Config:WaitForChild("Features")) :: any
local isDev: boolean = (function(): boolean
	local module = Config:FindFirstChild("ProductIds")
	if module == nil then
		return false
	end
	local ok, result = pcall(require, module :: any)
	return ok and type(result) == "table" and (result :: any).IsDev == true
end)()

local IS_STUDIO = RunService:IsStudio()

local localPlayer = Players.LocalPlayer

local StoreInfoController = {}

local panels: { [Instance]: Panel } = {}
local playerGui: Instance? = nil
local said: { [string]: boolean } = {} -- lignes de Studio déjà écrites, une fois chacune
local near = false -- L-1050 point 19 : panneaux de près (relu au démarrage et quand le tuto commence ou finit)
local nearPanel: Panel? = nil -- le panneau montré, un seul à la fois
local nearPoint: Attachment? = nil
local leaving: { [Panel]: boolean } = {} -- panneaux en train de sortir (ValuesOnly)

local function sayOnce(key: string, message: string, isProblem: boolean?)
	if not IS_STUDIO or said[key] then
		return
	end
	said[key] = true
	if isProblem then
		warn(message)
	else
		print(message)
	end
end

-- Modèles et valeurs ------------------------------------------------------------------------------

-- Billboard modèle de Clément, dans ReplicatedStorage/Assets/UI ou un de ses sous-dossiers (2.2).
local billboard = AdvicePanel.template

-- Nom anglais du magasin (Config/Zones), ou le nom de la zone si son modèle n'y est pas.
local function storeNameOf(store: Instance, zone: Zones.Zone): string
	local rest = string.match(store.Name, STORE_NAME_PATTERN)
	if rest then
		for index, id in zone.StoreIds do
			if rest == id or string.sub(rest, 1, #id + 1) == `{id}_` then
				local name = zone.Stores[index]
				if name then
					return name
				end
			end
		end
	end
	local known: { string } = {}
	for _, id in zone.StoreIds do
		table.insert(known, `STORE_Z{zone.Index}_{id}`)
	end
	sayOnce(
		`name:{store:GetFullName()}`,
		`[StoreInfoController] {store:GetFullName()} : nom absent de Config/Zones (zone {zone.Index} : {table.concat(known, " ou ")}), le panneau affiche le nom de la zone « {zone.Theme} »`,
		true
	)
	return zone.Theme
end

-- Partagé avec les panneaux plantés StoreReqSign (StoreReqSignController, L-108 point 5).
StoreInfoController.StoreNameOf = storeNameOf

-- Élément texte du panneau (contrat 2.2), ou nil (une ligne en Studio ; le ContractChecker le signale).
local function label(gui: Instance, name: string): TextLabel?
	local found = Find.path(gui, name)
	if found and found:IsA("TextLabel") then
		return found :: TextLabel
	end
	sayOnce(`element:{name}`, `[StoreInfoController] {TEMPLATE_NAME}.{name} introuvable ou pas un TextLabel : ignoré`, true)
	return nil
end

-- Repli sans InfoPoint ------------------------------------------------------------------------------

-- Bas et haut (Y du monde) de la boîte d'une pièce ou d'un modèle, ou nil.
local verticalSpan = AdvicePanel.verticalSpan

-- Pièce de la vitre où s'accroche la barre de PV (même choix que WindowController).
local function windowPart(store: Model): BasePart?
	local window = store:FindFirstChild(WINDOW_NAME) or store:FindFirstChild(WINDOW_NAME, true)
	if window and window:IsA("BasePart") then
		return window
	elseif window and window:IsA("Model") then
		local primary = window.PrimaryPart
		if primary then
			return primary
		end
		local first = window:FindFirstChildWhichIsA("BasePart", true)
		return if first then first :: BasePart else nil
	end
	return nil
end

-- Haut de la barre de PV, en studs au-dessus du centre de `part` : décalage et hauteur en studs du
-- modèle BB_WindowHP (son bas est à SizeOffset près au point d'accroche), sinon le haut de la vitre.
local function barTopOf(part: BasePart): number
	local bar = billboard(HP_BAR_NAME)
	if bar then
		return bar.StudsOffset.Y + (bar.SizeOffset.Y + 0.5) * bar.Size.Y.Scale
	end
	local _, top = verticalSpan(part)
	return if top then top - part.Position.Y else 0
end

-- Décalage du panneau de repli (à ajouter au StudsOffset du modèle), voir l'en-tête.
local function fallbackOffset(store: Model, part: BasePart, template: BillboardGui): Vector3
	local center = part.Position.Y
	local height = template.Size.Y.Scale -- hauteur du panneau en studs (sa part en pixels pousse vers le haut)
	local bottom = barTopOf(part) + FALLBACK_GAP
	local signBottom, signTop = verticalSpan(store:FindFirstChild(SIGN_NAME, true))
	if signBottom and signTop and signBottom - center < bottom + height and signTop - center > bottom then
		bottom = signTop - center + FALLBACK_GAP
	end
	-- Le centre du panneau est à SizeOffset × sa taille de son point : son bas doit tomber sur `bottom`.
	return Vector3.new(0, bottom - (template.SizeOffset.Y - 0.5) * height, FALLBACK_FORWARD)
end

-- Panneaux ------------------------------------------------------------------------------------------

local function recolor(panel: Panel)
	local damageLevel: Level, speedLevel: Level = AdvicePanel.levels(localPlayer, Zones[panel.Zone])
	if near then
		damageLevel = if damageLevel == "Orange" then "Red" else damageLevel
		speedLevel = if speedLevel == "Orange" then "Red" else speedLevel
	end
	panel.DamageLevel, panel.SpeedLevel = damageLevel, speedLevel
	local damage, speed = panel.Damage, panel.Speed
	if damage then
		damage.TextColor3 = AdvicePanel.Colors[damageLevel]
	end
	if speed then
		speed.TextColor3 = AdvicePanel.Colors[speedLevel]
	end
end

local function recolorAll()
	for _, panel in panels do
		recolor(panel)
	end
end

local function softOf(gui: BillboardGui): Soft
	local fades: { Fade } = {}
	for _, object in gui:GetDescendants() do
		for _, rule in FADE_PROPS do
			if object:IsA(rule[1]) then
				table.insert(fades, { Object = object, Property = rule[2], Value = (object :: any)[rule[2]] })
			end
		end
	end
	return { Size = gui.Size, SizeOffset = gui.SizeOffset, Fades = fades, Point = nil, Grow = 0, Alpha = 1 }
end

-- Copie du modèle de Clément, textes écrits ; seules les couleurs changent ensuite.
local function build(panel: Panel, template: BillboardGui): BillboardGui
	local zone = Zones[panel.Zone]
	local gui = template:Clone()
	gui.Name = `{TEMPLATE_NAME}_{panel.Store.Name}`
	gui.ResetOnSpawn = false -- survit à la réapparition du personnage, comme les barres de PV
	-- Cantin 14/12 (Features.StoreInfoFar) : les joueurs ne voient le panneau que de trop près ; il se voit de
	-- FAR_FACTOR fois plus loin que la distance du modèle de Clément (0 = sans limite, gardé tel quel).
	if near then
		gui.Enabled = false -- followNear le montre
		gui.MaxDistance = math.huge -- la distance se compte du joueur à la vitre, pas de la caméra
		gui.AlwaysOnTop = true -- comme la barre de PV : jamais coupé par la vitre ni la façade
	elseif Features.StoreInfoFar == true or (Features.StoreInfoFarDev == true and isDev) then
		gui.MaxDistance *= FAR_FACTOR
	end
	local storeName = label(gui, "StoreName")
	if storeName then
		storeName.Text = storeNameOf(panel.Store, zone)
	end
	local hp = label(gui, "HP")
	if hp then
		hp.Text = string.format(HP_TEXT, Format.hp(zone.WindowHP))
	end
	local damage = label(gui, "Damage")
	if damage then
		damage.Text = AdvicePanel.strengthText(zone) -- « Strength 1 » (L-108 point 5)
	end
	local speed = label(gui, "Speed")
	if speed then
		speed.Text = AdvicePanel.speedText(zone)
	end
	if gui:GetAttribute(VALUES_ONLY) == true then
		for _, value in { damage, speed } do
			if value then
				value.Text = (string.gsub(value.Text, "^%a+ ", "")) -- « Strength 320K » : « 320K »
			end
		end
		panel.Soft = if near then softOf(gui) else nil
	end
	panel.Damage, panel.Speed = damage, speed
	return gui
end

local function clearGui(panel: Panel)
	if nearPanel == panel then
		nearPanel = nil
	end
	local gui, soft = panel.Gui, panel.Soft
	panel.Gui, panel.Damage, panel.Speed, panel.Soft = nil, nil, nil, nil
	panel.Anchor, panel.AnchorKind = nil, nil
	leaving[panel] = nil
	if soft and soft.Point then
		soft.Point:Destroy()
	end
	if gui then
		gui:Destroy()
	end
end

-- Pose ou refait le panneau d'un magasin : accroche, décalage de repli, couleurs.
local function place(panel: Panel)
	panel.Pending = false
	local store = panel.Store
	if panels[store] ~= panel then
		return -- magasin oublié entre-temps (sorti du streaming)
	end
	-- L-772 (12/12) : un magasin dont le ReqSignPoint porte Flat = true (Features.StoreReqSignFlat) a son panneau de zone
	-- couché devant la vitre (StoreReqSignController) : plus de BB_StoreInfo en hauteur pour lui.
	if SignPose.storeIsFlat(store) then
		clearGui(panel)
		return
	end
	local anchor: Instance? = nil
	local kind: AnchorKind? = nil
	local part: BasePart? = nil
	local info = if near then nil else store:FindFirstChild(INFO_POINT_NAME, true)
	if info and info:IsA("Attachment") then
		anchor, kind = info, "InfoPoint"
	else
		part = windowPart(store)
		if part then
			anchor, kind = part, "Window"
		end
	end
	local template = billboard(TEMPLATE_NAME)
	local parent = playerGui
	if template == nil then
		sayOnce(
			"template",
			`[StoreInfoController] {TEMPLATE_NAME} absent de ReplicatedStorage.{table.concat(UI.BillboardFolder, ".")} : pas de panneau d'approche (L-044)`
		)
	end
	if anchor == nil or template == nil or parent == nil then
		clearGui(panel)
		return
	end
	local existing = panel.Gui
	local gui: BillboardGui = if existing and existing.Parent ~= nil then existing else build(panel, template)
	panel.Gui = gui
	if not near then
		gui.Adornee = anchor
	end
	if near then
		gui.StudsOffset = Vector3.zero -- followNear pose le point et la hauteur
	elseif part then
		gui.StudsOffset = template.StudsOffset + fallbackOffset(store, part, template)
		sayOnce(
			`fallback:{store:GetFullName()}`,
			`[StoreInfoController] {store:GetFullName()} : pas d'{INFO_POINT_NAME}, panneau posé au-dessus de la vitre (L-044)`
		)
	else
		gui.StudsOffset = template.StudsOffset
	end
	panel.Anchor, panel.AnchorKind = anchor, kind
	if gui.Parent ~= parent then
		gui.Parent = parent
	end
	recolor(panel)
end

local function schedule(panel: Panel)
	if not panel.Pending then
		panel.Pending = true
		task.defer(place, panel)
	end
end

local function inMap(instance: Instance): boolean
	if not instance:IsDescendantOf(Workspace) then
		return false
	end
	local inbox = Workspace:FindFirstChild(INBOX_NAME)
	return inbox == nil or not instance:IsDescendantOf(inbox)
end

local function track(instance: Instance)
	if panels[instance] ~= nil or not instance:IsA("Model") or not inMap(instance) then
		return
	end
	local zone = instance:GetAttribute(Attributes.Zone.Name)
	if type(zone) ~= "number" or Zones[zone] == nil then
		sayOnce(
			`zone:{instance:GetFullName()}`,
			`[StoreInfoController] {instance:GetFullName()} : attribut {Attributes.Zone.Name} invalide ({zone}), pas de panneau`,
			true
		)
		return
	end
	local panel: Panel = {
		Store = instance :: Model,
		Zone = zone,
		Gui = nil,
		Soft = nil,
		Damage = nil,
		Speed = nil,
		DamageLevel = nil,
		SpeedLevel = nil,
		Anchor = nil,
		AnchorKind = nil,
		Pending = false,
		Connections = {},
	}
	panels[instance] = panel
	-- Streaming : InfoPoint, Window et SignPart peuvent arriver après le magasin, ou repartir avant lui.
	local function onDescendant(descendant: Instance)
		if
			WATCHED[descendant.Name]
			or descendant == panel.Anchor
			or (panel.Anchor == nil and descendant:IsA("BasePart"))
		then
			schedule(panel)
		end
	end
	table.insert(panel.Connections, instance.DescendantAdded:Connect(onDescendant))
	table.insert(panel.Connections, instance.DescendantRemoving:Connect(onDescendant))
	place(panel)
end

local function untrack(instance: Instance)
	local panel = panels[instance]
	if panel == nil then
		return
	end
	panels[instance] = nil
	for _, connection in panel.Connections do
		connection:Disconnect()
	end
	table.clear(panel.Connections)
	clearGui(panel)
end

-- L-1050 point 19 : le panneau de près -------------------------------------------------------------

local function nearOn(): boolean
	if not (Features.StoreInfoNear == true or (Features.StoreInfoNearDev == true and isDev)) then
		return false
	end
	local step = localPlayer:GetAttribute(TUTORIAL_ATTRIBUTE)
	return not (type(step) == "number" and step > 0)
end

local function rootPosition(): Vector3?
	local character = localPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then (root :: BasePart).Position else nil
end

-- Point de la vitre le plus proche de `position` ; nil : pas de vitre, cassée, ou cachée au joueur (WindowController fait de même).
local function glassPoint(panel: Panel, position: Vector3): Vector3?
	local store = panel.Store
	local window = store:FindFirstChild(WINDOW_NAME) or store:FindFirstChild(WINDOW_NAME, true)
	if window == nil or window:GetAttribute("Broken") == true or window:GetAttribute("HiddenInsideLocal") == true then
		return nil
	end
	local frame: CFrame, size: Vector3
	if window:IsA("BasePart") then
		frame, size = window.CFrame, window.Size
	elseif window:IsA("Model") then
		frame, size = window:GetBoundingBox()
	else
		return nil
	end
	local p, h = frame:PointToObjectSpace(position), size / 2
	return (frame:PointToWorldSpace(Vector3.new(math.clamp(p.X, -h.X, h.X), math.clamp(p.Y, -h.Y, h.Y), math.clamp(p.Z, -h.Z, h.Z))))
end

local function aimAttachment(soft: Soft?): Attachment
	local current = if soft then soft.Point else nearPoint
	if current and current.Parent ~= nil then
		return current
	end
	local created = Instance.new("Attachment")
	created.Name = NEAR_POINT_NAME
	created.Parent = Workspace.Terrain -- Terrain au centre du monde : Position = point du monde
	if soft then
		soft.Point = created
	else
		nearPoint = created
	end
	return created
end

-- Entrée et sortie douces (ValuesOnly) --

local function setAlpha(soft: Soft, alpha: number)
	if soft.Alpha == alpha then
		return
	end
	soft.Alpha = alpha
	for _, fade in soft.Fades do
		(fade.Object :: any)[fade.Property] = 1 - (1 - fade.Value) * alpha
	end
end

-- Une image de l'entrée ; montré de nouveau pendant sa sortie : il reprend où il en est, sans clignoter.
local function grow(soft: Soft, gui: BillboardGui, dt: number)
	if not gui.Enabled then
		soft.Grow = 0
	end
	setAlpha(soft, math.min(1, soft.Alpha + dt / OnGlass.FadeOut))
	if soft.Grow >= 1 then
		return
	end
	soft.Grow = math.min(1, soft.Grow + dt / APPEAR)
	local s = math.max(APPEAR_FROM, 1 - (1 - soft.Grow) ^ 2)
	local size = soft.Size
	gui.Size = UDim2.new(size.X.Scale * s, size.X.Offset * s, size.Y.Scale * s, size.Y.Offset * s)
	gui.SizeOffset = soft.SizeOffset / s -- son centre ne bouge pas
end

-- Le panneau s'en va : en fondu (ValuesOnly), sinon tout de suite.
local function dismiss(panel: Panel)
	local gui = panel.Gui
	if gui == nil or not gui.Enabled then
		return
	elseif panel.Soft then
		leaving[panel] = true
	else
		gui.Enabled = false
	end
end

local function stepLeaving(dt: number)
	for panel in leaving do
		local gui, soft = panel.Gui, panel.Soft
		if gui == nil or soft == nil then
			leaving[panel] = nil
			continue
		end
		setAlpha(soft, math.max(0, soft.Alpha - dt / OnGlass.FadeOut))
		if soft.Alpha <= 0 then
			leaving[panel] = nil
			gui.Enabled = false
			setAlpha(soft, 1)
		end
	end
end

-- Le panneau montré : celui de la vitre la plus proche à portée ; tous les autres restent éteints.
local function pickNear()
	local position = if near then rootPosition() else nil
	local best: Panel? = nil
	local bestDistance: number = OnGlass.DistHide
	if position then
		for _, panel in panels do
			local point = if panel.Gui then glassPoint(panel, position) else nil
			local distance = if point then (point - position).Magnitude else math.huge
			if distance <= bestDistance then
				best, bestDistance = panel, distance
			end
		end
	end
	local old = nearPanel
	if old ~= best then
		nearPanel = best
		if old then
			dismiss(old)
		end
	end
end

-- Chaque image, tant qu'un panneau est montré : le point de la barre de PV sur la vitre, le panneau NEAR_GAP_PX au-dessus d'elle.
local function followNear(dt: number)
	local panel = nearPanel
	local gui = if panel then panel.Gui else nil
	local position = rootPosition()
	local camera = Workspace.CurrentCamera
	if panel == nil or gui == nil or position == nil or camera == nil then
		return
	end
	local aim = glassPoint(panel, position)
	local target = if aim then glassPoint(panel, Vector3.new(aim.X, position.Y + OnGlass.HeadLift, aim.Z)) else nil
	if target == nil then
		dismiss(panel)
		return
	end
	local soft = panel.Soft
	leaving[panel] = nil
	local point = aimAttachment(soft)
	local shown = if gui.Enabled then point.Position:Lerp(target, 1 - math.exp(-3 * dt / OnGlass.Smooth)) else target
	point.Position = shown
	-- Haut de la barre de PV au contact, en px au-dessus du point (WindowController : centre à AimLiftPx, hauteur = largeur ×
	-- HeightRatio) ; plus loin la barre rétrécit, le panneau reste au-dessus. En studs à la distance du point, où 1 stud fait
	-- hauteur d'écran / (2 × tan(champ / 2) × distance) px.
	local view = camera.ViewportSize
	local bar = math.clamp(view.X * OnGlass.WidthFraction, OnGlass.MinWidthPx, OnGlass.MaxWidthPx) * OnGlass.HeightRatio
	local depth = math.max(1, (shown - camera.CFrame.Position):Dot(camera.CFrame.LookVector))
	local studsPerPx = 2 * math.tan(math.rad(camera.FieldOfView) / 2) * depth / math.max(1, view.Y)
	gui.StudsOffset = Vector3.new(0, (OnGlass.AimLiftPx + bar / 2 + NEAR_GAP_PX) * studsPerPx, 0)
	gui.Adornee = point
	if soft then
		grow(soft, gui, dt)
	end
	gui.Enabled = true
end

-- Tuto commencé ou fini : tous les panneaux refaits dans l'autre pose.
local function refreshMode()
	local wanted = nearOn()
	if wanted == near then
		return
	end
	near = wanted
	for _, panel in panels do
		clearGui(panel)
		place(panel)
	end
end

-- API -----------------------------------------------------------------------------------------------

function StoreInfoController.GetPanels(): { PanelInfo }
	local list: { PanelInfo } = {}
	for store, panel in panels do
		local shown = panel.Gui ~= nil
		table.insert(list, {
			Store = store.Name,
			Zone = panel.Zone,
			Anchor = panel.AnchorKind,
			Damage = if shown then panel.DamageLevel else nil,
			Speed = if shown then panel.SpeedLevel else nil,
		})
	end
	table.sort(list, function(a: PanelInfo, b: PanelInfo): boolean
		return a.Store < b.Store
	end)
	return list
end

function StoreInfoController.Start()
	playerGui = localPlayer:WaitForChild("PlayerGui")
	for _, attribute in { AdvicePanel.DamageAttribute, AdvicePanel.SpeedAttribute } do
		localPlayer:GetAttributeChangedSignal(attribute):Connect(recolorAll)
	end
	near = nearOn()
	if Features.StoreInfoNear == true or (Features.StoreInfoNearDev == true and isDev) then
		localPlayer:GetAttributeChangedSignal(TUTORIAL_ATTRIBUTE):Connect(refreshMode)
		local elapsed = NEAR_CHECK
		RunService.Heartbeat:Connect(function(dt: number)
			elapsed += dt
			if elapsed >= NEAR_CHECK then
				elapsed = 0
				pickNear()
			end
			if nearPanel then
				followNear(dt)
			end
			stepLeaving(dt)
		end)
	end
	-- Avec StreamingEnabled, les magasins arrivent et repartent avec la zone autour du joueur.
	CollectionService:GetInstanceAddedSignal(STORE_TAG):Connect(track)
	CollectionService:GetInstanceRemovedSignal(STORE_TAG):Connect(untrack)
	for _, store in CollectionService:GetTagged(STORE_TAG) do
		track(store)
	end
	if IS_STUDIO then
		local shown, fallback = 0, 0
		for _, panel in panels do
			if panel.Gui then
				shown += 1
				if panel.AnchorKind == "Window" then
					fallback += 1
				end
			end
		end
		print(`[StoreInfoController] {shown} panneau(x) de magasin, dont {fallback} sans InfoPoint (au-dessus de la vitre)`)
	end
end

return StoreInfoController

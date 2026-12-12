--!nonstrict
-- ui014_textes_auras.luau (UI-014, demande de Cantin L-773 point 4 + demande de Clément du 12/12 sur le titre « Aura Shop »).
-- Les auras sont retirées depuis le 07/12 : seuls les trails restent. Ce script change les textes d'UI qui parlent encore
-- d'« aura » (ScreenGuis de StarterGui) et SCANNE tout StarterGui et ReplicatedStorage/Assets/UI pour lister ce qu'il reste.
-- À lancer en Edit par l'exécutant Studio, dans le LAB (ou le DEV), jamais le TEST. NON LANCÉ à l'écriture de ce fichier.
--
-- 1er lancement : laisser DRY_RUN = true et RENVOYER la sortie : la liste « NON TRAITÉ » dit les textes « aura » que
-- l'inventaire en lecture seule n'avait pas vus (le MCP de Studio ne sait pas exécuter du Luau).
--
-- Constantes :
--   DRY_RUN = true : rien n'est écrit ; le script liste ses changements et ses restes.
--   RENAME_HIDDEN_AURAS_TAB = false : l'onglet Tabs.AurasTab est masqué à l'exécution par AuraShopController (il le restaure
--     « à l'identique ») ; ne pas le renommer. À true seulement si Cantin supprime ce masquage.
--   RENAME_ADMIN_AURA_BUTTON = false : UI_Admin ... KindRow.AuraKindButton (commande admin GiveAura) : outil de Clément et
--     de Cantin, jamais vu d'un joueur ; garder « Aura » tant que la commande existe. Cantin décide.
--   WIDEN_TRAIL_SHOP_LIST = false : à true APRÈS que Cantin masque Tabs.TrailsTab par le code (il ne reste alors qu'un onglet) :
--     la liste de cartes prend la place de la colonne d'onglets vide (Position 0.015, Size 0.97 au lieu de 0.135, 0.85 ;
--     maquette Figma « Boutique Trail Shop »). La fenêtre ne bouge pas : elle reste centrée, même taille.
-- Sauvegarde : copie des ScreenGuis touchés dans ServerStorage/MapBackups/<date>_UI_textes_auras_avant. Rejouable.
-- Aucun script laissé dans l'UI.

local DRY_RUN = true
local RENAME_HIDDEN_AURAS_TAB = false
local RENAME_ADMIN_AURA_BUTTON = false
local WIDEN_TRAIL_SHOP_LIST = false

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local BACKUP_TAG = "UI_textes_auras_avant"

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")

assert(RunService:IsEdit(), "ui014_textes_auras : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`ui014_textes_auras : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

-- Textes à changer : chemin depuis StarterGui, propriété, texte actuel (doit correspondre), texte de remplacement (anglais).
-- Le texte de remplacement suit celui du code quand il existe (AuraShopController.OBJECT_TEXT_TRAILS = « Trail Shop »).
local REPLACEMENTS = {
	{
		path = "UI_AuraShop.Root.Header.Title",
		from = "Aura Shop",
		to = "Trail Shop",
		note = "titre de la boutique (demande de Clément) ; même mot que l'invite du code",
	},
	{
		path = "UI_Rebirth.Root.Window.Body.Columns.Inner.Lose.LoseList.Row5.RowLabel",
		from = "Auras & Trails",
		to = "Trails",
		note = "ce qu'on perd à la renaissance",
	},
	{
		path = "UI_Rebirth.Root.Window.Body.Columns.Inner.Gain.GainList.Row2.RowLabel",
		from = "Rebirth Aura",
		to = "Rebirth Bonus",
		note = "texte de repli : RebirthController l'écrase par tier.RewardText",
	},
	{
		path = "UI_Settings.Root.Window.RowsScroll.Rows.OthersFxRow.RowLabel",
		from = "OTHERS' AURAS",
		to = "OTHERS' TRAILS",
		note = "réglage « effets des autres joueurs »",
	},
	{
		path = "UI_Settings.Root.Window.RowsScroll.Rows.OthersFxRow.RowHint",
		from = "Auras & trails of other players",
		to = "Trails of other players",
		note = "sous-titre du réglage",
	},
	{
		path = "UI_Settings.Root.Window.RowsScroll.Rows.VfxRow.RowHint",
		from = "Auras, trails & particles",
		to = "Trails & particles",
		note = "sous-titre du réglage des effets",
	},
}
-- Onglet masqué à l'exécution : renommé seulement si RENAME_HIDDEN_AURAS_TAB (les deux étiquettes, texte et ombre).
local HIDDEN_TAB = {
	{ path = "UI_AuraShop.Root.Tabs.AurasTab.TabLabel", from = "Auras", to = "Trails" },
	{ path = "UI_AuraShop.Root.Tabs.AurasTab.LabelShadow", from = "Auras", to = "Trails" },
}
local ADMIN_BUTTON = {
	{ path = "UI_Admin.Root.Body.GiveSection.KindRow.AuraKindButton.Label", from = "Aura", to = "Trail" },
}

-- Aides ---------------------------------------------------------------------------------------------------------------
local function resolve(root: Instance, path: string): Instance?
	local node: Instance? = root
	for _, name in string.split(path, ".") do
		node = node and node:FindFirstChild(name)
		if not node then
			return nil
		end
	end
	return node
end

local function containsAura(text: string): boolean
	return string.find(string.lower(text), "aura", 1, true) ~= nil
end

local function textProps(inst: Instance): { string }
	if inst:IsA("TextLabel") or inst:IsA("TextButton") then
		return { "Text" }
	elseif inst:IsA("TextBox") then
		return { "Text", "PlaceholderText" }
	end
	return {}
end

local function screenGuiOf(inst: Instance): Instance?
	local node: Instance? = inst
	while node and node.Parent do
		if node.Parent == StarterGui or node.Parent.Name == "UI" and node.Parent.Parent and node.Parent.Parent.Name == "Assets" then
			return node
		end
		node = node.Parent
	end
	return nil
end

-- 1. Changements prévus -----------------------------------------------------------------------------------------------
local plan = {} -- { inst, prop, from, to, note }
local handled = {} -- inst -> true (pour ne pas les redire dans les restes)
local problems = {}

local function plan_(list, label)
	for _, r in list do
		local inst = resolve(StarterGui, r.path)
		if not inst then
			table.insert(problems, `{label} : introuvable : {r.path}`)
		elseif not (inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox")) then
			table.insert(problems, `{label} : pas un texte : {r.path} ({inst.ClassName})`)
		else
			handled[inst] = true
			local current = (inst :: any).Text
			if current == r.to then
				table.insert(problems, `{label} : déjà fait : {r.path}`)
			elseif current ~= r.from then
				table.insert(problems, `{label} : texte différent de {string.format("%q", r.from)} : {r.path} = {string.format("%q", current)}`)
			else
				table.insert(plan, { inst = inst, prop = "Text", from = r.from, to = r.to, note = r.note, path = r.path })
			end
		end
	end
end

plan_(REPLACEMENTS, "texte")
if RENAME_HIDDEN_AURAS_TAB then
	plan_(HIDDEN_TAB, "onglet Auras")
else
	for _, r in HIDDEN_TAB do
		local inst = resolve(StarterGui, r.path)
		if inst then
			handled[inst] = true
		end
	end
end
if RENAME_ADMIN_AURA_BUTTON then
	plan_(ADMIN_BUTTON, "admin")
else
	for _, r in ADMIN_BUTTON do
		local inst = resolve(StarterGui, r.path)
		if inst then
			handled[inst] = true
		end
	end
end

-- 2. Scan de tout ce qui parle encore d'aura ---------------------------------------------------------------------------
local leftovers = {} -- textes « aura » non traités
local scanned = 0
local function scan(root: Instance, label: string)
	for _, inst in root:GetDescendants() do
		for _, prop in textProps(inst) do
			scanned += 1
			local value = (inst :: any)[prop]
			if type(value) == "string" and value ~= "" and containsAura(value) and not (handled[inst] and prop == "Text") then
				table.insert(leftovers, `{label}/{inst:GetFullName()} .{prop} = {string.format("%q", value)}`)
			end
		end
	end
end
scan(StarterGui, "StarterGui")
local assets = ReplicatedStorage:FindFirstChild("Assets")
local billboards = assets and assets:FindFirstChild("UI")
if billboards then
	scan(billboards, "Assets/UI")
end

-- 3. Rapport ----------------------------------------------------------------------------------------------------------
print(`[UI-014 textes] {if DRY_RUN then "DRY_RUN, rien n'est écrit" else "écriture"} ; {scanned} textes lus (StarterGui + Assets/UI)`)
for _, p in plan do
	print(`  CHANGER {p.path} : {string.format("%q", p.from)} -> {string.format("%q", p.to)}  ({p.note})`)
end
for _, p in problems do
	print(`  A VOIR   {p}`)
end
print(`[UI-014 textes] NON TRAITÉ (texte « aura » restant, à décider) : {#leftovers}`)
for _, l in leftovers do
	print(`  RESTE    {l}`)
end
if WIDEN_TRAIL_SHOP_LIST then
	print("  ELARGIR  UI_AuraShop.Root.List : Position {0.015,0},{0.194,0} ; Size {0.97,0},{0.804,0} (Tabs.TrailsTab masqué par le code)")
end
if DRY_RUN then
	return
end

-- 4. Sauvegarde puis écriture ------------------------------------------------------------------------------------------
local touched = {}
for _, p in plan do
	local gui = screenGuiOf(p.inst)
	if gui then
		touched[gui] = true
	end
end
if WIDEN_TRAIL_SHOP_LIST then
	local shop = StarterGui:FindFirstChild("UI_AuraShop")
	if shop then
		touched[shop] = true
	end
end

local backups = ServerStorage:FindFirstChild("MapBackups") or Instance.new("Folder")
backups.Name = "MapBackups"
backups.Parent = ServerStorage
local folderName = `{os.date("!%Y-%m-%d")}_{BACKUP_TAG}`
local backup = backups:FindFirstChild(folderName)
if backup then
	backup:Destroy()
end
backup = Instance.new("Folder")
backup.Name = folderName
backup.Parent = backups
for gui in touched do
	gui:Clone().Parent = backup
end

for _, p in plan do
	(p.inst :: any)[p.prop] = p.to
end

if WIDEN_TRAIL_SHOP_LIST then
	local shop = StarterGui:FindFirstChild("UI_AuraShop")
	local list = shop and resolve(shop, "Root.List")
	if list and list:IsA("GuiObject") then
		list.Position = UDim2.new(0.015, 0, 0.194, 0)
		list.Size = UDim2.new(0.97, 0, 0.804, 0)
	else
		warn("[UI-014 textes] UI_AuraShop.Root.List introuvable : liste non élargie.")
	end
end

print(`[UI-014 textes] {#plan} texte(s) changé(s) ; sauvegarde : ServerStorage/MapBackups/{folderName} ({(function() local n = 0 for _ in touched do n += 1 end return n end)()} ScreenGui).`)

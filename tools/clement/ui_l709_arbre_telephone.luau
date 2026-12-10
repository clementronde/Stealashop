--!nonstrict
-- ui_l709_arbre_telephone.luau (L-709, Cantin 10/12 : arbre de compétences sur téléphone). À lancer en Edit, dans le DEV
-- ou le LAB (jamais le TEST), par l'exécutant Studio.
--
-- Seuls changements, sur StarterGui/UI_SkillTree (aucun nom, aucune couleur, aucune taille ne change) :
--   1. Zone sûre : ScreenInsets None -> CoreUISafeInsets (les 21 autres écrans à boutons le sont déjà) : InfoPanel et les
--      tuiles sortent de l'encoche et des coins arrondis.
--   2. Bouton Fermer : CloseButton passe du coin bas droit (AnchorPoint 1,1 ; Position 0,985 / 0,975, sur la zone du bouton
--      de saut du téléphone, qui reste affiché arbre ouvert) au coin HAUT droit (AnchorPoint 1,0 ; Position 0,985 /
--      {0,02 ; 8}, même hauteur que la pastille d'argent CashPill). Même taille (44 px de haut au moins), loin du saut
--      et du joystick. Rien d'autre n'est en haut à droite.
--   3. (POINT3 = true seulement, voir plus bas) Tuiles qui flottent : Tile_Next1 (Traps) à la place de Tile_ShopLevel
--      ({0,4 ; 0,313846}, elle touche RootTile et Tile_Glass) et Tile_Next2 (« ??? ») à celle de Tile_Cameras
--      ({0,6 ; 0,313846}). ATTENTION : seulement quand SkillTreeV2 est allumé là où l'écran sert. Éteint, Tile_ShopLevel et
--      Tile_Cameras s'affichent encore à ces places et les tuiles se superposeraient. SkillTreeV2 est éteint en PROD à la
--      sortie (T-643) : POINT3 reste false tant que Cantin ne l'allume pas (L-709).
--
-- DRY_RUN = true : rien n'est écrit. ROLLBACK = true : remet les valeurs d'avant (points 1 et 2, et 3 si POINT3).
-- Garde : chaque valeur doit être l'ancienne ou la nouvelle, sinon arrêt sans rien écrire. Vérifie ensuite que rien
-- d'autre n'a changé dans l'écran. Aucun script laissé dans l'UI.

local DRY_RUN = true
local ROLLBACK = false
local POINT3 = false

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081

local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local ChangeHistoryService = game:GetService("ChangeHistoryService")

assert(RunService:IsEdit(), "ui_l709 : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`ui_l709 : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

local gui = StarterGui:FindFirstChild("UI_SkillTree")
assert(gui and gui:IsA("ScreenGui"), "ui_l709 : UI_SkillTree introuvable dans StarterGui.")
local close = gui:FindFirstChild("CloseButton")
assert(close and close:IsA("GuiButton"), "ui_l709 : UI_SkillTree.CloseButton introuvable.")
local tree = gui:FindFirstChild("Tree")
assert(tree, "ui_l709 : UI_SkillTree.Tree introuvable.")

-- { objet, propriété, ancienne valeur, nouvelle valeur, libellé }
local changes = {
	{ gui, "ScreenInsets", Enum.ScreenInsets.None, Enum.ScreenInsets.CoreUISafeInsets, "UI_SkillTree.ScreenInsets" },
	{ close, "AnchorPoint", Vector2.new(1, 1), Vector2.new(1, 0), "CloseButton.AnchorPoint" },
	{ close, "Position", UDim2.new(0.985, 0, 0.975, 0), UDim2.new(0.985, 0, 0.02, 8), "CloseButton.Position" },
}
if POINT3 then
	local next1 = tree:FindFirstChild("Tile_Next1")
	local next2 = tree:FindFirstChild("Tile_Next2")
	assert(next1 and next2, "ui_l709 : Tile_Next1 ou Tile_Next2 introuvable.")
	table.insert(changes, { next1, "Position", UDim2.new(0.3, 0, 0.127692, 0), UDim2.new(0.4, 0, 0.313846, 0), "Tile_Next1.Position" })
	table.insert(changes, { next2, "Position", UDim2.new(0.7, 0, 0.127692, 0), UDim2.new(0.6, 0, 0.313846, 0), "Tile_Next2.Position" })
end

local function same(a, b): boolean
	if typeof(a) == "UDim2" then
		return math.abs(a.X.Scale - b.X.Scale) < 1e-4 and math.abs(a.Y.Scale - b.Y.Scale) < 1e-4 and a.X.Offset == b.X.Offset and a.Y.Offset == b.Y.Offset
	elseif typeof(a) == "Vector2" then
		return (a - b).Magnitude < 1e-4
	end
	return a == b
end

-- Instantané de tout l'écran (hors propriétés changées), pour vérifier que rien d'autre ne bouge.
local WATCH = { "Position", "Size", "AnchorPoint", "Visible", "ZIndex", "BackgroundColor3", "BackgroundTransparency", "Text", "Image" }
local function snapshot(): { [string]: string }
	local snap = {}
	for _, d in gui:GetDescendants() do
		if d:IsA("GuiObject") then
			for _, prop in WATCH do
				local ok, value = pcall(function()
					return (d :: any)[prop]
				end)
				if ok then
					snap[d:GetFullName() .. "." .. prop] = tostring(value)
				end
			end
		end
	end
	return snap
end

local lines = {}
local plan = {}
for _, c in changes do
	local obj, prop, old, new, label = c[1], c[2], c[3], c[4], c[5]
	local from, to = old, new
	if ROLLBACK then
		from, to = new, old
	end
	local current = (obj :: any)[prop]
	if same(current, to) then
		table.insert(lines, `{label} : déjà à {tostring(to)}`)
	elseif same(current, from) then
		table.insert(lines, `{label} : {tostring(from)} -> {tostring(to)}`)
		table.insert(plan, { obj, prop, to, label })
	else
		local text = `ui_l709 : ARRET, {label} vaut {tostring(current)} (attendu {tostring(from)}), rien écrit.`
		print(text)
		return text
	end
end

if not DRY_RUN and #plan > 0 then
	local before = snapshot()
	local recording = ChangeHistoryService:TryBeginRecording("L-709 arbre téléphone")
	for _, p in plan do
		(p[1] :: any)[p[2]] = p[3]
	end
	if recording then
		ChangeHistoryService:FinishRecording(recording, Enum.FinishRecordingOperation.Commit)
	end
	local after = snapshot()
	local changed = {}
	for key, value in after do
		if before[key] ~= value then
			local expected = false
			for _, p in plan do
				if key == p[1]:GetFullName() .. "." .. p[2] then
					expected = true
				end
			end
			if not expected then
				table.insert(changed, key)
			end
		end
	end
	table.insert(lines, if #changed == 0 then "Vérification : tout le reste de l'écran est identique." else "ATTENTION, autres changements : " .. table.concat(changed, ", "))
end

table.insert(lines, `{if DRY_RUN then "[DRY_RUN] " else ""}{if ROLLBACK then "ROLLBACK " else ""}ui_l709 : {#plan} changement(s){if POINT3 then " (point 3 compris)" else " (point 3 non fait : POINT3 = false)"}.`)
local text = table.concat(lines, "\n")
print(text)
return text

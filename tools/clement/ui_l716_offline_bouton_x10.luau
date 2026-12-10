--!nonstrict
-- ui_l716_offline_bouton_x10.luau (L-716, Cantin 10/12 : « le bouton offline cash x10, le bouton violet, est peut-être un
-- peu trop gros »). À lancer en Edit, dans le DEV ou le LAB (jamais le TEST), par l'exécutant Studio.
--
-- Seul changement : StarterGui/UI_Offline.Root.Window.DoubleButton.Size, réduite de 15 % en largeur et en hauteur
-- (0,40 × 0,26 -> 0,34 × 0,221 de la fenêtre). Même centre (AnchorPoint 0,5 ; Position inchangée), mêmes proportions :
-- tout ce qui est dedans (icône Robux, prix, étiquette ×10, étincelles) rétrécit d'autant, sans changer de place relative.
-- Rien d'autre : ni ClaimButton, ni les textes, ni les couleurs, ni les noms. UISizeConstraint (44 px de haut au moins)
-- gardé. Il reste plus haut que CLAIM (0,221 contre 0,16 de la fenêtre, avant 0,26) : toujours le bouton le plus visible.
-- Hauteur en pixels à relever par l'exécutant sur la copie CoreGui (844 × 390 et 1920 × 1080).
--
-- DRY_RUN = true : rien n'est écrit. ROLLBACK = true : remet 0,40 × 0,26. Garde : s'arrête si la taille trouvée n'est ni
-- l'ancienne ni la nouvelle. Aucun script laissé dans l'UI.

local DRY_RUN = true
local ROLLBACK = false

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local OLD = UDim2.fromScale(0.4, 0.26)
local NEW = UDim2.fromScale(0.34, 0.221)

local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local ChangeHistoryService = game:GetService("ChangeHistoryService")

assert(RunService:IsEdit(), "ui_l716 : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`ui_l716 : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

local gui = StarterGui:FindFirstChild("UI_Offline")
local button = gui and gui:FindFirstChild("DoubleButton", true)
assert(button and button:IsA("GuiButton"), "ui_l716 : UI_Offline.DoubleButton introuvable.")

local function same(a: UDim2, b: UDim2): boolean
	return math.abs(a.X.Scale - b.X.Scale) < 1e-3
		and math.abs(a.Y.Scale - b.Y.Scale) < 1e-3
		and a.X.Offset == b.X.Offset
		and a.Y.Offset == b.Y.Offset
end

local from, to = OLD, NEW
if ROLLBACK then
	from, to = NEW, OLD
end
local current = button.Size
local text
if same(current, to) then
	text = `ui_l716 : DoubleButton déjà à {tostring(to)}, rien à faire.`
elseif not same(current, from) then
	text = `ui_l716 : ARRET, DoubleButton à {tostring(current)} (attendu {tostring(from)}), rien changé.`
else
	text = `{if DRY_RUN then "[DRY_RUN] " else ""}ui_l716 : DoubleButton.Size {tostring(from)} -> {tostring(to)} ; Position {tostring(button.Position)} et AnchorPoint {tostring(button.AnchorPoint)} inchangés.`
	if not DRY_RUN then
		local recording = ChangeHistoryService:TryBeginRecording("L-716 DoubleButton")
		button.Size = to
		if recording then
			ChangeHistoryService:FinishRecording(recording, Enum.FinishRecordingOperation.Commit)
		end
	end
end
print(text)
return text

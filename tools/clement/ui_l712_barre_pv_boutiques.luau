--!nonstrict
-- ui_l712_barre_pv_boutiques.luau (L-712, Cantin 10/12 : « changer les PV des magasins des joueurs et le mettre plus haut,
-- parce que là il est en plein milieu de la vitrine »). À lancer en Edit, dans le DEV ou le LAB (jamais le TEST), par
-- l'exécutant Studio.
--
-- Seul changement : un Attachment `HealthBarPoint` est ajouté dans chaque boutique de joueur (tag PlayerPlot : les 6
-- parcelles du hub et le modèle ReplicatedStorage/Assets/Plots/PLOT_Shop), enfant de `Bounds`. WindowController le lit
-- déjà (origin/main, `plotPoint`) et le préfère à son point calculé au centre de la vitre : rien côté code. Rien d'autre ne
-- bouge : ni la vitre, ni la porte, ni les enseignes, ni BB_WindowHP, ni BB_ShopInfo.
--
-- Où : au-dessus de la vitre, sur le linteau, sous la plaque du numéro. Mesures lues dans le DEV le 10/12 (identiques
-- dans les 7 modèles, repère de `Bounds`) : vitre de 18 × 10,5 studs, haut à y = -7,35 ; plaque du numéro (NumberBadge)
-- de y = -5,05 à -3,25, face avant à z = -40,85. La barre BB_WindowHP (38 × 6 studs, StudsOffset Y = 3, SizeOffset Y = 0,5)
-- est mise à l'échelle de la vitre par le code (HPBarScale.apply : Size et StudsOffset × f, f = 18 / 77 = 0,234) :
-- 8,9 × 1,4 studs. Son centre est au point + f × StudsOffset.Y + SizeOffset.Y × hauteur, donc son BAS est au point
-- + f × (StudsOffset.Y + (SizeOffset.Y - 0,5) × 6) = point + 0,70. Le script calcule ce décalage à partir de BB_WindowHP
-- et de la vitre, et pose le point pour que la barre aille de y = -6,55 à -5,15 : juste au-dessus de la vitre et sous la
-- plaque (point à y = -7,25) ; z = -40,95, juste devant la façade pour ne pas passer dans le linteau.
-- Correctif du 10/12 (v2) : la v1 posait le point à -6,55 en oubliant ce décalage ; la barre allait de -5,85 à -4,45 et
-- recouvrait la plaque « SHOP N » (vu par l'exécutant, v2167). Relancé, ce script DÉPLACE les points déjà posés.
-- Avant : centre de la vitre (y = -12,6) + 0,7 : la barre couvrait la moitié haute de la vitre.
--
-- DRY_RUN = true : rien n'est écrit, le script dit ce qu'il ferait. ROLLBACK = true : retire les HealthBarPoint posés par
-- ce script (attribut PoseePar = "L-712") et rien d'autre. Rejouable : un point déjà là est déplacé à la bonne place, jamais doublé.
-- Aucun script laissé dans un modèle.

local DRY_RUN = true
local ROLLBACK = false

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local POINT_NAME = "HealthBarPoint"
local MARK = "L-712"
local BAR_BOTTOM = -6.55 -- bas voulu de la barre, repère de Bounds
local POINT_X, POINT_Z = 0, -40.95 -- repère de Bounds
local REFERENCE_WIDTH, MIN_FACTOR, MAX_FACTOR = 77, 0.2, 1.3 -- Config/Shatter.HPBar (origin/main, 10/12), lu plus bas si possible
-- Mesures attendues (garde : si la façade a changé, on s'arrête au lieu de poser un point faux).
local WINDOW_TOP = -7.35
local BADGE_BOTTOM = -5.05
local TOL = 0.2

local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local ChangeHistoryService = game:GetService("ChangeHistoryService")

assert(RunService:IsEdit(), "ui_l712 : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`ui_l712 : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

local lines = {}
local function say(s)
	table.insert(lines, s)
end

-- Réglages de la barre : le gabarit BB_WindowHP et Config/Shatter.HPBar (lecture seule, par pcall)
local template = game:GetService("ReplicatedStorage"):WaitForChild("Assets"):FindFirstChild("BB_WindowHP", true)
assert(template and template:IsA("BillboardGui"), "ui_l712 : Assets/UI/BB_WindowHP introuvable.")
assert(template.Size.Y.Offset == 0 and template.Size.Y.Scale > 0 and template.ExtentsOffset == Vector3.zero and template.StudsOffsetWorldSpace == Vector3.zero,
	"ui_l712 : BB_WindowHP a changé (taille en pixels, ExtentsOffset ou StudsOffsetWorldSpace) : calcul à revoir, rien posé.")
local okShatter, shatter = pcall(function()
	return require(game:GetService("ReplicatedStorage").Shared.Config.Shatter).HPBar
end)
if okShatter and type(shatter) == "table" then
	REFERENCE_WIDTH, MIN_FACTOR, MAX_FACTOR = shatter.ReferenceWidth, shatter.MinFactor, shatter.MaxFactor
end
local BAR_H = template.Size.Y.Scale -- 6 studs avant mise à l'échelle (taille d'un BillboardGui en Scale = studs)
-- décalage du bas de la barre par rapport au point, pour un facteur f
local function bottomOffset(f: number): number
	return f * (template.StudsOffset.Y + (template.SizeOffset.Y - 0.5) * BAR_H)
end

local plots = CollectionService:GetTagged("PlayerPlot")
assert(#plots > 0, "ui_l712 : aucune parcelle taggée PlayerPlot.")

local recording = nil
if not DRY_RUN then
	recording = ChangeHistoryService:TryBeginRecording("L-712 HealthBarPoint")
end

local done, skipped = 0, 0
for _, plot in plots do
	local name = plot:GetFullName()
	local bounds = plot:FindFirstChild("Bounds")
	local door = plot:FindFirstChild("PlotDoor")
	local window = door and door:FindFirstChild("Window")
	local badge = door and door:FindFirstChild("NumberBadge")
	local existing = bounds and bounds:FindFirstChild(POINT_NAME)
	if ROLLBACK then
		if existing and existing:GetAttribute("PoseePar") == MARK then
			say(`{name} : HealthBarPoint retiré`)
			if not DRY_RUN then
				existing:Destroy()
			end
			done += 1
		end
		continue
	end
	if not (bounds and bounds:IsA("BasePart") and window and badge and badge:IsA("BasePart")) then
		say(`ARRET {name} : Bounds, PlotDoor.Window ou PlotDoor.NumberBadge manquant, rien posé`)
		skipped += 1
		continue
	end
	local other = plot:FindFirstChild(POINT_NAME, true)
	if other and other ~= existing then
		say(`ARRET {name} : un autre {POINT_NAME} existe déjà ({other:GetFullName()}), rien posé`)
		skipped += 1
		continue
	end
	local frame = bounds.CFrame
	local cf, size = window:GetBoundingBox()
	local top = frame:PointToObjectSpace(cf.Position).Y + size.Y / 2
	local badgeBottom = frame:PointToObjectSpace(badge.Position).Y - badge.Size.Y / 2
	if math.abs(top - WINDOW_TOP) > TOL or math.abs(badgeBottom - BADGE_BOTTOM) > TOL then
		say(string.format("ARRET %s : façade différente (haut de vitre %.2f, bas de plaque %.2f), rien posé", name, top, badgeBottom))
		skipped += 1
		continue
	end
	-- largeur de la vitre comme HPBarScale.windowWidth (repère de la parcelle), puis le facteur du code
	local rel = plot:GetPivot():ToObjectSpace(cf)
	local width = math.max(
		math.abs(rel.RightVector.X) * size.X + math.abs(rel.UpVector.X) * size.Y + math.abs(rel.LookVector.X) * size.Z,
		math.abs(rel.RightVector.Z) * size.X + math.abs(rel.UpVector.Z) * size.Y + math.abs(rel.LookVector.Z) * size.Z
	)
	local f = math.clamp(width / REFERENCE_WIDTH, MIN_FACTOR, MAX_FACTOR)
	local barTop = BAR_BOTTOM + f * BAR_H
	if barTop > badgeBottom + 0.01 or BAR_BOTTOM < top - 0.01 then
		say(string.format("ARRET %s : la barre (%.2f à %.2f) toucherait la vitre ou la plaque, rien posé", name, BAR_BOTTOM, barTop))
		skipped += 1
		continue
	end
	local LOCAL_POS = Vector3.new(POINT_X, BAR_BOTTOM - bottomOffset(f), POINT_Z)
	local was = if existing then string.format(" (était à y = %.2f)", existing.Position.Y) else ""
	say(string.format("%s : %s %s à (%.2f, %.2f, %.2f) du Bounds%s ; f = %.3f, barre de %.2f à %.2f", name, if existing then "déplacé" else "posé", POINT_NAME, LOCAL_POS.X, LOCAL_POS.Y, LOCAL_POS.Z, was, f, BAR_BOTTOM, barTop))
	if not DRY_RUN then
		local point = existing or Instance.new("Attachment")
		point.Name = POINT_NAME
		point.CFrame = CFrame.new(LOCAL_POS)
		point:SetAttribute("PoseePar", MARK)
		point.Parent = bounds
	end
	done += 1
end

if recording then
	ChangeHistoryService:FinishRecording(recording, Enum.FinishRecordingOperation.Commit)
end

say(string.format("%s%s : %d parcelle(s) %s, %d arrêt(s).", if DRY_RUN then "[DRY_RUN] " else "", if ROLLBACK then "ROLLBACK" else "L-712", done, if ROLLBACK then "nettoyée(s)" else "traitée(s)", skipped))
local text = table.concat(lines, "\n")
print(text)
return text

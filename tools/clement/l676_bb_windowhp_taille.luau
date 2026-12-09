-- L-676 : agrandir la barre de PV des vitrines des magasins PNJ (BB_WindowHP), 2026-12-09.
-- Rejouable. DRY_RUN = true : lit et affiche, n'écrit rien.
--
-- Modèle de Clément : ReplicatedStorage/Assets/UI/BB_WindowHP (BillboardGui). Le code d'Ironix
-- (WindowController) en clone une copie par vitrine et l'accroche à la vitre (Window) : il garde
-- la taille et les décalages du modèle, et anime seulement Bar/Fill (Scale X) et Label.Text.
--
-- Avant : Size {4,5 ; 100 px} x {1,2 ; 40 px} (une part en studs, une part en pixels : la barre
--         ne grandissait pas avec la scène), StudsOffset (0 ; 5,45 ; 0), MaxDistance 80.
-- Après : Size en studs seulement, 38 x 6 (la moitié de la largeur d'une vitre de 77), StudsOffset
--         (0 ; 3 ; 0), MaxDistance 300.
--
-- Ne change ni les couleurs, ni la police, ni le dessin, ni un nom, ni un enfant.
-- Les enfants (Label 50 %, Bar 38 %, UIListLayout, UIStroke en ScaledSize) sont tous en Scale :
-- ils suivent la nouvelle taille. Label reste TextScaled + TextWrapped.
--
-- Sauvegarde : ServerStorage/MapBackups/2026-12-09_BB_WindowHP_avant (copie, créée une seule fois).

local DRY_RUN = true

local NEW_SIZE = UDim2.new(38, 0, 6, 0) -- studs (Scale d'un BillboardGui = studs)
local NEW_STUDS_OFFSET = Vector3.new(0, 3, 0)
local NEW_MAX_DISTANCE = 300

local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")

local out = {}
local function say(s: string) table.insert(out, s) end

local ui = RS:FindFirstChild("Assets") and RS.Assets:FindFirstChild("UI")
local bb = ui and ui:FindFirstChild("BB_WindowHP")
if not (bb and bb:IsA("BillboardGui")) then
	return "ARRET : ReplicatedStorage/Assets/UI/BB_WindowHP introuvable"
end
local label, bar = bb:FindFirstChild("Label"), bb:FindFirstChild("Bar")
local fill = bar and bar:FindFirstChild("Fill")
if not (label and bar and fill) then
	return "ARRET : Label, Bar ou Bar/Fill manquant (contrat UI 2.2)"
end

say(`avant : Size={bb.Size} StudsOffset={bb.StudsOffset} SizeOffset={bb.SizeOffset} MaxDistance={bb.MaxDistance}`)
say(`        AlwaysOnTop={bb.AlwaysOnTop} LightInfluence={bb.LightInfluence} ExtentsOffset={bb.ExtentsOffset}`)

-- Sauvegarde
local backups = SS:FindFirstChild("MapBackups")
if not backups then
	return "ARRET : ServerStorage/MapBackups introuvable"
end
local backupName = "2026-12-09_BB_WindowHP_avant"
local existing = backups:FindFirstChild(backupName)
if existing then
	say(`sauvegarde deja presente : {existing:GetFullName()} (non refaite)`)
elseif DRY_RUN then
	say(`DRY_RUN : creerait MapBackups/{backupName}/BB_WindowHP`)
else
	local folder = Instance.new("Folder")
	folder.Name = backupName
	bb:Clone().Parent = folder
	folder.Parent = backups
	say(`sauvegarde creee : {folder:GetFullName()}`)
end

-- Ecriture (tailles, distances, decalages seulement)
if DRY_RUN then
	say(`DRY_RUN : Size -> {NEW_SIZE}, StudsOffset -> {NEW_STUDS_OFFSET}, MaxDistance -> {NEW_MAX_DISTANCE}`)
else
	bb.Size = NEW_SIZE
	bb.StudsOffset = NEW_STUDS_OFFSET
	bb.MaxDistance = NEW_MAX_DISTANCE
	say(`apres : Size={bb.Size} StudsOffset={bb.StudsOffset} MaxDistance={bb.MaxDistance}`)
end

-- Controle : tout est en Scale, le texte reste contenu
local function usesPixels(o: Instance): boolean
	if o:IsA("GuiObject") then
		local s, p = o.Size, o.Position
		return s.X.Offset ~= 0 or s.Y.Offset ~= 0 or p.X.Offset ~= 0 or p.Y.Offset ~= 0
	end
	return false
end
for _, o in bb:GetDescendants() do
	if usesPixels(o) then say(`ATTENTION : {o:GetFullName()} garde une part en pixels`) end
	if o:IsA("UIStroke") and o.StrokeSizingMode == Enum.StrokeSizingMode.ScaledSize and o.Thickness > 0.5 then
		say(`ATTENTION : {o:GetFullName()} UIStroke ScaledSize trop epais ({o.Thickness})`)
	end
end
say(`Label : TextScaled={(label :: TextLabel).TextScaled} TextWrapped={(label :: TextLabel).TextWrapped}`)
say(DRY_RUN and "FIN (a blanc, rien ecrit)" or "FIN (ecrit)")
return table.concat(out, "\n")

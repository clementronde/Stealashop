--!strict
-- PressedState (chantier de fidélité du 16/12, lot D, F-042 ; convention F2R de Clément, L-900 et L-885 : « ton code montre
-- Pressed sur l'onglet choisi, Relief sur les autres » ; client) : l'aide commune des écrans F2R, comme pressTab de
-- l'Index. Module d'aide rangé dans Controllers/UI (le Loader ne le démarre pas).
--
-- Un bouton F2R à deux états a deux enfants directs : Relief (en relief) et Pressed (enfoncé). Seuls les boutons qui ont
-- les DEUX sont touchés (un bouton à Relief et Selected seulement, comme KindRow de l'admin, reste comme avant).
-- Le texte de l'onglet (enfant direct `labelName`, et son ombre F2R_Shadow_<labelName>) est plus bas quand le bouton est
-- enfoncé dans la maquette : l'écart est LU dans l'écran de Clément (un bouton posé enfoncé et un posé en relief dans le
-- même groupe : différence de leurs Position.Y) ; sans les deux dans le groupe (onglets clonés d'un Template, tous en
-- relief), l'écart est celui de la face du bouton, « Rectangle 2 » dans Pressed et dans Relief (L-1042 point 10,
-- Features.PressedTabText / …Dev, lu par Group ; coupé, ou sans ces deux cadres : le texte ne bouge pas). Aucune valeur
-- inventée : seuls Visible de Relief / Pressed et Position.Y du texte (entre ses deux places de la maquette) sont écrits.
-- Features.F2RPressedStates / …Dev, lu à chaque Set : coupé, rien n'est écrit (Relief et Pressed figés, comme avant).
--
-- API (client) :
--   PressedState.On() -> boolean
--   PressedState.Has(button) -> boolean            le bouton a Relief ET Pressed
--   PressedState.Group(buttons, labelName?) -> Group   lit l'état de pose de chaque bouton (à appeler au branchement)
--   PressedState.Set(group, chosen?)               chosen enfoncé, les autres en relief (nil : tous en relief)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LiveFeatures = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("LiveFeatures"))

local SWITCH = "F2RPressedStates"
local TEXT_SWITCH = "PressedTabText"
local FACE = "Rectangle 2"
local SHADOW_PREFIX = "F2R_Shadow_"

type Placed = { element: GuiObject, position: UDim2 }
type Entry = { pressed: GuiObject, relief: GuiObject, labels: { Placed }, posedPressed: boolean }
export type Group = { entries: { [GuiObject]: Entry }, drop: UDim? }

local PressedState = {}

local function child(parent: Instance, name: string): GuiObject?
	local found = parent:FindFirstChild(name)
	return if found ~= nil and found:IsA("GuiObject") then found :: GuiObject else nil
end

local function setVisible(object: GuiObject, shown: boolean)
	if object.Visible ~= shown then
		object.Visible = shown
	end
end

function PressedState.On(): boolean
	return LiveFeatures.On(SWITCH)
end

function PressedState.Has(button: Instance): boolean
	return child(button, "Pressed") ~= nil and child(button, "Relief") ~= nil
end

function PressedState.Group(buttons: { GuiObject }, labelName: string?): Group
	local group: Group = { entries = {}, drop = nil }
	local down: UDim? = nil -- Position.Y du texte d'un bouton posé enfoncé
	local up: UDim? = nil -- … d'un bouton posé en relief
	local pressedFace: GuiObject?, reliefFace: GuiObject? = nil, nil -- L-1042 : face du premier bouton qui a les deux
	for _, button in buttons do
		local pressed = child(button, "Pressed")
		local relief = child(button, "Relief")
		if pressed == nil or relief == nil then
			continue
		end
		local labels: { Placed } = {}
		if labelName ~= nil then
			for _, name in { labelName, SHADOW_PREFIX .. labelName } do
				local label = child(button, name)
				if label ~= nil then
					table.insert(labels, { element = label, position = label.Position })
				end
			end
		end
		local posedPressed = (pressed :: GuiObject).Visible
		group.entries[button] = { pressed = pressed :: GuiObject, relief = relief :: GuiObject, labels = labels, posedPressed = posedPressed }
		local first = labels[1]
		if first ~= nil then
			if posedPressed and down == nil then
				down = first.position.Y
			elseif not posedPressed and up == nil then
				up = first.position.Y
			end
		end
		if pressedFace == nil or reliefFace == nil then
			pressedFace, reliefFace = child(pressed, FACE), child(relief, FACE)
		end
	end
	if (down == nil or up == nil) and pressedFace ~= nil and reliefFace ~= nil and LiveFeatures.On(TEXT_SWITCH) then
		down, up = pressedFace.Position.Y, reliefFace.Position.Y
	end
	if down ~= nil and up ~= nil then
		local drop = UDim.new(down.Scale - up.Scale, down.Offset - up.Offset)
		if drop.Scale ~= 0 or drop.Offset ~= 0 then
			group.drop = drop
		end
	end
	return group
end

function PressedState.Set(group: Group, chosen: GuiObject?)
	if not PressedState.On() then
		return
	end
	local drop = group.drop
	for button, entry in group.entries do
		local on = button == chosen
		setVisible(entry.pressed, on)
		setVisible(entry.relief, not on)
		if drop ~= nil then
			local steps = (if on then 1 else 0) - (if entry.posedPressed then 1 else 0)
			for _, placed in entry.labels do
				local base = placed.position
				local wanted = UDim2.new(base.X.Scale, base.X.Offset, base.Y.Scale + drop.Scale * steps, base.Y.Offset + drop.Offset * steps)
				if placed.element.Position ~= wanted then
					placed.element.Position = wanted
				end
			end
		end
	end
end

return PressedState

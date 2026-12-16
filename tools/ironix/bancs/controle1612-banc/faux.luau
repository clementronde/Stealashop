--!nocheck
-- Faux arbre d'interface pour le banc controle1612 : juste ce que lit Contract/Controle (Name, ClassName, Parent,
-- GetChildren, GetDescendants, IsA, FindFirstAncestor, propriétés lues : Enabled, Visible, Text, Active, Interactable,
-- Position). Aucun service Roblox.
local SUPER = {
	Frame = "GuiObject", TextLabel = "GuiObject", ImageLabel = "GuiObject", ScrollingFrame = "GuiObject",
	ViewportFrame = "GuiObject", TextBox = "GuiObject", CanvasGroup = "GuiObject",
	TextButton = "GuiButton", ImageButton = "GuiButton", GuiButton = "GuiObject",
	ScreenGui = "LayerCollector", BillboardGui = "LayerCollector",
	UIGridLayout = "UIGridStyleLayout", UIListLayout = "UIGridStyleLayout",
	GuiObject = "Instance", LayerCollector = "Instance", UIGridStyleLayout = "Instance",
	UIGradient = "Instance", UIScale = "Instance", UIStroke = "Instance", Folder = "Instance", UIAspectRatioConstraint = "Instance",
}
local Fake = {}
Fake.__index = Fake
function Fake:IsA(class)
	local c = self.ClassName
	while c ~= nil do
		if c == class then
			return true
		end
		c = SUPER[c]
	end
	return false
end
function Fake:GetChildren()
	return table.clone(self._children)
end
function Fake:GetDescendants()
	local out = {}
	local function rec(node)
		for _, child in node._children do
			table.insert(out, child)
			rec(child)
		end
	end
	rec(self)
	return out
end
function Fake:FindFirstAncestor(name)
	local node = self.Parent
	while node ~= nil do
		if node.Name == name then
			return node
		end
		node = node.Parent
	end
	return nil
end
function Fake:FindFirstChild(name)
	for _, child in self._children do
		if child.Name == name then
			return child
		end
	end
	return nil
end
function Fake:Destroy()
	if self.Parent then
		local list = self.Parent._children
		for i, child in list do
			if child == self then
				table.remove(list, i)
				break
			end
		end
	end
	self.Parent = nil
end
function Fake:SetParent(parent)
	self:Destroy()
	self.Parent = parent
	table.insert(parent._children, self)
end
function new(class, name, parent, props)
	local inst = setmetatable({ ClassName = class, Name = name, _children = {} }, Fake)
	if SUPER[class] == "GuiObject" or SUPER[class] == "GuiButton" or class == "GuiButton" then
		inst.Visible = true
		inst.Active = class == "TextButton" or class == "ImageButton"
		inst.Interactable = true
		inst.Position = "{0, 0}, {0, 0}"
	end
	if class == "TextLabel" or class == "TextButton" or class == "TextBox" then
		inst.Text = ""
	end
	if SUPER[class] == "LayerCollector" then
		inst.Enabled = false
	end
	for k, v in props or {} do
		inst[k] = v
	end
	if parent then
		inst:SetParent(parent)
	end
	return inst
end

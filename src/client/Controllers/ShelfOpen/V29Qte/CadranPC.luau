-- L-953. Appliquer sur la copie UI_Lockpick à l'ouverture, rappeler le nettoyage à la fermeture.
-- Les libellés, ombres, arcs et animations restent sous le contrôle de LockpickSkin.
local function noop() end

return function(screen)
	if not screen or not screen:IsA("ScreenGui") then return noop end
	local input = game:GetService("UserInputService")
	local saved = {}
	for _, name in {"Dial", "StepLabel", "StepLabelShadow", "ResultLabel", "ResultLabelShadow", "PressButton"} do
		local node = screen:FindFirstChild(name)
		if not node or not node:IsA("GuiObject") then return noop end
		saved[name] = {node = node, position = node.Position, size = node.Size}
	end
	local constraint = saved.PressButton.node:FindFirstChild("ValidatedSize")
	local minimum = constraint and constraint:IsA("UISizeConstraint") and constraint.MinSize
	local applied, closed = false, false
	local function restore()
		if not applied then return end
		applied = false
		if minimum and constraint.Parent then constraint.MinSize = minimum end
		for _, record in saved do
			local node = record.node
			if node.Parent == screen then
				node.Position = record.position
				node.Size = record.size
			end
		end
	end
	local function layout()
		if closed then return end
		local w, h = screen.AbsoluteSize.X, screen.AbsoluteSize.Y
		if input.PreferredInput ~= Enum.PreferredInput.KeyboardAndMouse or w < 480 or h < 275 then
			restore()
			return
		end
		-- 24,5 % de la hauteur contre 34 %. Le minimum tactile reste intact à la sortie du mode clavier.
		local d = math.round(math.clamp(h * .245, 104, math.min(320, w * .27)))
		local bw = math.round(math.clamp(d * .80, 112, 224))
		local bh = math.round(bw * 44 / 142)
		local rw = math.round(math.min(math.max(210, d * 1.94), w * .34))
		local margin = math.max(14, w * .025)
		-- Réserver la place des deux textes, y compris au sommet du pop.
		local x = math.floor(math.min(w * .84, w - margin - math.max(.60 * rw, .56 * d, .55 * bw)))
		local y = math.floor(h * .53)
		local function place(name, cy, width, height)
			local node = saved[name].node
			node.Size = UDim2.fromOffset(width, height)
			node.Position = UDim2.fromOffset(x, cy)
		end
		applied = true
		if minimum and constraint.Parent then
			constraint.MinSize = Vector2.new(math.min(minimum.X, bw), math.min(minimum.Y, bh))
		end
		place("Dial", y, d, d)
		place("PressButton", y + math.ceil(.57 * d) + 3, bw, bh)
		local sh = math.max(1, math.round(d * .014))
		local lh = math.round(d * .16)
		local resultY = y - math.ceil(d * .56) - 6
		place("StepLabel", y, math.round(d * .55), lh)
		place("StepLabelShadow", y + sh, math.round(d * .55), lh)
		place("ResultLabel", resultY, rw, lh)
		place("ResultLabelShadow", resultY + sh, rw, lh)
	end
	local resize = screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	local mode = input:GetPropertyChangedSignal("PreferredInput"):Connect(layout)
	layout()
	return function()
		if closed then return end
		closed = true
		resize:Disconnect()
		mode:Disconnect()
		restore()
	end
end

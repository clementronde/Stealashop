-- finitions2412, onglets : UI_ChanceDetails du banc oddsfix, complétée par les faces des boutons (« Rectangle 2 ») et les places des textes
-- relevées dans la place DEV le 24/12 : BoxName 0,1682, ombre 0,3068, face enfoncée 0,113636 plus bas.
local function faces(button)
	make("Frame", { Name = "Rectangle 2", Position = UDim2.fromScale(0, 0) }, button.Relief)
	make("Frame", { Name = "Rectangle 2", Position = UDim2.fromScale(0, 0.113636) }, button.Pressed)
end
function FIN_FACES()
	local root = PLAYER_GUI:FindFirstChild("UI_ChanceDetails").Root
	for _, section in { root.BoxTabs, root.PickTabs } do
		for _, tab in section:GetChildren() do
			if tab:FindFirstChild("Pressed") then
				faces(tab)
				tab.BoxName.Position = UDim2.fromScale(0.0411, 0.1682)
				if tab:FindFirstChild("F2R_Shadow_BoxName") then
					tab.F2R_Shadow_BoxName.Position = UDim2.fromScale(0.0411, 0.3068)
				end
			end
		end
	end
end

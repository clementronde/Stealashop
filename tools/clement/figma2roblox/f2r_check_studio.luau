--!nonstrict
-- f2r_check_studio.luau : contrôle final des textes d'un écran *_F2R posé, DANS Studio (Edit, sans Play).
-- Pourquoi : le rendu hors Studio (Pillow) ne voit pas que Roblox ne dessine pas un texte TextScaled
-- plus petit qu'environ 12 px ; un cadre de 7 px de haut coupe alors le mot (« EPIC » -> « EPI », 14/12).
-- Méthode : clone chaque écran dans un cadre de 844 x 390, puis 844 x 421, puis 1920 x 1022, et lit
-- TextFits sur chaque texte visible. Rien n'est enregistré : la copie _CLAUDE_TEXTFITS est détruite.
-- Résultat attendu avant de montrer un écran à Clément : « 0 coupés » partout.
local SCREENS = {"UI_RobuxShop_v2_F2R","UI_Rewards_F2R","UI_TheftAlert_F2R","UI_EventPills_F2R","UI_Admin_F2R","UI_Feedback_F2R","UI_ChanceDetails_F2R","UI_Upgrades_F2R","UI_NextPurchase_F2R"}
local SIZES = {{844,390},{844,421},{1920,1022}}
local SG = game:GetService("StarterGui")
local out = {}
for _, sz in SIZES do
	for _, n in SCREENS do
		local src = SG:FindFirstChild(n)
		if not src then continue end
		local holder = Instance.new("ScreenGui"); holder.Name = "_CLAUDE_TEXTFITS"; holder.Enabled = true
		local box = Instance.new("Frame"); box.Size = UDim2.fromOffset(sz[1], sz[2]); box.BackgroundTransparency = 1; box.Parent = holder
		for _, ch in src:GetChildren() do ch:Clone().Parent = box end
		holder.Parent = SG
		task.wait(0.5)
		local bad, total = {}, 0
		for _, d in box:GetDescendants() do
			if (d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox")) and d.Text ~= "" and not d.Name:find("^F2R_Shadow") then
				local vis, p = true, d
				while p and p ~= box do
					if p:IsA("GuiObject") and not p.Visible then vis = false break end
					p = p.Parent
				end
				if vis and d.AbsoluteSize.X > 0 then
					total += 1
					if not d.TextFits then
						table.insert(bad, string.format("%s '%s' %dx%d -> %dx%d", d:GetFullName():gsub("^.-_CLAUDE_TEXTFITS%.Frame%.", ""), d.Text:sub(1,20), d.AbsoluteSize.X, d.AbsoluteSize.Y, d.TextBounds.X, d.TextBounds.Y))
					end
				end
			end
		end
		holder:Destroy()
		table.insert(out, string.format("%dx%d %s : %d textes, %d coupés", sz[1], sz[2], n, total, #bad))
		for i = 1, math.min(#bad, 20) do table.insert(out, "  " .. bad[i]) end
	end
end
return table.concat(out, "\n")

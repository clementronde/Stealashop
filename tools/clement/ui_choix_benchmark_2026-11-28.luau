-- Choix de Clément après le benchmark ChatGPT (28/11, « reco. » : il prend les recommandations du Chef de projet).
-- À lancer dans la barre de commande de Studio, en Edit. Sauvegarde d'abord dans ServerStorage/MapBackups.
--   2. Rebirth : la phrase de perte en blanc, « You lose: » en orange (le rouge reste au refus). LoseLine n'est pas
--      lu par le code.
--   5. Daily : moins de texte par case, l'icône est le plus gros élément (≈ 43 % de la case) ; Day 7 rainbow et
--      « pas de TODAY » inchangés. DayLabel et RewardName ne sont pas écrits par le code (RewardsController).
--   6. Arbre : le prix trop cher (PriceRow.PriceNeed) en gris avec un cadenas au lieu du rouge. Le code ne fait que
--      montrer Price ou PriceNeed : l'icône d'argent passe sous Price (montrée avec le prix payable), le cadenas
--      sous PriceNeed, à la même place. CashIcon n'est pas lu par le code.
-- Aucun nom lu par le code n'est retiré ; aucun script dans l'UI.

local SG = game:GetService("StarterGui")
local SS = game:GetService("ServerStorage")

local backups = SS:FindFirstChild("MapBackups")
if backups == nil then
	backups = Instance.new("Folder")
	backups.Name = "MapBackups"
	backups.Parent = SS
end
local NAME = "2026-11-28_UI_choix_benchmark_avant"
if backups:FindFirstChild(NAME) == nil then
	local folder = Instance.new("Folder")
	folder.Name = NAME
	for _, n in { "UI_Rebirth", "UI_SkillTree", "UI_Rewards" } do
		local g = SG:FindFirstChild(n)
		if g then
			g:Clone().Parent = folder
		end
	end
	folder.Parent = backups
end

local report = {}
local LOCK_IMAGE = "rbxassetid://112359396081383" -- le cadenas déjà utilisé (Daily, Rebirth)
local ORANGE = "#FFA53A"
local GREY = Color3.fromHex("#C8CCD4")

-- 2. Rebirth
local rebirth = SG:FindFirstChild("UI_Rebirth")
local lose = rebirth and rebirth:FindFirstChild("LoseLine", true)
if lose and lose:IsA("TextLabel") then
	local plain = lose.Text:gsub("<[^>]+>", ""):gsub("&amp;", "&")
	local head, rest = plain:match("^(.-:)%s*(.*)$")
	if head then
		rest = rest:gsub("&", "&amp;") -- texte enrichi : « & » s'écrit &amp;
		lose.RichText = true
		lose.TextColor3 = Color3.new(1, 1, 1)
		lose.Text = `<font color="{ORANGE}">{head}</font> {rest}`
		table.insert(report, "LoseLine : " .. lose.Text)
	end
end

-- 6. Arbre
local tree = SG:FindFirstChild("UI_SkillTree")
local rows = 0
if tree then
	for _, row in tree:GetDescendants() do
		if row.Name == "PriceRow" and row:IsA("GuiObject") then
			local price = row:FindFirstChild("Price")
			local need = row:FindFirstChild("PriceNeed")
			local cash = row:FindFirstChild("CashIcon") or (price and price:FindFirstChild("CashIcon"))
			if price and need and cash and price:IsA("GuiObject") and need:IsA("TextLabel") and cash:IsA("GuiObject") then
				-- l'icône garde sa place à l'écran : X du rang ramené au repère du prix
				local px, pw = price.Position.X.Scale, price.Size.X.Scale
				if cash.Parent ~= price then
					cash.Parent = price
					cash.Position = UDim2.new(-px / pw, 0, 0.5, 0)
				end
				local old = need:FindFirstChild("LockIcon")
				if old then
					old:Destroy()
				end
				local lock = cash:Clone()
				lock.Name = "LockIcon"
				for _, c in lock:GetChildren() do
					if not c:IsA("UIAspectRatioConstraint") then
						c:Destroy()
					end
				end
				if lock:IsA("ImageLabel") then
					lock.Image = LOCK_IMAGE
					lock.ImageColor3 = Color3.new(1, 1, 1)
				end
				lock.Parent = need
				need.TextColor3 = GREY
				rows += 1
			end
		end
	end
end
table.insert(report, "Arbre : " .. rows .. " PriceRow en gris avec cadenas")

-- 5. Daily
local rewards = SG:FindFirstChild("UI_Rewards")
local streak = rewards and rewards:FindFirstChild("Streak", true)
local NAMES = { "5 MIN", "BOX", "15 MIN", "BOX+", "×2 15 MIN", "30 MIN", "EPIC+ BOX" }
if streak then
	for i = 1, 7 do
		local day = streak:FindFirstChild("Day" .. i)
		if day then
			local icon = day:FindFirstChild("Icon")
			local name = day:FindFirstChild("RewardName")
			local glow = day:FindFirstChild("Glow")
			if icon and name and icon:IsA("GuiObject") and name:IsA("TextLabel") then
				if i < 7 then
					-- case 100 × 107 : icône 0,64 de haut (≈ 43 % de la case), sous la pastille DAY n
					icon.AnchorPoint = Vector2.new(0.5, 0.5)
					icon.Size = UDim2.fromScale(0.9, 0.64)
					icon.Position = UDim2.fromScale(0.5, 0.52)
					name.Position = UDim2.fromScale(0.5, 0.815)
					name.Size = UDim2.fromScale(0.94, 0.15)
					if glow and glow:IsA("GuiObject") then
						glow.Position = UDim2.fromScale(0.5, 0.52)
					end
				else
					-- jour 7 (case 2,08 fois plus haute) : mêmes tailles de texte que les jours 1 à 6
					-- (une taille par rôle), l'icône prend la place (≈ 45 % de la case)
					icon.Size = UDim2.fromScale(0.8, 0.67)
					icon.Position = UDim2.fromScale(0.5, 0.5)
					name.Position = UDim2.fromScale(0.5, 0.86)
					name.Size = UDim2.fromScale(0.92, 0.072)
					local dayLabel = day:FindFirstChild("DayLabel")
					if dayLabel and dayLabel:IsA("GuiObject") then
						dayLabel.Size = UDim2.fromScale(dayLabel.Size.X.Scale, 0.071)
					end
					if glow and glow:IsA("GuiObject") then
						glow.Position = UDim2.fromScale(0.5, 0.5)
					end
				end
				-- règle de Clément (28/11) : pas d'étiquette TODAY, la mise en avant (cadre Today, allumé par le code) suffit
				local tag = day:FindFirstChild("TodayTag", true)
				if tag and tag:IsA("GuiObject") then
					tag.Visible = false
				end
				name.Text = NAMES[i]
				name.TextWrapped = false
				name.TextScaled = true
				local c = name:FindFirstChildOfClass("UITextSizeConstraint")
				if c == nil then
					c = Instance.new("UITextSizeConstraint")
					c.Parent = name
				end
				c.MinTextSize = 11
			end
		end
	end
	table.insert(report, "Daily : 7 cases")
end

return table.concat(report, "\n")

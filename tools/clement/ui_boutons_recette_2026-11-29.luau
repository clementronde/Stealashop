-- Recette commune des contours de bouton (Clément, 29/11) : partir de Shop, Index et Upgrade du HUD et faire pareil
-- pour tous les autres boutons, croix de fermeture comprises. Fiche : StealAShop-Art/_Vault/UI/Boutons_valides.md,
-- section « Recette commune des contours ». À lancer en Edit dans la barre de commande ; sauvegarde d'abord
-- (ServerStorage/MapBackups/2026-11-29_UI_boutons_recette_avant). Aucun script dans l'UI, aucun nom changé.
--   - contour intérieur (Face.Rim.UIStroke, ou Rim d'un petit bouton du HUD) : 0,0625, Inner, ScaledSize, opaque,
--     dégradé qui part de la couleur du haut de la face et finit mêlé à 70 % de blanc (blanc → #E6E9EF sur une face
--     dont la couleur change : plusieurs UIGradient, ou face transparente qui laisse voir le fond du bouton) ;
--   - contour noir (Lip.UIStroke d'un bouton Lip / Face) : 0,065 → 0,055, comme le contour noir du HUD.
-- Les rectangles et carrés du HUD (Background + Rectangle 2) ne sont pas touchés : ils sont la référence.

local SG = game:GetService("StarterGui")
local RS = game:GetService("ReplicatedStorage")
local WHITE = Color3.new(1, 1, 1)

-- Le prêteur (UI_PawnShop) reste tel qu'il était avant la recette (Clément, 29/11 : « Prêteur, pawn shop, non, tu
-- laisses comme c'est actuellement ») : il n'est jamais touché par ce script.
local SKIP = { UI_PawnShop = true }

local roots = {}
for _, g in SG:GetChildren() do
	if g:IsA("ScreenGui") and string.sub(g.Name, 1, 3) == "UI_" and not SKIP[g.Name] then
		table.insert(roots, g)
	end
end
for _, c in RS.Assets.UI:GetChildren() do
	if c:IsA("BillboardGui") or c:IsA("SurfaceGui") then
		table.insert(roots, c)
	end
end

local function gradients(o: Instance): { UIGradient }
	local list = {}
	for _, c in o:GetChildren() do
		if c:IsA("UIGradient") then
			table.insert(list, c)
		end
	end
	return list
end

local function topColor(host: Instance): (Color3?, boolean)
	-- renvoie la couleur du haut de la face, et true si cette couleur change en jeu
	if not host:IsA("GuiObject") then
		return nil, true
	end
	local own = gradients(host)
	if host.BackgroundTransparency >= 0.99 then
		local btn = host.Parent
		if btn and btn:IsA("GuiObject") and #gradients(btn) > 1 then
			return nil, true
		end
		return nil, true
	end
	if #own > 1 then
		return nil, true
	end
	local g = own[1]
	if g then
		local ks = g.Color.Keypoints
		local rot = g.Rotation % 360
		return if rot == 270 then ks[#ks].Value else ks[1].Value, false
	end
	return host.BackgroundColor3, false
end

local report = {}
local rims, lips, neutral = 0, 0, 0
for _, root in roots do
	local r, l = 0, 0
	for _, d in root:GetDescendants() do
		if d.Name == "Rim" and d:IsA("Frame") then
			local st = d:FindFirstChildOfClass("UIStroke")
			local host = d.Parent
			if st and host and not host:FindFirstChild("Rectangle 2") then
				local top, changing = topColor(host)
				local a, b
				if changing or top == nil then
					a, b = WHITE, Color3.fromHex("#E6E9EF")
					neutral += 1
				else
					a, b = top, top:Lerp(WHITE, 0.7)
				end
				st.Thickness = 0.0625
				st.Transparency = 0
				st.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
				st.BorderStrokePosition = Enum.BorderStrokePosition.Inner
				st.Color = WHITE
				local g = st:FindFirstChildOfClass("UIGradient") or Instance.new("UIGradient")
				g.Color = ColorSequence.new(a, b)
				g.Transparency = NumberSequence.new(0)
				g.Rotation = 90
				g.Parent = st
				r += 1
			end
		elseif d.Name == "Lip" and d:IsA("Frame") and d.Parent and d.Parent:FindFirstChild("Face") then
			local st = d:FindFirstChildOfClass("UIStroke")
			if st and math.abs(st.Thickness - 0.065) < 0.003 then
				st.Thickness = 0.055
				l += 1
			end
		end
	end
	rims += r
	lips += l
	if r + l > 0 then
		table.insert(report, `{root.Name} : {r} contours intérieurs, {l} contours noirs`)
	end
end
table.sort(report)
table.insert(report, 1, `total : {rims} contours intérieurs (dont {neutral} blancs), {lips} contours noirs`)
return table.concat(report, "\n")

--!strict
-- L-678 (Clément, 09/12) : la barre de PV BB_WindowHP est livrée en studs (38 × 6 pour une vitre de 77) ; chaque copie
-- est mise à l'échelle de la vitre qui la porte (une boutique de joueur : 18 de large). Interrupteur
-- Features.WindowHPScale (WindowHPScaleDev dans le jeu DEV) : éteint, la copie garde la taille du modèle, comme avant.
-- Valeurs (largeur de référence, bornes, portée minimale) : Config/Shatter.HPBar.

local Shared = script.Parent
local Shatter = require(Shared:WaitForChild("Config"):WaitForChild("Shatter"))

local HPBarScale = {}

local function optionalConfig(name: string): any
	local module = Shared:WaitForChild("Config"):FindFirstChild(name)
	if module and module:IsA("ModuleScript") then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" then
			return result
		end
	end
	return {}
end

-- Relu à chaque appel (un interrupteur changé en jeu compte au tour suivant).
function HPBarScale.enabled(): boolean
	local features: any = optionalConfig("Features")
	if features.WindowHPScale == true then
		return true
	end
	return features.WindowHPScaleDev == true and (optionalConfig("ProductIds") :: any).IsDev == true
end

-- Cantin 11/12 : agrandissement des barres des boutiques de joueurs (Features.PlotHPBarBig / PlotHPBarBigDev).
function HPBarScale.plotBigEnabled(): boolean
	local features: any = optionalConfig("Features")
	if features.PlotHPBarBig == true then
		return true
	end
	return features.PlotHPBarBigDev == true and (optionalConfig("ProductIds") :: any).IsDev == true
end

-- Facteur d'une vitre de `width` studs : width / référence, entre MinFactor et MaxFactor.
function HPBarScale.factor(width: number): number
	local cfg = Shatter.HPBar
	return math.clamp(width / cfg.ReferenceWidth, cfg.MinFactor, cfg.MaxFactor)
end

-- Plus grande dimension horizontale de la vitre (Part ou Model) dans le repère de `frame` (le pivot du magasin ou de
-- la parcelle) : étendue de sa boîte englobante sur les axes X et Z de ce repère. nil : pas de boîte.
function HPBarScale.windowWidth(window: Instance, frame: CFrame?): number?
	local cf: CFrame, size: Vector3
	if window:IsA("BasePart") then
		cf, size = window.CFrame, window.Size
	elseif window:IsA("Model") then
		cf, size = window:GetBoundingBox()
	else
		return nil
	end
	local rel = if frame then frame:ToObjectSpace(cf) else cf
	local right, up, look = rel.RightVector, rel.UpVector, rel.LookVector
	local x = math.abs(right.X) * size.X + math.abs(up.X) * size.Y + math.abs(look.X) * size.Z
	local z = math.abs(right.Z) * size.X + math.abs(up.Z) * size.Y + math.abs(look.Z) * size.Z
	return math.max(x, z)
end

-- Met la copie `gui` à l'échelle d'une vitre de `width` studs (Scale et Offset de Size, donc aussi un modèle encore
-- en Scale + Offset ; StudsOffset ; MaxDistance sans descendre sous MinDistance). Renvoie le facteur, ou nil si éteint.
function HPBarScale.apply(gui: BillboardGui, width: number): number?
	if not HPBarScale.enabled() then
		return nil
	end
	local cfg = Shatter.HPBar
	local f = HPBarScale.factor(width)
	local size = gui.Size
	gui.Size = UDim2.new(size.X.Scale * f, size.X.Offset * f, size.Y.Scale * f, size.Y.Offset * f)
	-- Le décalage suit le facteur : le bas de la barre reste à la même place relative à la vitre.
	gui.StudsOffset = gui.StudsOffset * f
	gui.MaxDistance = math.max(gui.MaxDistance * f, cfg.MinDistance)
	return f
end

-- Cantin 11/12 : barre d'une boutique de joueur affichée PlotBigFactor fois plus grande (Size en Scale et Offset). Le haut
-- reste en place (la hauteur de Clément est calée sous la plaque « SHOP N ») : StudsOffset.Y baisse de la moitié de la
-- hauteur gagnée, donc la barre est centrée sur son point d'ancrage quand son décalage valait la moitié de sa hauteur.
-- Renvoie le facteur, ou nil si éteint. À appeler après `apply`.
function HPBarScale.plotBig(gui: BillboardGui): number?
	if not HPBarScale.plotBigEnabled() then
		return nil
	end
	local k = Shatter.HPBar.PlotBigFactor
	local size = gui.Size
	local gain = size.Y.Offset * (k - 1) / 2 -- studs : moitié de la hauteur gagnée
	gui.Size = UDim2.new(size.X.Scale * k, size.X.Offset * k, size.Y.Scale * k, size.Y.Offset * k)
	local offset = gui.StudsOffset
	gui.StudsOffset = Vector3.new(offset.X, offset.Y - gain, offset.Z)
	return k
end

-- Barres de repli du camion et de la Fortune Tower (copie de BB_WindowHP). Éteint : agrandie de `scale`, comme avant.
-- Allumé : le modèle est déjà en studs (38 × 6, de la largeur du camion) : gardée telle quelle, sans agrandissement.
-- Dans les deux cas : portée `maxDistance`.
function HPBarScale.fallback(gui: BillboardGui, scale: number, maxDistance: number)
	if not HPBarScale.enabled() then
		local size = gui.Size
		gui.Size = UDim2.new(size.X.Scale * scale, size.X.Offset * scale, size.Y.Scale * scale, size.Y.Offset * scale)
	end
	gui.MaxDistance = maxDistance
end

return HPBarScale

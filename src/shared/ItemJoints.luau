--!strict
-- ItemJoints (L-1018, Clément 23/12) : objets articulés, les animaux des zones 8 à 12 (premier modèle : ITM_Z10_Chameau).
-- Construction de Clément : `Root` invisible (PrimaryPart), pièces rigides reliées par des Motor6D, AnimationController /
-- Animator et Animations/Boucle (contrat L-339, jouée par ItemLoopController). Un Animator ne bouge que des pièces non
-- ancrées, tenues par leur seul Motor6D : le code n'ancre, ne soude et ne déplace que Root (et ce qu'il ajoute lui-même,
-- comme le halo) ; le moteur porte le reste. Root ancré, tout l'objet l'est : aucune pièce n'est simulée ni n'a de
-- propriétaire réseau.
-- Un modèle sans Motor6D n'est pas articulé : Driven rend nil et l'appelant fait comme avant.

local ItemJoints = {}

type Link = { other: BasePart, offset: CFrame }

-- Pièces de `model` portées par sa PrimaryPart à travers ses articulations (Motor6D, et ce qui est soudé derrière), avec
-- leur place AU REPOS dans le repère de la PrimaryPart (sans la pose de l'animation en cours). nil : modèle sans Motor6D
-- ou sans PrimaryPart. Une pièce reliée à rien n'y est pas : l'appelant la traite comme une pièce ordinaire (elle
-- tomberait). `live` : l'assemblage tel que le moteur le voit, coupé aux pièces ancrées (copies figées du socle « BEST
-- ITEM » : toutes ancrées, donc aucune pièce portée).
function ItemJoints.Driven(model: Model, live: boolean?): { [BasePart]: CFrame }?
	local root = model.PrimaryPart
	if root == nil or model:FindFirstChildWhichIsA("Motor6D", true) == nil then
		return nil
	end
	local links: { [BasePart]: { Link } } = {}
	local function link(from: BasePart?, to: BasePart?, offset: CFrame)
		if from and to then
			local list: { Link } = links[from] or {}
			links[from] = list
			table.insert(list, { other = to, offset = offset })
		end
	end
	for _, d in model:GetDescendants() do
		if d:IsA("JointInstance") then
			local offset = d.C0 * d.C1:Inverse()
			link(d.Part0, d.Part1, offset)
			link(d.Part1, d.Part0, offset:Inverse())
		elseif d:IsA("WeldConstraint") and d.Part0 and d.Part1 then
			local offset = d.Part0.CFrame:ToObjectSpace(d.Part1.CFrame)
			link(d.Part0, d.Part1, offset)
			link(d.Part1, d.Part0, offset:Inverse())
		end
	end
	local places: { [BasePart]: CFrame } = { [root] = CFrame.identity }
	local queue: { BasePart } = { root }
	local index = 1
	while queue[index] ~= nil do
		local part = queue[index]
		index += 1
		local list: { Link } = links[part] or {}
		for _, entry in list do
			local other = entry.other
			if not places[other] and other:IsDescendantOf(model) and not (live == true and other.Anchored) then
				places[other] = places[part] * entry.offset
				table.insert(queue, other)
			end
		end
	end
	places[root] = nil
	return places
end

return ItemJoints

-- Steal a Shop, chef 3D (01/12) : contrôle des PNJ de Workspace/_PROTO_PNJ dans le LAB, en Edit, SANS Play, pose de repos.
-- Pour chaque pièce d'accessoire (et chaque pièce du caddie) : les pièces du corps qu'elle traverse (hors la pièce du
-- corps qui la porte) et sa marge à elles, et les pièces qui ne touchent rien (elles flottent). La rotation du modèle ne
-- change rien à ces mesures : elles valent pour les 8 angles. Mesure sur une copie ancrée, rangée puis supprimée.
-- Marge : la plus petite distance entre deux boîtes orientées (pièces du corps = leurs boîtes, comme le chef anim), par
-- échantillonnage des sommets et des centres des faces ; négative = elles se recouvrent de tant.
local F = workspace:FindFirstChild("_PROTO_PNJ")
assert(F, "_PROTO_PNJ manquant")

-- distance signée d'un point à une boîte orientée (négative à l'intérieur)
local function sdBox(p: Vector3, cf: CFrame, size: Vector3): number
	local l = cf:PointToObjectSpace(p)
	local q = Vector3.new(math.abs(l.X), math.abs(l.Y), math.abs(l.Z)) - size / 2
	local outside = Vector3.new(math.max(q.X, 0), math.max(q.Y, 0), math.max(q.Z, 0)).Magnitude
	return outside + math.min(math.max(q.X, q.Y, q.Z), 0)
end
-- points d'une pièce : 8 sommets, 6 centres de faces, 12 milieux d'arêtes et le centre (27 points)
local function points(part: BasePart): { Vector3 }
	local out = {}
	local h = part.Size / 2
	for _, x in { -1, 0, 1 } do
		for _, y in { -1, 0, 1 } do
			for _, z in { -1, 0, 1 } do
				table.insert(out, part.CFrame:PointToWorldSpace(Vector3.new(x * h.X, y * h.Y, z * h.Z)))
			end
		end
	end
	return out
end
local function margin(a: BasePart, b: BasePart): number
	local m = math.huge
	for _, p in points(a) do m = math.min(m, sdBox(p, b.CFrame, b.Size)) end
	for _, p in points(b) do m = math.min(m, sdBox(p, a.CFrame, a.Size)) end
	return m
end

local BODY = {}
for _, n in { "Head", "UpperTorso", "LowerTorso", "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm",
	"RightHand", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot" } do BODY[n] = true end

local out = {}
local function check(model: Model, extra: Model?)
	local bodyParts = {}
	for _, c in model:GetChildren() do
		if c:IsA("BasePart") and BODY[c.Name] and c.Transparency < 1 then table.insert(bodyParts, c) end
	end
	local pieces = {}
	for _, acc in model:GetChildren() do
		if acc:IsA("Accessory") then
			local handle = acc:FindFirstChild("Handle")
			local weld = if handle then handle:FindFirstChild("AccessoryWeld") else nil
			local own = if weld and weld:IsA("Weld") then weld.Part1 else nil
			for _, p in acc:GetChildren() do
				if p:IsA("BasePart") then table.insert(pieces, { acc = acc.Name, part = p, own = own }) end
			end
		end
	end
	if extra then
		for _, p in extra:GetChildren() do
			if p:IsA("BasePart") and p.Transparency < 1 then table.insert(pieces, { acc = extra.Name, part = p, own = nil }) end
		end
	end
	table.insert(out, "== " .. model.Name)
	for _, pc in pieces do
		local hits = {}
		for _, b in bodyParts do
			if b ~= pc.own then
				local m = margin(pc.part, b)
				if m < 0.02 then table.insert(hits, ("%s %.2f"):format(b.Name, m)) end
			end
		end
		-- flotte ? la plus petite marge à toute autre pièce du modèle (corps, accessoires, caddie)
		local near = math.huge
		for _, b in bodyParts do near = math.min(near, margin(pc.part, b)) end
		for _, o in pieces do if o.part ~= pc.part then near = math.min(near, margin(pc.part, o.part)) end end
		local tag = ""
		if near > 0.03 then tag = (" FLOTTE (%.2f de tout)"):format(near) end
		if #hits > 0 or tag ~= "" then
			table.insert(out, ("  %s/%s : %s%s"):format(pc.acc, pc.part.Name, table.concat(hits, ", "), tag))
		end
	end
end
check(F.PROTO_Passant_Marche, F:FindFirstChild("ENV_Z1_Caddie"))
check(F.PROTO_Passant_Pirate)
check(F.PROTO_Guard_Pirate)
return table.concat(out, "\n")

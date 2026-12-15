--!nocheck
-- Banc fidelitemonde, point 1 : le badge de l'antivol collé à l'objet posé (prototype tools/clement/antivol_tag_proto.luau).
-- Vrai Unbox/AntiTheftChains. Objet posé comme le fait le serveur (UnboxService.prepare : toutes ses pièces en
-- CanQuery = false) : un bloc 4 × 4 × 2 (face avant à z = −1) sur un socle 4 × 0,5 × 4 qui dépasse devant (z = −2), et une
-- pièce Root invisible. Badge aux attributs du chef 3D (ceux du prototype). MODE = "on" : Features.ProtoFidelityWorld = true ;
-- "off" : fichier tel quel (jeu hors DEV : coupé).
-- Attendus calculés à la main (littéraux) : boîte visible x −2..2, y −2,5..2, z −2..2 (centre (0, −0,25, 0)) ;
-- d = clamp(0,42 × 4, 1,6, 3,2) = 1,68 ; x = 0,3 × 2 = 0,6 ; y = 0,25 × 2,25 = 0,5625 dans la boîte, soit 0,3125 dans le monde.
--   allumé (comme le prototype, rayon qui touche l'objet) : dos du badge sur la face du bloc, z = −1 ;
--   coupé (comme avant) : aucun contact, face avant de la boîte, z = −2.
local ON = MODE == "on"
print(`== Badge de l'antivol (interrupteur {if ON then "allumé" else "coupé"})`)

addModule("Config", "Features", SOURCES["shared/Config/Features.luau"])
addModule("Config", "DeepFreeze", SOURCES["shared/Config/DeepFreeze.luau"])
addModule("Config", "ProductIds", "return { IsDev = false }")
local Chains = loadSource(SOURCES["client/Controllers/Unbox/AntiTheftChains.luau"], "AntiTheftChains")

-- Le kit de Clément : FX_AntiTheft/Tag (Model) et ses attributs (antivol_tag_proto.luau).
local assets = newInst("Folder", "Assets", ReplicatedStorage)
local fx = newInst("Folder", "FX", assets)
local kit = newInst("Model", "FX_AntiTheft", fx)
local tag = newInst("Model", "Tag", kit)
for k, v in { Diameter = 2, FitShare = 0.42, MinDiameter = 1.6, MaxDiameter = 3.2, OffsetX = 0.3, OffsetY = 0.25, Tilt = 14, BlinkPeriod = 1, BlinkFastPeriod = 0.33 } do
	tag:SetAttribute(k, v)
end
newInst("Part", "Body", tag)
local light = newInst("Part", "Light", tag)
newInst("PointLight", "Glow", light)

-- L'objet posé, préparé comme par le serveur.
local plot = newInst("Model", "Plot", workspace)
local item = newInst("Model", "FloorItem", plot)
setp(item, "Pivot", CFrame.new())
item:SetAttribute("ItemUid", "ab")
local function piece(name, size, at, transparency)
	local p = newInst("Part", name, item)
	setp(p, "Size", size)
	setp(p, "CFrame", CFrame.new(at))
	setp(p, "Transparency", transparency or 0)
	setp(p, "CanCollide", false)
	setp(p, "CanTouch", false)
	setp(p, "CanQuery", false)
	return p
end
local body = piece("Body", Vector3.new(4, 4, 2), Vector3.new(0, 0, 0))
local plate = piece("Plate", Vector3.new(4, 0.5, 4), Vector3.new(0, -2.25, 0))
local root = piece("Root", Vector3.new(4, 4.5, 4), Vector3.new(0, -0.25, 0), 1)

check(Chains.Kit() == kit, "kit avec le badge Tag reconnu (AntiTheftTag allumé dans le fichier)")
local model = Chains.Wrap(item, kit)
local placed = model and model:FindFirstChild("Tag")
check(placed ~= nil, "badge posé sous l'objet (Model AntiTheftChains → Tag)")
if placed then
	local pos = placed:GetPivot().Position
	check(near(pos.X, 0.6) and near(pos.Y, 0.3125), `point visé (0,6 ; 0,3125) (lu : {pos})`)
	if ON then
		check(near(pos.Z, -1), `allumé : dos du badge collé à la face du bloc, z = −1 comme le prototype (lu : {pos.Z})`)
	else
		check(near(pos.Z, -2), `coupé : face avant de la boîte, z = −2, comme avant (lu : {pos.Z})`)
	end
	check(near(placed.Scale, 0.84), `échelle d / Diameter = 1,68 / 2 = 0,84 (lu : {placed.Scale})`)
end
-- Rayons : allumé, le premier touche le bloc (pièces du filtre requêtables) ; coupé, aucun ne touche (comme avant).
if ON then
	check(#RAYS >= 1 and RAYS[1].hit == body, `allumé : le premier rayon touche le bloc (rayons : {#RAYS})`)
	check(RAYS[1] and RAYS[1].queryable == 2, `allumé : bloc et socle requêtables le temps du rayon, Root invisible exclue (lu : {RAYS[1] and RAYS[1].queryable})`)
else
	check(#RAYS == 3 and RAYS[1].hit == nil and RAYS[2].hit == nil and RAYS[3].hit == nil, `coupé : 3 rayons, aucun contact (rayons : {#RAYS})`)
	check(body._writes.CanQuery == nil and plate._writes.CanQuery == nil, "coupé : CanQuery jamais écrit, exactement comme avant")
end
-- Après la pose : chaque pièce de l'objet a repris CanQuery = false (le serveur et les autres rayons ne voient rien).
check(body.CanQuery == false and plate.CanQuery == false and root.CanQuery == false, "après la pose : toutes les pièces de l'objet en CanQuery = false")
check(root._writes.CanQuery == nil, "pièce Root invisible jamais touchée")
-- Serveur intact : UnboxService passe toujours les pièces d'un objet posé en CanQuery = false.
local server = SOURCES["server/Services/UnboxService.luau"]
check(string.find(server, "local function prepare(part: BasePart)\n\tpart.Anchored = true\n\tpart.CanCollide = false\n\tpart.CanTouch = false\n\tpart.CanQuery = false\nend", 1, true) ~= nil, "serveur : UnboxService.prepare inchangé (CanQuery = false)")

print(`antivol {MODE} : {CHECKS} vérification(s), {FAILS} échec(s)`)

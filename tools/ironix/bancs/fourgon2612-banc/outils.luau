--!nocheck
-- Banc fourgon2612 : le fourgon en jeu, son âge ; l'écran de Clément en entier (ombre du titre et icône du bandeau) ; remise à zéro.
AV = serverModule("ArmoredVanService")
NIGHT = serverModule("NightCycleService")
VAN_AT = Vector3.new(45.7475, 0, 0) -- arche 1 (x 30) + arrière du fourgon (15,7475)
SPEED = 4.425 -- studs/s : de x 45,75 à x 709,51 en 150 s
make("TextLabel", { Name = "TitleShadow", Text = "TRUCK INCOMING!" }, ui("Scene.Banner.FaceIncoming"))
make("TextLabel", { Name = "TitleShadow", Text = "TRUCK CRASH!" }, ui("Scene.Banner.FaceCrash"))
make("ImageLabel", { Name = "EventIcon", Image = "rbxassetid://137706156410040" }, ui("Scene.Banner.Pop"))
function fourgon() return CollectionService:GetTagged("ArmoredVan")[1] end
function callVan(value)
	Workspace:SetAttribute("ArmoredVanNow", if value == nil then true else value)
	flush()
end
function vanAttrs() return Workspace:GetAttribute("VanPosition"), Workspace:GetAttribute("VanSpawnedAt") end
function vanAge()
	local at = Workspace:GetAttribute("VanSpawnedAt")
	return if at then Workspace:GetServerTimeNow() - at else nil
end
function vanTo(at)
	callVan()
	advance(1.05)
	assert(vanAge(), "pas de scène annoncée")
	if at > vanAge() then advance(at - vanAge()) end
end
function vanGone()
	local position, at = vanAttrs()
	return fourgon() == nil and position == nil and at == nil
end
function screenBack()
	return ui("Scene.Banner.FaceIncoming.TitleShadow").Text == "TRUCK INCOMING!" and ui("Scene.Banner.Pop.EventIcon").Image == "rbxassetid://137706156410040"
end
function cleanVan()
	AV.Stop()
	clean()
	NIGHT._set("Day")
	advance(0.1)
end
function tap() INPUT.InputBegan:Fire({ UserInputType = Enum.UserInputType.MouseButton1, KeyCode = Enum.KeyCode.Unknown, Position = Vector3.new(700, 100, 0) }) end

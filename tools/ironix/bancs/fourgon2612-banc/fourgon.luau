--!nocheck
-- Banc fourgon2612, entre setup.luau et rue.luau de camion2312 : le fourgon de Clément (boîte lue dans le DEV le 26/12 : 15,55 × 15,9 ×
-- 32,24, centre à z −0,3725, avant −Z), le mur de fin, et les vrais modules du fourgon.
FLAGS.VanCutscene = VAN ~= false
moduleScript(SERVICES, "ArmoredVanService", "server/Services/ArmoredVanService.luau")
moduleScript(CONTROLLERS, "ClientMotionController", "client/Controllers/ClientMotionController.luau")
VAN_ASSET = make("Model", { Name = "ENV_Event_ArmoredVan" }, ASSETS:FindFirstChild("Events"))
local body = make("Part", { Name = "Body", Anchored = true, Size = Vector3.new(15.55, 15.9, 32.24), CFrame = CFrame.new(0, 7.95, -0.3725), PivotOffset = CFrame.new(0, -7.95, 0.3725) }, VAN_ASSET)
VAN_ASSET.PrimaryPart = body
make("Attachment", { Name = "HealthBarPoint", CFrame = CFrame.new(0, 12, 0) }, body)
local wall = make("Model", { Name = "NextZoneWall" }, MAP)
wall.PrimaryPart = make("Part", { Name = "Wall", Anchored = true, Size = Vector3.new(2, 40, 60), CFrame = CFrame.new(730, 20, 0) }, wall)

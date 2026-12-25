--!nocheck
-- Banc vault2512, entre setup.luau et rue.luau de camion2312 : le coffre de Clément (repère local : pivot en bas au centre, face −Z),
-- son repère au bout de la rue, tourné vers le hub, et les vrais modules du coffre.
for _, name in { "FortuneTowerService", "EventTopService" } do moduleScript(SERVICES, name, `server/Services/{name}.luau`) end
moduleScript(SERVICES, "StoreHeistService", "stub/StoreHeistService")
moduleScript(CONTROLLERS, "FortuneTowerController", "client/Controllers/FortuneTowerController.luau")
moduleScript(CONTROLLERS.Truck, "CoffreArrivee", "client/Controllers/Truck/CoffreArrivee.luau")
local function v(x, y, z) return Vector3.new(x, y, z) end
VAULT_ASSET = make("Model", { Name = "ENV_Event_FortuneVault" }, ASSETS:FindFirstChild("Events"))
local base = make("Part", { Name = "Floor", Size = v(36, 0.45, 22), CFrame = CFrame.new(0, 0.225, 0), PivotOffset = CFrame.new(0, -0.225, 0) }, VAULT_ASSET)
VAULT_ASSET.PrimaryPart = base
make("Attachment", { Name = "HealthBarPoint", CFrame = CFrame.new(0, 16, -11) }, base)
local door = make("Part", { Name = "Window", Size = v(18, 14, 1.4), CFrame = CFrame.new(0, 7.5, -11) }, VAULT_ASSET)
make("Part", { Name = "Wheel", Size = v(4, 4, 1), CFrame = CFrame.new(0, 7.5, -12) }, door)
local away = make("Folder", { Name = "BreaksAway" }, VAULT_ASSET)
make("Part", { Name = "Wall_L", Size = v(1.2, 18.5, 22), CFrame = CFrame.new(-17.4, 9.7, 0) }, away)
make("Part", { Name = "Wall_R", Size = v(1.2, 18.5, 22), CFrame = CFrame.new(17.4, 9.7, 0) }, away)
make("Part", { Name = "Roof", Size = v(36.8, 1.2, 22.8), CFrame = CFrame.new(0, 19.6, 0) }, away)
make("Highlight", { Name = "OutlineHighlight", Enabled = true }, VAULT_ASSET)
VAULT_AT = Vector3.new(640, 0, 0)
VAULT_FRAME = CFrame.new(VAULT_AT) * CFrame.Angles(0, math.pi / 2, 0) -- face avant vers −X, vers le hub
MARK = make("Part", { Name = "FortuneVaultSpawn_Repere", Anchored = true, CanCollide = false, CanQuery = false, Size = v(4, 0.2, 4), CFrame = VAULT_FRAME }, MAP)
if MARK_ZONE ~= false then MARK:SetAttribute("Zone", MARK_ZONE or 5) end
addTag(MARK, "FortuneVaultSpawn")

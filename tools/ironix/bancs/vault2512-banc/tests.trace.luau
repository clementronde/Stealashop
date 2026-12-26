--!nocheck
-- La scène du camion, image par image : caméra, champ, HUD, textes, protection, sons, appels. run.sh compare la sortie du code
-- d'aujourd'hui à celle des quatre fichiers d'avant le coffre (commit AVANT), sans aucun écart permis.
local function f(n) return string.format("%.6f", n) end
local function line()
	local cf = CAMERA.CFrame
	local p, l, u = cf.Position, cf.LookVector, cf.UpVector
	local out = { "T", f(age() or -1), f(p.X), f(p.Y), f(p.Z), f(l.X), f(l.Y), f(l.Z), f(u.X), f(u.Y), f(u.Z), f(CAMERA.FieldOfView), tostring(CAMERA.CameraType), tostring(HUD.Enabled), tostring(SCREEN.Enabled) }
	for _, path in { "Scene", "Scene.SkipLabel", "Scene.Banner", "Scene.Prompt", "Scene.Bat", "Marker" } do table.insert(out, tostring(ui(path).Visible)) end
	for _, path in { "Scene.Banner.EventTitle", "Scene.Banner.EventText", "Scene.Prompt.CratesText" } do table.insert(out, ui(path).Text) end
	table.insert(out, f(ui("Scene.Bat.Swing").Rotation))
	local crates = 0
	for _, child in CAMERA:GetChildren() do if string.sub(child.Name, 1, 4) == "BOX_" then crates += 1 table.insert(out, f(child:GetPivot().Position.X + child:GetPivot().Position.Y * 7)) end end
	table.insert(out, `{crates} {#SOUNDS} {#serverCalls("TruckSceneDone")} {#STREAMS} {ALICE:GetAttribute("TruckSceneSafe")} {BOB:GetAttribute("TruckSceneSafe")} {find("TruckSmoke") ~= nil} {MOVES}`)
	print(table.concat(out, " "))
end
advance(1)
for _, case in {
	{ 1, Vector3.new(0, 3, 0), Vector3.new(1, 0, 0) }, { 2, Vector3.new(0, 3, 0), Vector3.new(-1, 0, 0) }, { 4, Vector3.new(0, 3, 0), Vector3.new(1, 0, 0) },
	{ 1, Vector3.new(400, 3, 5), Vector3.new(0, 0, -1) }, { 3, Vector3.new(420, 3, 10), Vector3.new(0.6, 0, 0.8) },
	{ 2, Vector3.new(0, 3, 0), Vector3.new(1, 0, 0), "passer" }, { 2, Vector3.new(0, 3, 0), Vector3.new(1, 0, 0), "partir" }, { 2, Vector3.new(0, 3, 0), Vector3.new(1, 0, 0), "porter" }, { 3, Vector3.new(0, 3, 0), Vector3.new(1, 0, 0), "rue" },
} do
	reset()
	placePlayer(case[2], case[3])
	print(`CAS zone {case[1]} {tostring(case[2])} {tostring(case[3])} {tostring(case[4])}`)
	if case[4] == "rue" then STREAM_TIME = 5 end
	ON_FRAME = line
	call(case[1])
	advance(2.6)
	if case[4] == "passer" then INPUT.InputBegan:Fire({ UserInputType = Enum.UserInputType.Touch, Position = Vector3.new(700, 100, 0) }) end
	if case[4] == "partir" then Workspace:SetAttribute("TruckSpawnNow", "Leave") end
	if case[4] == "porter" then ALICE:SetAttribute("Carrying", "Item") end
	advance(4)
	ON_FRAME = nil
	print(`FIN {Controller.GetState().Last} {Controller.GetState().Played} {leftovers()}`)
end

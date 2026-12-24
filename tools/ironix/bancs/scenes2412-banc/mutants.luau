---------------------------------------------------------------- scenes2412 : une règle cassée à la fois dans le vrai code
-- { scénario joué, vue, casse } ; run.sh lit les deux premiers. Chaque mutant doit faire rougir au moins un contrôle.
local SV, CL = "server/Services/", "client/Controllers/"
local CUT, TRAP, PVP, BATS, GUARDS = SV .. "CutsceneService.luau", SV .. "LockTrapService.luau", SV .. "PvPService.luau", SV .. "BatService.luau", SV .. "GuardService.luau"
local SCENE, CAST, HIDE = CL .. "Cutscene/Scene.luau", CL .. "Cutscene/Cast.luau", CL .. "Cutscene/Hide.luau"
local STAGE, OVER = "shared/Cutscene/Stage.luau", CL .. "Cutscene/Overlay.luau"
local MUTANTS = {
	-- quand la scène part
	["mut-dernier"] = { "renfort", "Other", function() mutate(TRAP, "if player ~= owner and player ~= target and root ~= nil", "if false and root ~= nil") end },
	["mut-verrou"] = { "deverrouille", "Hitter", function() mutate(TRAP, "record.Owner ~= owner or not ShopGlassExit.Locked(record.Plot, Workspace:GetServerTimeNow())", "record.Owner ~= owner") end },
	["mut-usage"] = { "renfort", "Other", function() mutate(CUT, "or not LockTrapService.LastIntruder(hitter, target)", "") end },
	["mut-nuit"] = { "nuitavant", "Hitter", function() mutate(CUT, "or NightCycleService.IsNight()\n\t\tor not LockTrap", "or not LockTrap") end },
	["mut-policenuit"] = { "policenuit", "Police", function() mutate(CUT, "or NightCycleService.IsNight() or Settings", "or Settings") end },
	["mut-tuto"] = { "tuto", "Hitter", function() mutate(CUT, "elseif TutorialService.IsActive(player) then", "elseif false then") end },
	["mut-duel"] = { "duel", "Hitter", function() mutate(TRAP, "PvPService.HitsPaused = LockTrapService.InDuel", "") end },
	["mut-autrescene"] = { "autrescene", "Hitter", function() mutate(CUT, "or player:GetAttribute(\"TruckSceneSafe\") == true then", "then") end },
	["mut-portee"] = { "portee", "Hitter", function() mutate(CUT, "if why == nil and CarryService.IsCarrying(target) then", "if false then") end },
	["mut-coupe"] = { "trace", "Victim", function() mutate(CUT, "or not LiveFeatures.On(\"HomeRunScene\")", "") end },
	["mut-coupepolice"] = { "trace", "Victim", function() mutate(CUT, "not LiveFeatures.On(\"PoliceScene\") or", "") end },
	["mut-absent"] = { "absents", "Hitter", function() mutate(STAGE, "add(Stage.Find(name))", "table.insert(found, script)") end },
	["mut-animation"] = { "sansanimation", "Hitter", function() mutate(STAGE, "add((AnimPlayer.findAnimation(AnimPlayer.playerFolder(), name)))", "table.insert(found, script)") end },
	["mut-reduit"] = { "reduits", "Victim", function() mutate(CUT, "if Settings.VfxReduced(target) then", "if false then") end },
	["mut-reduitmaison"] = { "reduits", "Victim", function() mutate(CUT, "\t\tcut(victim, true)", "\t\tcut(victim, false)") end },
	["mut-mouvement"] = { "policemouvement", "Police", function() mutate(SCENE, "Settings.VfxReduced(localPlayer) or reducedMotion()", "false") end },
	["mut-avantlecoup"] = { "homerun", "Hitter", function() mutate(BATS, "local sceneOk, scene = pcall(BatService.SceneAfterHit, player, target.player, target.usage, target.payload)", "local sceneOk, scene = pcall(BatService.SceneAfterHit, player, target.player, target.usage, target.payload) if scene then scene() scene = nil end") end },
	-- ce que le serveur tient
	["mut-heure"] = { "homerun", "Hitter", function() mutate(CUT, "count, \"HomeRunVictim\", startAt, hitter", "count, \"HomeRunVictim\", startAt + 0.1, hitter") end },
	["mut-immobile"] = { "homerun", "Hitter", function() mutate(CUT, "StatsService.SetSpeedModifier(player, Config.SpeedKey, 0)", "") end },
	["mut-main"] = { "homerun", "Hitter", function() mutate(CUT, "if not seat.Free and now >= seat.ControlAt then", "if false then") end },
	["mut-frappe"] = { "homerun", "Hitter", function() mutate(CUT, "return seats[player] ~= nil or paused(player)", "return paused(player)") end },
	["mut-duelgarde"] = { "duel", "Hitter", function() mutate(CUT, "return seats[player] ~= nil or paused(player)", "return seats[player] ~= nil") end },
	["mut-vol"] = { "homerun", "Hitter", function() mutate(CUT, "if owner ~= nil and seats[owner] ~= nil then", "if false then") end },
	["mut-sol"] = { "homerun", "Hitter", function() mutate(CUT, "return seats[owner] == nil and stealable(owner, itemUid)", "return stealable(owner, itemUid)") end },
	["mut-garde"] = { "policedouble", "Police", function() mutate(GUARDS, "or player:GetAttribute(\"CutsceneSafe\") == true", "") end },
	["mut-maison"] = { "homerun", "Other", function() mutate(CUT, "seat.HomingAt == nil and now >= homeAt and", "false and") end },
	["mut-troptot"] = { "homerun", "Other", function() mutate("shared/Config/Cutscene.luau", "Home = 5.65", "Home = 5") end },
	["mut-chute"] = { "reduits", "Victim", function() mutate(CUT, "return GlassThrowService.IsThrown(player) or BatService.IsRagdolled(player)", "return false") end },
	["mut-fin"] = { "muet", "Hitter", function() mutate(CUT, "if now >= seat.EndAt and", "if false and") end },
	["mut-demande"] = { "homerun", "Other", function() mutate(CUT, "stream(target, Stage.Avenue(place.Y) * Vector3.new(-15, 0, -311))", "") end },
	["mut-place"] = { "police", "Police", function() mutate(CUT, "Data.PoliceSpot(zoneAt(root.Position) or zone)", "Data.PoliceSpot(nil)") end },
	["mut-dehors"] = { "policemouvement", "Police", function() mutate(CUT, "capture() -- la police", "-- la police") end },
	["mut-double"] = { "police", "Police", function() mutate(GUARDS, "if ok and playing == true then\n\t\t\t\treturn", "if ok and playing == true then") end },
	["mut-ramasse"] = { "ramasse", "Police", function() mutate(SV .. "CarryService.luau", "if player:GetAttribute(\"CutsceneSafe\") == true then", "if false then") end },
	["mut-ramassetard"] = { "ramassetard", "Other", function() mutate(CUT, "cut(seat, true, Night.SendHomeDelay)", "release(seat, reason) task.delay(0.6, NightCycleService.SendHome, player)") end },
	["mut-colis"] = { "colis", "Police", function() end }, -- casse posée par colis.sh (StoreHeistService, reachRefusal)
	["mut-attente"] = { "ramasse", "Police", function() mutate(CUT, "if now >= seat.EndAt and (homeAt == nil or seat.Home or", "if now >= seat.StartAt + 4.7 and (homeAt ~= nil or seat.Home or") end },
	["mut-fenetre"] = { "fenetre", "Other", function() mutate(CUT, "if homeAt ~= nil and not seat.Cut then", "if not seat.Cut then") end },
	["mut-fenetrecoupee"] = { "fenetrecoupee", "Other", function() mutate(CUT, "if homeAt ~= nil and not seat.Cut then", "if homeAt ~= nil then") end },
	["mut-fenetreabsente"] = { "fenetre", "Other", function() mutate(CUT, "if homeAt ~= nil and not seat.Cut then", "if false then") end },
	["mut-abime"] = { "arretabime", "Other", function() mutate(CUT, "pcall(cut :: any, seat, seat.HomeAt ~= nil)", "true, cut(seat, seat.HomeAt ~= nil)") end },
	-- arrêts
	["mut-nuitarret"] = { "nuit", "Hitter", function() mutate(CUT, "if phase == \"Night\" then", "if false then") end },
	["mut-reponse"] = { "nuit", "Victim", function() mutate(CUT, "or seat.Cut or reason", "or reason") mutate(CUT, "seat.HomeAt = now + (delay or 0)", "seat.HomeAt = now + 0.1") end },
	["mut-morte"] = { "mort", "Hitter", function() mutate(CUT, "if bodyOf(player) ~= seat.Character then", "if false then") end },
	["mut-arret"] = { "camera", "Hitter", function() mutate(CUT, "Net.Server.CutsceneDone:Connect(onDone)", "") end },
	["mut-mort"] = { "mort", "Victim", function() mutate(SCENE, "current.Humanoid.Died:Connect(stop(\"Dead\"))", "current.Humanoid.Died:Connect(function() end)") mutate(SCENE, "if current.Humanoid.Health <= 0 or localPlayer.Character ~= current.Character then", "if false then") end },
	["mut-stop"] = { "nuit", "Victim", function() mutate(SCENE, "if session and session.Order.Id == id then", "if false then") end },
	["mut-volee"] = { "camera", "Hitter", function() mutate(SCENE, "(camera.CFrame.Position - written.Position).Magnitude > STOLEN", "false") end },
	["mut-caisse"] = { "caisse", "Victim", function() mutate(SCENE, "GetAttributeChangedSignal(\"RevealProtected\"):Connect(stop(\"Unbox\"))", "GetAttributeChangedSignal(\"RevealProtected\"):Connect(function() end)") end },
	["mut-tard"] = { "lent", "Hitter", function() mutate(SCENE, "if not loaded(current) or t > Config.LateMax then", "if false then") end },
	["mut-filet"] = { "muet", "Victim", function() mutate(SCENE, "film.Duration + Config.EndMargin, stop(\"End\"))", "film.Duration + Config.EndMargin, function() end)") end },
	["mut-repli"] = { "policerue", "Police", function() mutate(SCENE, "if order.Scene == \"Police\" and not Stage.Loaded(order.Place) then", "if false then") end },
	["mut-camion"] = { "policerue", "Police", function() mutate(STAGE, "if Workspace:GetAttribute(\"TruckZone\") == 1", "if false") end },
	-- tout est rendu
	["mut-type"] = { "homerun", "Hitter", function() mutate(SCENE, "(Workspace.CurrentCamera or camera).CameraType = Enum.CameraType.Custom", "") end },
	["mut-champ"] = { "homerun", "Hitter", function() mutate(SCENE, "camera.FieldOfView = current.Fov", "") end },
	["mut-hud"] = { "homerun", "Hitter", function() mutate(SCENE, "HudMask.Pop(KEY)", "") end },
	["mut-invites"] = { "homerun", "Hitter", function() mutate(SCENE, "ProximityPromptService.Enabled = current.Prompts", "") end },
	["mut-caches"] = { "homerun", "Hitter", function() mutate(SCENE, "\t\tcurrent.Cover.Restore,\n", "") end },
	["mut-valeurs"] = { "homerun", "Hitter", function() mutate(HIDE, "write(saved.Instance, saved.Property, saved.Before)", "") end },
	["mut-vitre"] = { "homerun", "Hitter", function() mutate(SCENE, "pane.Transparency = current.PaneBefore", "") end },
	["mut-copies"] = { "homerun", "Hitter", function() mutate(SCENE, "current.Folder:Destroy()", "") end },
	["mut-ecran"] = { "homerun", "Victim", function() mutate(SCENE, "\t\tcurrent.View.Destroy,\n", "") end },
	["mut-liaison"] = { "homerun", "Hitter", function() mutate(SCENE, "RunService:UnbindFromRenderStep(CAMERA_STEP)", "") end },
	-- le film
	["mut-marche"] = { "homerun", "Hitter", function() mutate(SCENE, "humanoid:Move(Vector3.zero, false)", "") end },
	["mut-alerte"] = { "homerun", "Hitter", function() mutate(SCENE, ", Also = HeistFeel.NeverMask", "") end },
	["mut-wanted"] = { "homerun", "Hitter", function() mutate(SCENE, "KeepScreens = { WANTED }", "KeepScreens = {}") end },
	["mut-sens"] = { "homerun", "Hitter", function() mutate(STAGE, "local turn = CFrame.lookAt(Vector3.zero, look)", "local turn = CFrame.identity") end },
	["mut-animheure"] = { "homerun", "Hitter", function() mutate(SCENE, "track.Animation, track.From + clock)\n\tend\n\tfor name, prop", "track.Animation, clock * 0.9)\n\tend\n\tfor name, prop") end },
	["mut-ragdoll"] = { "homerun", "Hitter", function() mutate(CAST, "\tmend(copy)\n", "") end },
	["mut-visage"] = { "homerun", "Hitter", function() mutate(SCENE, "Cast.Face(person, faceAt(shot.Face, t))", "") end },
	["mut-eclats"] = { "homerun", "Hitter", function() mutate(SCENE, "t >= Config.GlassAt and shot.Frame", "false and shot.Frame") end },
	["mut-taille"] = { "homerun", "Hitter", function() mutate(CAST, "model:ScaleTo(model:GetScale() * height / (high.Y - low.Y))", "") end },
	["mut-espace"] = { "homerun", "Victim", function() mutate(SCENE, "eye.Rotation + eye.Position * Config.SpaceWorld", "eye") end },
	["mut-relais"] = { "homerun", "Victim", function() mutate(SCENE, "takeOver(current, feet)\n", "\n") end },
	["mut-suivi"] = { "homerun", "Victim", function() mutate(SCENE, "camera.CFrame = frame * eye + slide", "camera.CFrame = frame * eye + slide * 0 + Vector3.new(4, 0, 0)") end },
	["mut-porte"] = { "police", "Police", function() mutate(CAST, "math.rad(door)", "math.rad(-door)") end },
	["mut-traits"] = { "homerun", "Hitter", function() mutate(OVER, "shown = not busy(x, line.Y, line.Width, line.Height)", "shown = false") end },
}
if MUTANT then
	local entry = MUTANTS[MUTANT]
	assert(entry, `mutant inconnu : {MUTANT}`)
	entry[3]()
end

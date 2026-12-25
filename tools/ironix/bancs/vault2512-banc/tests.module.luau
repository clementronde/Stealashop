--!nocheck
-- Le module et la Config disent les mêmes instants ; la caméra du coffre finit avec lui ; un seul interrupteur, coupé en PROD.
local module = requireModule(CONTROLLERS.Truck.CoffreArrivee, "client")
local config = sharedModule("Config/FortuneTower").Cutscene
check(module.C.FIN == 2.95 and config.Length == 2.95, "fin de la scène : 2,95 s dans le module et dans la Config")
check(module.C.IMPACT == 1.25 and module.C.HAUT == 90 and module.C.ANGLE == 112, "choc à 1,25 s, 90 studs, porte à 112°")
check(config.TruckBy == 0.9 and module.CUT.Plans[1].At == 0.9, "coffre attendu au premier plan, 0,90 s")
check(config.AnnounceTime == 1 and config.StreamTime == 1 and config.StartWindow == 0.4 and config.EndMargin == 0.5, "annonce, rue, retard et filet : ceux du camion")
check(config.SafeSettle == 0.6 and config.SafeMove == 6 and config.AlarmAtReturn == false and config.ImpactSound == "SFX_TruckHit", "protection, alarme, son")
local view = Shots.New({ Cut = module.CUT, Impact = 1.25, Spawn = Vector3.new(0, 0, 0), Street = EX, Side = 1, Eye = Vector3.new(-300, 13, 0), Look = EX, Fov = 70, Root = Vector3.new(-280, 3, 0) })
check(near(Shots.End(view), 2.95, 1e-9), `la caméra rend la main à {Shots.End(view)} s`)
local truck = Shots.New({ Impact = 2.205, Spawn = Vector3.new(0, 0, 0), Street = EX, Side = 1, Eye = Vector3.new(-300, 13, 0), Look = EX, Fov = 70, Root = Vector3.new(-280, 3, 0) })
check(near(Shots.End(truck), 4.555, 1e-9), "sans plans donnés : ceux du camion, 4,555 s")
local shake = Shots.Shake(view, 1.25)
check(near(shake.Y, 0.8, 1e-9) and near(Shots.Shake(truck, 2.205).Y, 0.55, 1e-9), "secousse 0,8 pour le coffre, 0,55 pour le camion")
local eye = Shots.At(view, 1.55)
check(close(eye, Vector3.new(-48, 5, -14), 1e-6), "plan de + 0,30 s : " .. tostring(eye))
check(string.find(FEATURES_FILE, "\n\tVaultCutscene = false,\n\tVaultCutsceneDev = true,\n", 1, true) ~= nil, "VaultCutscene = false, VaultCutsceneDev = true")

--!strict
-- Caméra (Cantin, 11/12 : « Pouvoir dézoomer plus que ce que l'on peut normalement dans le jeu »). Lu par
-- Controllers/CameraZoomController. Interrupteur Features.CameraZoomOut (PROD) / CameraZoomOutDev (DEV et TEST) ;
-- coupé : rien n'est posé, la valeur de StarterPlayer (128 studs chez Roblox) reste comme avant.
local DeepFreeze = require(script.Parent.DeepFreeze)

return DeepFreeze({
	-- V0 proposé (Cantin, 11/12), absent du doc : distance maximale de zoom arrière, en studs (Player.CameraMaxZoomDistance).
	MaxZoomDistance = 250,
})

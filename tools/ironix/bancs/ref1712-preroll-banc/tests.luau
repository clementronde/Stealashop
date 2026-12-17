--!nocheck
-- Banc ref1712-preroll (lot REF-1712, décision D5 de Cantin, publicité de chargement : « je valide sous réserve qu'elle ne
-- bloque jamais l'arrivée du joueur en cas d'indisponibilité ou d'échec »). Vrais DataService, PlotService, Shared/PreRoll,
-- Shared/LiveFeatures sur le faux Roblox d'a53 (montage du banc l911), copie du DEV de référence vue PROD
-- (ref1712-commun/config.sh prod : PreRollWait allumé, jeu hors DEV). Le banc l911 garde ses cas (pub en cours, Connected,
-- 120 s, parti, Presence nil, attente en erreur) ; ici, les cas d'échec qui lui manquent, en vue PROD.
-- PREROLL-1712 (Cantin 17/12, copie .avant-preroll1712) : secours ramené de 120 à 30 s depuis l'arrivée ; P0, P4 et P5
-- suivent (118/121 s → 28/31 s, Connected à 130 s → 40 s). Profil chargé pendant la pub : banc preroll1712.
--   P0 réglages : interrupteur allumé en vue PROD, attente au plus 30 s, écran de chargement du client au plus 45 s ;
--   P1 pub refusée ou indisponible (joueur Connected dès l'arrivée) : profil et parcelle tout de suite, aucun avertissement ;
--   P2 Presence absente (nil) : tout de suite ;
--   P3 lecture de Presence en erreur (Enum.PlayerPresence illisible) : tout de suite ;
--   P4 pub en échec, jamais Connected : profil chargé à 30 s au plus, avertissement, jamais avant 28 s ni après 31 s ;
--   P5 pub trop longue (Connected à 40 s) : chargé à 30 s, une seule session, rien de rechargé à Connected ;
--   P6 parti pendant la pub, revenu (même compte, Connected) : chargé tout de suite (aucun état d'attente resté) ;
--   P7 un joueur bloqué devant la pub ne retarde jamais un autre (chargé tout de suite).
-- Attentes en littéraux.
startServer()
local DS = serverModule("DataService")
local PreRoll = sharedModule("PreRoll")
local Features = sharedModule("Config/Features")

local function arrive(name, userId, presence)
	PRESET_PROFILES[`Player_{userId}`] = newProfile8()
	local player = make("Player", { Name = name, DisplayName = name, UserId = userId, Presence = presence }, nil)
	make("Backpack", { Name = "Backpack" }, player)
	make("PlayerGui", { Name = "PlayerGui" }, player)
	player.Parent = Players
	Players.PlayerAdded:Fire(player)
	return player
end
local function loaded(p)
	return DS.Get(p) ~= nil and p:GetAttribute("PlotIndex") ~= nil
end
section("P0 réglages")
check(Features.PreRollWait == true and PreRoll.On() == true, "P0 vue PROD de référence : PreRollWait allumé, PreRoll.On() vrai hors du jeu DEV")
check(PreRoll.MaxWait == 30, `P0 attente au plus 30 s ({PreRoll.MaxWait})`)
check(string.find(SOURCES["first/LoadingConfig.luau"] or "", "\tMaxWait = 45, ", 1, true) ~= nil, "P0 écran de chargement du client : on entre au plus tard à 45 s (LoadingConfig.MaxWait), profil chargé ou non")

section("P1 pub refusée ou indisponible")
local rita = arrive("Rita", 201, "Enum.PlayerPresence.Connected")
advance(0.5)
check(loaded(rita), "P1 Connected dès l'arrivée : profil et parcelle en moins de 0,5 s")
check(not logHas("toujours pas Connected", "WARN", "server"), "P1 aucun avertissement d'attente")
leave(rita)

section("P2 Presence absente")
local nino = arrive("Nino", 202, nil)
advance(0.5)
check(loaded(nino), "P2 Presence nil : chargé en moins de 0,5 s")
leave(nino)

section("P3 Presence illisible")
do
	rawset(Enum, "PlayerPresence", setmetatable({}, { __index = function()
		error("PlayerPresence illisible (banc)")
	end }))
	local ivo = arrive("Ivo", 203, "Enum.PlayerPresence.Loading")
	advance(0.5)
	check(loaded(ivo), "P3 lecture de Presence en erreur : chargé en moins de 0,5 s (jamais d'attente sur un doute)")
	rawset(Enum, "PlayerPresence", nil)
	check(Enum.PlayerPresence.Connected == "Enum.PlayerPresence.Connected", "P3 Enum rendu")
	leave(ivo)
end

section("P4 pub en échec, jamais Connected")
local t0 = now()
local otto = arrive("Otto", 204, "Enum.PlayerPresence.Loading")
advance(27.5)
check(DS.Get(otto) == nil, `P4 à {string.format("%.1f", now() - t0)} s : pas encore de profil (pub toujours affichée)`)
local loadedAt = nil
for _ = 1, 40 do
	advance(0.1)
	if loaded(otto) then
		loadedAt = now() - t0
		break
	end
end
check(loadedAt ~= nil and loadedAt >= 28 and loadedAt <= 31, `P4 profil et parcelle chargés quand même à {tostring(loadedAt and string.format("%.1f", loadedAt))} s (entre 28 et 31)`)
check(logHas("toujours pas Connected", "WARN", "server"), "P4 avertissement « toujours pas Connected »")
leave(otto)

section("P5 pub trop longue")
local t1 = now()
local lea = arrive("Lea", 205, "Enum.PlayerPresence.Loading")
advance(31)
check(loaded(lea), `P5 à {string.format("%.0f", now() - t1)} s : chargé sans attendre la fin de la pub`)
local first = DS.Get(lea)
advance(9)
lea.Presence = "Enum.PlayerPresence.Connected"
advance(5)
check(DS.Get(lea) == first and loaded(lea), "P5 Connected ensuite : même profil, rien de rechargé (une seule session)")
leave(lea)

section("P6 parti pendant la pub, revenu")
local max1 = arrive("Max", 206, "Enum.PlayerPresence.Loading")
advance(3)
leave(max1)
advance(1)
local max2 = arrive("Max", 206, "Enum.PlayerPresence.Connected")
advance(0.5)
check(loaded(max2), "P6 revenu (Connected) : chargé en moins de 0,5 s")
check(DS.Get(max1) == nil, "P6 l'ancien objet Player n'a pas de profil")
leave(max2)
-- Les joueurs des cas précédents sont partis : 6 parcelles libres.

section("P7 un joueur bloqué ne retarde pas les autres")
local zed = arrive("Zed", 207, "Enum.PlayerPresence.Loading")
advance(1)
local amy = arrive("Amy", 208, "Enum.PlayerPresence.Connected")
advance(0.5)
check(#Players:GetPlayers() == 2 and loaded(amy) and DS.Get(zed) == nil, "P7 Amy (Connected) chargée tout de suite pendant que Zed regarde encore la pub")

summary("banc ref1712-preroll")

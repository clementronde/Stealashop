-- Banc ref1712-v22, partie « zones » (lot REF-1712, décision D4 de Cantin du 17/12 soir). Lu APRÈS tests.luau du banc
-- cinemav22 (passe « on », sans sa ligne de bilan) : mêmes faux Roblox d'a53, mêmes assets factices, même fonction play().
-- La copie de src est celle du DEV de référence (ref1712-commun/config.sh dev) : UnboxCamera et UnboxCameraDev à false,
-- anciennes ouvertures E2 (RevealOnCrate, UnboxChestV5, UnboxCinemaV2) et offres D2 coupées, jeu DEV.
--   C  configuration lue par le vrai Config/Features et le vrai UnboxPlan : Réserve coupée, film v22b allumé ;
--   P  plafond du serveur (vrai UnboxPlan.serverMaxSeconds) au moins film 24,7 + sons 6 + marge 8 = 38,7 s pour chaque
--      rareté et chaque classe de taille, sans RevealOnCrate ni UnboxChestV5 ;
--   Z  film joué de bout en bout dans chaque zone 1 à 6, pour chaque rareté de colis livrée dans la zone (BoxModel.ByZone,
--      en littéraux ci-dessous) : colis du rayon marqué BoxModelZone = zone, modèle BOX_Z<zone>_<Rareté> pris par le film,
--      objet de la zone, LUCK du serveur, rien ne reste.
-- Attentes en littéraux.

section("REF-1712 C : configuration du DEV de référence (Réserve E2, D2, UnboxCamera coupés)")
local F = sharedModule("Config/Features", "client")
for _, name in { "UnboxCamera", "RevealOnCrate", "UnboxChestV5", "UnboxCinemaV2", "StarterPackAuto", "AutoOfferQueue" } do
	check(F[name] == false and F[name .. "Dev"] == false, `C {name} et {name}Dev à false dans la copie (lus {tostring(F[name])}, {tostring(F[name .. "Dev"])})`)
end
for _, name in { "UnboxCinemaV22", "UnboxCinemaEverywhere", "CinemaV22AisleFix", "CinemaV22PlayerSettings", "UnboxV22Answers1612", "UnboxV22Fixes", "RevealHostFix1612", "LockpickOnOpen", "LockpickSkill" } do
	check(F[name .. "Dev"] == true and Scene.FeatureOn(name) == true, `C D4 : {name} allumé dans le jeu DEV de référence`)
end
check(Scene.Enabled() == true, "C film v22b allumé (CinemaV22Scene.Enabled) avec UnboxCamera coupé")
check(UnboxPlan.revealOnCrate() == false, "C UnboxPlan.revealOnCrate() = false (montée sur le colis coupée)")

section("REF-1712 P : plafond du serveur sans les anciennes ouvertures")
for _, rarity in { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret" } do
	for _, size in { "Small", "Large", "Colossal" } do
		local cap = UnboxPlan.serverMaxSeconds(rarity, size, 1)
		check(type(cap) == "number" and cap >= 38.7 - 1e-6, `P {rarity} {size} (1 action) : plafond {cap} s ≥ 38,7 s`)
	end
end

section("REF-1712 Z : film v22b dans chaque zone 1 à 6")
-- BoxModel.ByZone (Clément 11/12), recopié ici en littéraux.
local BY_ZONE = {
	[1] = { "Common", "Rare" },
	[2] = { "Common", "Uncommon", "Rare" },
	[3] = { "Common", "Uncommon", "Rare" },
	[4] = { "Common", "Uncommon", "Rare", "Epic" },
	[5] = { "Uncommon", "Rare", "Epic", "Legendary" },
	[6] = { "Rare", "Epic", "Legendary", "Mythic" },
}
local BoxModelMod = sharedModule("BoxModel", "client")
check(BoxModelMod.Enabled() == true, "Z modèles de colis par zone allumés dans le DEV de référence (BoxPerZone)")
-- Modèles de zone factices (contrat de la démo : Body, Lid), comme les BOX_<Rareté> de tests.luau.
for zone, list in BY_ZONE do
	for _, r in list do
		local box = make("Model", { Name = `BOX_Z{zone}_{r}` }, boxes)
		local body = make("Part", { Name = "Body", Size = Vector3.new(2.6, 1.8, 1.5), CFrame = CFrame.new(0, 0.9, 0), Material = "Enum.Material.Wood" }, box)
		local lid = make("Model", { Name = "Lid" }, box)
		make("Part", { Name = "LidTop", Size = Vector3.new(2.6, 0.2, 1.5), CFrame = CFrame.new(0, 1.9, 0) }, lid)
		box.PrimaryPart = body
	end
end
local zonesPlayed = 0
for zone = 1, 6 do
	for _, r in BY_ZONE[zone] do
		local item = pickItem(zone, r) or pickItem(zone, "Common") or pickItem(zone, "Uncommon") or pickItem(zone, "Rare")
		check(item ~= nil, `Z zone {zone} {r} : un objet de la zone en tirage`)
		if item then
			local shelf = make("Model", { Name = `BOX_{r}` }, Workspace)
			shelf:SetAttribute("BoxModelZone", zone)
			local input = {
				ItemId = item.Id, Weight = 3.2, Effect = nil,
				Plan = UnboxPlan.parse(`Hammer:{r}|12|2.5`),
				Lucks = { [0] = 1, [1] = 2.5 }, Scale = nil, Base = base(), ShelfBox = shelf,
			}
			local options = Scene.Options(input)
			check(options ~= nil and options.modele ~= nil and options.modele.Name == `BOX_Z{zone}_{r}`,
				`Z zone {zone} {r} : modèle de colis de la zone pris par le film ({options and options.modele and options.modele.Name})`)
			check(options ~= nil and options.zone == zone and options.boite == r, `Z zone {zone} {r} : film de la zone {zone}, colis {r}`)
			play(`zone {zone} {r}`, input, { film = "Commun", min = 10, lucks = { "×1.00 LUCK", "×2.50 LUCK" }, perfects = 1, name = item.DisplayName, weight = "3.2 kg" })
			shelf:Destroy()
			zonesPlayed += 1
		end
	end
end
check(zonesPlayed == 20, `Z 20 films joués (6 zones, raretés livrées) : {zonesPlayed}`)

summary("banc ref1712-v22 zones")

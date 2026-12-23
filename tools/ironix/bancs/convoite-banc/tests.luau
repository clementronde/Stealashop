-- Banc convoite (L-1007). run.sh pose devant : SOURCES.actuel (src), ../ancienprofil-banc/monde.luau, PASSE ("dev" : le dépôt tel
-- quel, jeu DEV ; "coupe" : les deux interrupteurs à false, jeu DEV ; "prod" : le dépôt tel quel, jeu PROD), PARTIE (nil : tout).
-- Vols joués pour de vrai : porte cassée, StealItem Begin / End, portage, dépôt (PvPService, CarryService, DisplayService), profils
-- dans les vrais DataService et ProfileStore. Attentes écrites à la main.
local total, echecs = 0, 0
local function verifie(ok, label, detail)
	total += 1
	if ok then
		if VERBOSE then
			print("  ok " .. label)
		end
	else
		echecs += 1
		print("ÉCHEC " .. label .. (if detail ~= nil then " : " .. tostring(detail) else ""))
	end
	return ok
end
local ALLUME = PASSE == "dev"
local function partie(name, f)
	if PARTIE == nil or PARTIE == name then
		f()
	end
end
local GAME = if PASSE == "prod" then 10774998269 else 10774974820
local VRAIS = {}
for name in string.gmatch("Data Display Inventory Stats Plot Carry PvP Coveted Revenge Monetization Rebirth PawnShop Admin Unbox HeldItem Index", "%w+") do
	table.insert(VRAIS, name .. "Service")
end
local BOT = "PLOT_Shop_6" -- boutique du bot
METHODS.EquipTool = function(self, tool) -- comme Roblox : l'outil passe dans le personnage
	tool.Parent = self.Parent
end
-- Réglage posé dans la copie de src le temps de `f` : { fichier, motif, remplacement }, chacun trouvé une seule fois.
local function regle(list, f)
	local avant = table.clone(SOURCES.actuel)
	for _, one in list do
		local source, n = string.gsub(SOURCES.actuel[one[1]], one[2], one[3])
		verifie(n == 1, "réglage du banc posé : " .. one[2], n)
		SOURCES.actuel[one[1]] = source
	end
	f()
	SOURCES.actuel = avant
end
local function serveur()
	local s
	s = Serveur({ gameId = GAME, vrais = VRAIS, passKo = true, bouchons = {
		WindowService = function(server)
			return { CanBeHit = function() return true end, OnBroken = function(f) server.casse = f end, OnRebuilt = function() end, OnHit = function() end,
				AddRebuildGate = function() end, IsBroken = function() return true end, IsBreaking = function() return false end,
				GetWindowId = function(plot) return plot.Name end }
		end,
		AntiCheatService = function() return { Verify = function() return true end, Allow = function() end } end,
		BotService = function(server)
			server.bot = {}
			return { IsBotPlot = function(plot) return plot.Name == BOT end, GetExposed = function() return server.bot end,
				Hold = function(_, uid) server.tenu = uid return true end, Release = function() server.tenu = nil return true end,
				IsHeld = function(_, uid) return server.tenu == uid end, TakeHeld = function() server.tenu, server.bot = nil, {} return true end }
		end,
	} })
	for index = 1, 6 do
		local plot = s.Workspace:FindFirstChild("PLOT_Shop_" .. index)
		plot.DepositZone.Position, plot.DepositZone.Size = plot.Bounds.Position, plot.Bounds.Size
	end
	s.Plot, s.Display, s.Carry, s.Held = s.module("Services/PlotService"), s.module("Services/DisplayService"), s.module("Services/CarryService"), s.module("Services/HeldItemService")
	return s
end
local UID = 5000
local function neuf()
	UID += 1
	return UID
end
local function entre(s, id, name)
	local p = s.arrive(name or ("J" .. id), id)
	local d = s.Data.Get(p)
	d.Tutorial.Done = true
	d.Lifetime.PlaySeconds = 1000000 -- plus débutant (BeginnerRobShield)
	return p
end
local function calme() -- fin de la protection de chargement (ShopHiddenWhileLoading)
	Attendre(90)
end
local function objet(id, extra)
	local item = { Id = id or "Z1_ChocolatDeDubai", Source = "NPC", At = 1, Zone = 1, Weight = 20 }
	for k, v in extra or {} do
		item[k] = v
	end
	return item
end
-- Prise d'un objet exposé, objet porté. Rend false si le serveur la refuse.
local function prend(s, thief, victim, uid)
	local plot = s.Plot.GetPlot(victim)
	local slot
	for key, held in s.Data.Get(victim).Display do
		if held == uid then
			slot = tonumber(key)
		end
	end
	if slot == nil then
		return false
	end
	s.casse({ Kind = "Plot", Model = plot, WindowId = plot.Name, Breaker = thief })
	thief.Character.HumanoidRootPart.Position = plot:FindFirstChild(string.format("DisplaySlot_%02d", slot)).WorldPosition
	Attendre(0.2)
	local index = plot:GetAttribute("PlotIndex")
	s.demande("StealItem", thief, index, slot, "Begin")
	Attendre(s.shared("Config/PvP").StealGrabTime + 0.1)
	s.demande("StealItem", thief, index, slot, "End")
	Attendre(0.1)
	return s.Carry.IsCarrying(thief)
end
local function rentre(s, thief)
	local root, home = thief.Character.HumanoidRootPart, s.Plot.GetPlot(thief).Bounds.Position
	Attendre((root.Position - home).Magnitude / 15) -- le temps du trajet (contrôle anti-triche de CarryService)
	root.Position = home
	Attendre(0.5)
end
-- Vol complet, puis l'objet est exposé chez le voleur (prêt à être revolé).
local function vole(s, thief, victim, uid)
	if not prend(s, thief, victim, uid) then
		return false
	end
	rentre(s, thief)
	local ok = s.Data.Get(thief).Items[uid] ~= nil and s.Data.Get(victim).Items[uid] == nil
	s.Held.Stow(thief)
	s.Display.PlaceAuto(thief, uid)
	return ok
end
local function pose(s, p, uid, item)
	s.Data.Get(p).Items[uid] = item
	return s.Display.PlaceAuto(p, uid)
end
local function nombre(s, p, uid)
	local item = s.Data.Get(p).Items[uid]
	local mark = item and item.Coveted
	return mark and mark.Count
end
local function noms(t)
	local list = {}
	for k in t or {} do
		table.insert(list, tostring(k))
	end
	table.sort(list)
	return table.concat(list, ",")
end
local function pareil(a, b)
	if type(a) ~= "table" or type(b) ~= "table" then
		return a == b
	end
	for k, v in a do
		if not pareil(v, b[k]) then
			return false
		end
	end
	for k in b do
		if a[k] == nil then
			return false
		end
	end
	return true
end
-- Modèles de l'arbre qui portent un des deux attributs : « nom=nombre/palier ».
local function montres(s)
	local out = {}
	for _, inst in s.Workspace:GetDescendants() do
		local count, tier = inst:GetAttribute("StolenCount"), inst:GetAttribute("StolenTier")
		if count ~= nil or tier ~= nil then
			table.insert(out, inst)
		end
	end
	return out
end
local function texte(list)
	local out = {}
	for _, inst in list do
		table.insert(out, `{inst:GetAttribute("StolenCount")}/{inst:GetAttribute("StolenTier")}`)
	end
	table.sort(out)
	return table.concat(out, " ")
end
local function dort(jours)
	Monde.NOW += jours * 86400
end
local function sauve(s, id)
	local at = Base[s.Data.GetStoreName()]
	return at and at["Player_" .. id] and at["Player_" .. id].Data
end

partie("paliers", function()
	local s = serveur()
	local C = s.shared("Config/Coveted")
	for _, case in { { 0, 0 }, { 1, 0 }, { 2, 0 }, { 3, 1 }, { 4, 1 }, { 5, 2 }, { 9, 2 }, { 10, 3 }, { 500, 3 } } do
		verifie(C.TierOf(case[1]) == case[2], `palier de {case[1]} vol(s)`, C.TierOf(case[1]))
	end
	for label, item in { absent = {}, texte = { Coveted = "7" }, vide = { Coveted = {} }, nan = { Coveted = { Count = 0 / 0 } }, negatif = { Coveted = { Count = -4 } }, infini = { Coveted = { Count = math.huge } } } do
		verifie(C.CountOf(item) == 0, `nombre illisible ({label}) = 0`, C.CountOf(item))
	end
	verifie(C.CountOf(nil) == 0, "nombre sans objet = 0")
	verifie(C.On() == ALLUME, "interrupteur de la passe", C.On())
end)

partie("vol", function()
	local s = serveur()
	local ada, bob, cid, dan = entre(s, 5001, "Ada"), entre(s, 5002, "Bob"), entre(s, 5003, "Cid"), entre(s, 5004, "Dan")
	calme()
	local jour = (Monde.START + math.floor(Monde.NOW)) // 86400
	pose(s, ada, "x", objet(nil, { Odds = 40 }))
	verifie(#montres(s) == 0, "jamais volé : aucun attribut")
	local argent = s.Data.Get(bob).Cash
	verifie(vole(s, bob, ada, "x"), "Bob vole l'objet d'Ada")
	local item = s.Data.Get(bob).Items.x
	if ALLUME then
		verifie(nombre(s, bob, "x") == 1, "1er vol : 1", nombre(s, bob, "x"))
		verifie(noms(item.Coveted.By) == "5002" and item.Coveted.Day == jour, "voleur du jour gardé", noms(item.Coveted.By))
		verifie(PasJson(item) == nil, "objet rangeable en JSON", PasJson(item))
		verifie(texte(montres(s)) == "1/0", "exposé : nombre 1, palier 0", texte(montres(s)))
	else
		verifie(noms(item) == "At,Id,Odds,Source,Weight,Zone", "coupé : champs de l'objet comme avant", noms(item))
		verifie(#montres(s) == 0, "coupé : aucun attribut")
	end
	verifie(item.Id == "Z1_ChocolatDeDubai" and item.Weight == 20 and item.Odds == 40 and item.Source == "PvP" and item.Zone == 1, "reste de l'objet inchangé")
	verifie(s.Data.Get(bob).Cash == argent, "aucun argent donné")
	verifie(s.Data.Get(bob).Lifetime.Steals == 1, "statistique de vol comme avant")
	if ALLUME then
		-- Deux amis en boucle, le même jour : un par voleur.
		for _ = 1, 3 do
			verifie(vole(s, ada, bob, "x") and vole(s, bob, ada, "x"), "aller-retour joué")
		end
		verifie(nombre(s, bob, "x") == 2, "deux amis en boucle : 2 et pas 7", nombre(s, bob, "x"))
		verifie(vole(s, cid, bob, "x") and nombre(s, cid, "x") == 3, "3e voleur : 3", nombre(s, cid, "x"))
		verifie(texte(montres(s)) == "3/1", "exposé : 3 vols, palier 1", texte(montres(s)))
		-- Porté : le nombre d'avant ce vol suit sur le modèle, puis disparaît avec lui.
		verifie(prend(s, dan, cid, "x"), "Dan, jamais compté aujourd'hui, emporte l'objet")
		local Find = s.shared("CarryVisualFind")
		local visual = Find.Find(dan.Character)
		verifie(visual ~= nil and visual:GetAttribute("StolenCount") == 3 and visual:GetAttribute("StolenTier") == 1, "objet porté : 3 vols, palier 1")
		verifie(nombre(s, cid, "x") == 3, "vol en cours : pas encore compté")
		-- Rendu : Dan échoue, l'objet revient sans compter.
		s.Carry.FailNoDrop(dan, "Hit")
		Attendre(0.5)
		verifie(s.Data.Get(cid).Items.x ~= nil and nombre(s, cid, "x") == 3 and noms(s.Data.Get(cid).Items.x.Coveted.By) == "5001,5002,5003", "objet rendu en route : pas compté", nombre(s, cid, "x"))
		-- Lendemain, même serveur : les mêmes comptent de nouveau, la mémoire repart de zéro.
		dort(1)
		Attendre(5)
		verifie(vole(s, bob, cid, "x") and nombre(s, bob, "x") == 4, "jour suivant : le même voleur compte", nombre(s, bob, "x"))
		verifie(noms(s.Data.Get(bob).Items.x.Coveted.By) == "5002" and s.Data.Get(bob).Items.x.Coveted.Day == jour + 1, "jour suivant : voleurs d'hier effacés", noms(s.Data.Get(bob).Items.x.Coveted.By))
		-- En main.
		s.Held.Stow(bob)
		s.Display.Unplace(bob, "x")
		verifie(s.Held.Give(bob, "x") == true and texte(montres(s)) == "4/1", "tenu en main : 4 vols, palier 1", texte(montres(s)))
		-- Départ de la victime en plein vol : l'objet part avec elle, sans compter.
		s.Held.Stow(bob)
		s.Display.PlaceAuto(bob, "x")
		verifie(prend(s, dan, bob, "x"), "Dan emporte l'objet de Bob")
		s.part(bob)
		Attendre(20)
		verifie(sauve(s, 5002).Items.x.Coveted.Count == 4 and s.Data.Get(dan).Items.x == nil, "victime partie en route : pas compté", sauve(s, 5002).Items.x.Coveted.Count)
		-- La marque (donc les UserId des voleurs) ne part dans aucun envoi au client.
		local fuite = nil
		local function fouille(v, nom, vus)
			if type(v) ~= "table" or getmetatable(v) ~= nil or vus[v] then
				return
			end
			vus[v] = true
			for k, x in v do
				if k == "Coveted" or k == "By" then
					fuite = nom
				end
				fouille(x, nom, vus)
			end
		end
		for _, envoi in s.sent do
			fouille(envoi.args, envoi.name, {})
		end
		verifie(#s.sent > 20 and fuite == nil, "voleurs jamais envoyés au client", fuite)
	end
end)

partie("ailleurs", function() -- bot, magasin PNJ, reprise au sol d'un portage
	local s = serveur()
	local ada = entre(s, 5011, "Ada")
	calme()
	local def = s.shared("Config/Items").ById.Z1_ChocolatDeDubai
	s.bot = { [1] = { Uid = "b1", ItemId = def.Id, Income = 1 } }
	local plot = s.Workspace:FindFirstChild(BOT)
	s.casse({ Kind = "Plot", Model = plot, WindowId = BOT, Breaker = ada })
	ada.Character.HumanoidRootPart.Position = plot:FindFirstChild("DisplaySlot_01").WorldPosition
	Attendre(0.2)
	s.demande("StealItem", ada, 6, 1, "Begin")
	Attendre(s.shared("Config/PvP").StealGrabTime + 0.1)
	s.demande("StealItem", ada, 6, 1, "End")
	Attendre(0.1)
	verifie(s.Carry.IsCarrying(ada), "objet du bot emporté")
	rentre(s, ada)
	local item = s.Data.Get(ada).Items.b1
	verifie(item ~= nil and item.Coveted == nil, "vol au bot : pas compté")
	verifie(#montres(s) == 0, "vol au bot : aucun attribut")
	s.Held.Stow(ada)
	local ok = pcall(s.Carry.StartCarry, ada, { Kind = "Item", ItemId = def.Id, DisplayName = "x", Rarity = def.Rarity, Income = 1, Zone = 1 })
	verifie(ok and #montres(s) == 0, "objet d'un magasin PNJ porté : aucun attribut")
end)

partie("serveurs", function() -- changement de serveur, départ, profil d'hier
	if not ALLUME then
		return
	end
	local a = serveur()
	local ada, bob = entre(a, 5021, "Ada"), entre(a, 5022, "Bob")
	calme()
	pose(a, ada, "x", objet())
	verifie(vole(a, bob, ada, "x") and vole(a, ada, bob, "x"), "vol et reprise du jour")
	verifie(nombre(a, ada, "x") == 2, "deux voleurs : 2", nombre(a, ada, "x"))
	a.part(ada)
	a.part(bob)
	Attendre(20)
	local stocke = sauve(a, 5021).Items.x
	verifie(stocke ~= nil and stocke.Coveted.Count == 2 and noms(stocke.Coveted.By) == "5021,5022", "sauvé avec l'objet", stocke and noms(stocke.Coveted.By))
	verifie(#Refus == 0, "aucune valeur refusée par le magasin", Refus[1])
	local b = serveur()
	ada, bob = entre(b, 5021, "Ada"), entre(b, 5022, "Bob")
	calme()
	verifie(nombre(b, ada, "x") == 2, "autre serveur : nombre gardé", nombre(b, ada, "x"))
	verifie(vole(b, bob, ada, "x") and nombre(b, bob, "x") == 2, "autre serveur, même jour : pas recompté", nombre(b, bob, "x"))
	b.arret()
	-- Lendemain : la mémoire du jour part au chargement, le nombre reste.
	dort(1)
	local c = serveur()
	bob = entre(c, 5022, "Bob")
	local item = c.Data.Get(bob).Items.x
	verifie(item.Coveted.Count == 2 and item.Coveted.By == nil and item.Coveted.Day == nil, "chargé le lendemain : voleurs effacés, nombre gardé", noms(item.Coveted))
	ada = entre(c, 5021, "Ada")
	calme()
	verifie(vole(c, ada, bob, "x") and nombre(c, ada, "x") == 3, "chargé le lendemain : compte de nouveau", nombre(c, ada, "x"))
	c.arret()
end)

partie("anciens", function() -- ancien profil, profil déjà marqué, champ abîmé
	local jour = (Monde.START + math.floor(Monde.NOW)) // 86400
	local s = serveur()
	local p = entre(s, 5031, "Vieux")
	local d = s.Data.Get(p)
	d.Items.vieux = objet()
	d.Items.marque = objet(nil, { Coveted = { Count = 7, Day = jour, By = { ["9001"] = true } } })
	d.Items.hier = objet(nil, { Coveted = { Count = 6, Day = jour - 1, By = { ["9001"] = true, ["9002"] = true } } })
	s.arret()
	local s2 = serveur()
	p = entre(s2, 5031, "Vieux")
	d = s2.Data.Get(p)
	verifie(noms(d.Items.vieux) == "At,Id,Source,Weight,Zone", "ancien objet : champs inchangés au chargement", noms(d.Items.vieux))
	verifie(pareil(d.Items.marque.Coveted, { Count = 7, Day = jour, By = { ["9001"] = true } }), "marque du jour : inchangée au chargement")
	if ALLUME then
		verifie(pareil(d.Items.hier.Coveted, { Count = 6 }), "marque d'hier : voleurs effacés, nombre gardé")
	else
		verifie(pareil(d.Items.hier.Coveted, { Count = 6, Day = jour - 1, By = { ["9001"] = true, ["9002"] = true } }), "coupé : marque existante laissée telle quelle")
	end
	calme()
	s2.Display.PlaceAuto(p, "marque")
	verifie(texte(montres(s2)) == (if ALLUME then "7/2" else ""), "objet déjà marqué exposé", texte(montres(s2)))
	-- Le champ suit l'objet au vol, interrupteur coupé compris.
	local q = entre(s2, 5032, "Voleur")
	calme()
	verifie(vole(s2, q, p, "marque"), "objet marqué volé")
	local mark = s2.Data.Get(q).Items.marque.Coveted
	verifie(mark ~= nil and mark.Count == (if ALLUME then 8 else 7), "la marque suit l'objet", mark and mark.Count)
	if not ALLUME then
		verifie(noms(mark.By) == "9001", "coupé : voleurs du jour inchangés", noms(mark.By))
	end
	-- Champ abîmé : repart de zéro sans casser le vol.
	s2.Data.Get(p).Items.abime = objet(nil, { Coveted = "?" })
	s2.Display.PlaceAuto(p, "abime")
	verifie(vole(s2, q, p, "abime"), "champ abîmé : vol réussi")
	if ALLUME then
		verifie(nombre(s2, q, "abime") == 1, "champ abîmé : repart à 1")
	end
	-- Horloge d'un autre serveur en avance d'un jour : sa mémoire vaut encore.
	if ALLUME then
		local demain = (Monde.START + math.floor(Monde.NOW)) // 86400 + 1
		pose(s2, p, "avance", objet(nil, { Coveted = { Count = 3, Day = demain, By = { ["5032"] = true } } }))
		verifie(vole(s2, q, p, "avance") and nombre(s2, q, "avance") == 3, "horloge en avance : pas recompté", nombre(s2, q, "avance"))
		-- Borne : 20 voleurs déjà notés, le 21e ne compte pas et ne grossit pas le profil.
		local by = {}
		for i = 1, 20 do
			by[tostring(8000 + i)] = true
		end
		pose(s2, p, "plein", objet(nil, { Coveted = { Count = 30, Day = demain - 1, By = by } }))
		verifie(vole(s2, q, p, "plein"), "objet plein volé")
		local n = 0
		for _ in s2.Data.Get(q).Items.plein.Coveted.By do
			n += 1
		end
		verifie(n == 20 and nombre(s2, q, "plein") == 30, "mémoire bornée à 20 voleurs", n)
	end
	s2.arret()
end)

partie("systemes", function() regle({ { "shared/Config/Features.luau", "\n\tRebirth = %a+,", "\n\tRebirth = true," }, { "shared/Config/Features.luau", "\n\tRebirthBT = %a+,", "\n\tRebirthBT = true," } }, function() -- vente, revenu, renaissance, remise à zéro et restauration admin, caisse exclusive
	local s = serveur()
	local p, chef = entre(s, 5041, "Ada"), entre(s, 296770611, "Ironix")
	calme()
	local jour = (Monde.START + math.floor(Monde.NOW)) // 86400
	local function marque()
		return { Count = 12, Day = jour, By = { ["9001"] = true } }
	end
	local d = s.Data.Get(p)
	d.Items.nu, d.Items.marque = objet(), objet(nil, { Coveted = marque() })
	local Pawn = s.module("Services/PawnShopService")
	verifie(Pawn.PriceOf(p, "nu") ~= nil and Pawn.PriceOf(p, "nu") == Pawn.PriceOf(p, "marque"), "même prix de vente avec ou sans vols")
	s.Display.PlaceAuto(p, "nu")
	local revenu = s.Display.GetIncome(p)
	s.Display.Unplace(p, "nu")
	s.Display.PlaceAuto(p, "marque")
	verifie(revenu > 0 and s.Display.GetIncome(p) == revenu, "même revenu avec ou sans vols", s.Display.GetIncome(p))
	verifie(Pawn.SellOne(p, "marque") ~= nil and d.Items.marque == nil, "objet convoité vendu : il part avec sa marque")
	-- Renaissance : l'objet gardé garde sa marque.
	local tier = s.shared("Config/Rebirths").Get(1)
	d.Items.nu = nil
	d.Items.requis, d.Items.garde = objet(tier.ItemId), objet(nil, { Coveted = marque() })
	d.Cash, d.BestHeistZone = tier.Cash, 6
	local ok, why = s.module("Services/RebirthService").Request(p, 1)
	verifie(ok, "renaissance faite", why)
	verifie(d.Items.requis == nil and d.Items.garde ~= nil and pareil(d.Items.garde.Coveted, marque()), "renaissance : la marque reste sur l'objet gardé")
	if PASSE == "prod" then
		s.arret()
		return -- remise à zéro refusée en PROD (AdminProdSafety, ProdProfileReset DEV seul)
	end
	-- Remise à zéro : l'objet de la caisse exclusive reste avec sa marque, le reste part.
	d.Items.disco = objet("Exclusive_DiscoBall", { Coveted = marque() })
	local Admin = s.module("Services/AdminService")
	local function commande(text)
		local out = {}
		s.task.spawn(function()
			out.ok, out.message = Admin.Run(chef, "ResetProfile", p, nil, text, p.Name)
			out.fini = true
		end)
		Jusqua(function() return out.fini end, 60)
		return out
	end
	local out = commande("RESET")
	verifie(out.ok == true, "remise à zéro acceptée", out.message)
	Attendre(20)
	p = entre(s, 5041, "Ada")
	d = s.Data.Get(p)
	verifie(d.Items.garde == nil and d.Items.disco ~= nil and pareil(d.Items.disco.Coveted, marque()), "remise à zéro : objet exclusif gardé avec sa marque", noms(d.Items))
	out = commande("RESTORE")
	verifie(out.ok == true, "restauration acceptée", out.message)
	Attendre(20)
	p = entre(s, 5041, "Ada")
	d = s.Data.Get(p)
	verifie(d.Items.garde ~= nil and pareil(d.Items.garde.Coveted, marque()), "restauration : objet rendu avec sa marque", noms(d.Items))
	s.arret()
	verifie(#Refus == 0, "aucune valeur refusée par le magasin", Refus[1])
end) end)

partie("revanche", function() -- l'accroche partagée avec RevengeService, et sa copie
	if not ALLUME then
		return
	end
	regle({
		{ "shared/Config/Monetization.luau", "local REVENGE_READY = %a+", "local REVENGE_READY = true" },
		{ "shared/Config/Features.luau", "\n\tRevengeDev = %a+,", "\n\tRevengeDev = true," },
		{ "shared/Config/Features.luau", "\n\tDevPublishedPurchases = %a+,", "\n\tDevPublishedPurchases = true," },
		{ "shared/Config/ProductIds.luau", "\n\tRevenge1 = %d+,", "\n\tRevenge1 = 8819," },
		{ "shared/Config/ProductIds.luau", "\n\tRevenge2 = %d+,", "\n\tRevenge2 = 8849," },
		{ "shared/Config/ProductIds.luau", "\n\tRevenge3 = %d+,", "\n\tRevenge3 = 8899," },
	}, function()
	local s = serveur()
	local ada, bob = entre(s, 5051, "Ada"), entre(s, 5052, "Bob")
	calme()
	pose(s, ada, "x", objet(nil, { Coveted = { Count = 9 } }))
	verifie(vole(s, bob, ada, "x") and nombre(s, bob, "x") == 10, "10e vol compté", nombre(s, bob, "x"))
	verifie(texte(montres(s)) == "10/3", "10 vols, palier 3", texte(montres(s)))
	local revenge = s.Data.Get(ada).Monetization.Revenge
	local id = next(revenge and revenge.Thefts or {})
	if verifie(id ~= nil, "RevengeService toujours appelé : fiche du vol écrite") then
		local fiche = revenge.Thefts[id]
		verifie(fiche.Item.Coveted == nil, "fiche sans la marque")
		fiche.Asked, fiche.Seen, fiche.Windows = 1, 1, 1
		local M = s.module("Services/MonetizationService")
		M.Revenge.grant(ada, s.Data.Get(ada), s.shared("Config/Monetization").Revenge.Offers[fiche.Tier])
		local copie
		for _, item in s.Data.Get(ada).Items do
			copie = item
		end
		verifie(copie ~= nil and copie.Paid == true and copie.Coveted == nil, "copie rachetée : repart à 0")
	end
	end)
end)

local function noms_enfants(inst)
	local list = {}
	for _, child in inst:GetChildren() do
		table.insert(list, child.Name)
	end
	table.sort(list)
	return table.concat(list, ",")
end
partie("client", function() -- CovetedFxController sur des modèles faits à la main
	local s = serveur()
	local CS = s.game:GetService("CollectionService")
	local ajout, retrait, suivis = {}, {}, {}
	CS.GetInstanceAddedSignal = function(_, tag) return { Connect = function(_, f) ajout[tag] = f end } end
	CS.GetInstanceRemovedSignal = function(_, tag) return { Connect = function(_, f) retrait[tag] = f end } end
	CS.GetTagged = function(_, tag) return suivis[tag] or {} end
	local I = s.instance
	local folder = s.game:GetService("ReplicatedStorage"):FindFirstChild("Assets")
	local function cree(class, name, parent)
		local inst = I(class, parent)
		inst.Name = name
		return inst
	end
	local joueur = cree("Player", "Moi", nil)
	s.Players._p.LocalPlayer = joueur
	local V3 = getmetatable(s.Workspace.PLOT_Shop_1.Bounds.Position)
	local function a_studs(x) return setmetatable({ X = x, Y = 0, Z = 0 }, V3) end
	s.Workspace._p.CurrentCamera = { CFrame = { Position = a_studs(0) } }
	local function modele(name, count, tier, label, avecTexte)
		local m = cree("Model", name, s.Workspace)
		local part = cree("Part", "Corps", m)
		part.Position = a_studs(10)
		m._p.PrimaryPart = part
		local bb = cree("BillboardGui", label, m)
		bb.Enabled = true
		cree("TextLabel", "ItemName", bb).Text = "Dubai Chocolate"
		if avecTexte then
			local texteVole = cree("TextLabel", "StolenLabel", bb)
			texteVole.Text, texteVole.Visible = "STOLEN x99", true -- le gabarit laissé visible par erreur
		end
		m:SetAttribute("StolenCount", count)
		m:SetAttribute("StolenTier", tier)
		return m, part, bb
	end
	local sans, sansPart, sansBB = modele("sans", 3, 1, "BB_Item")
	suivis.DisplayItem = { sans }
	s.task.spawn(s.module("client/Controllers/CovetedFxController").Start)
	verifie(#sansPart:GetChildren() == 0 and #sansBB:GetChildren() == 1 and #sans:GetChildren() == 2 and sansBB.ItemName.Text == "Dubai Chocolate", "rien de livré : rien de montré")
	local fxFolder = cree("Folder", "FX", folder)
	for tier = 1, 3 do
		cree("Attachment", "Aura" .. tier, cree("Part", "Root", cree("Model", "FX_Coveted_" .. tier, fxFolder)))
	end
	local a, aPart, aBB = modele("a", 3, 1, "BB_Item", true)
	ajout.DisplayItem(a)
	verifie(noms_enfants(aPart) == "Aura1", "palier 1 : effet FX_Coveted_1 posé", noms_enfants(aPart))
	verifie(aBB.StolenLabel.Text == "STOLEN x3" and aBB.StolenLabel.Visible == true, "palier 1 : « STOLEN x3 » montré", aBB.StolenLabel.Text)
	Attendre(2)
	verifie(noms_enfants(aPart) == "Aura1", "toujours une seule copie après plusieurs revues", noms_enfants(aPart))
	a:SetAttribute("StolenCount", 10)
	a:SetAttribute("StolenTier", 3)
	Attendre(0.5)
	verifie(noms_enfants(aPart) == "Aura3", "palier changé : un seul effet, le nouveau", noms_enfants(aPart))
	verifie(aBB.StolenLabel.Text == "STOLEN x10", "palier 3 : « STOLEN x10 »", aBB.StolenLabel.Text)
	-- Distance (Config/DisplayHalo : 50 studs, éteint au-delà de 55), objet à 10 studs de l'origine.
	for _, case in { { 64, "Aura3" }, { 70, "" }, { 62, "" }, { 59, "Aura3" } } do
		s.Workspace.CurrentCamera.CFrame.Position = a_studs(case[1])
		Attendre(0.5)
		verifie(noms_enfants(aPart) == case[2], `caméra à {case[1] - 10} studs : « {case[2]} »`, noms_enfants(aPart))
	end
	joueur:SetAttribute(s.shared("Config/Settings").VfxAttribute, false)
	Attendre(0.5)
	verifie(noms_enfants(aPart) == "" and aBB.StolenLabel.Visible == true, "VISUAL EFFECTS sur OFF : pas d'aura, texte gardé")
	joueur:SetAttribute(s.shared("Config/Settings").VfxAttribute, true)
	Attendre(0.5)
	verifie(noms_enfants(aPart) == "Aura3", "VISUAL EFFECTS rallumé : aura revenue")
	retrait.DisplayItem(a)
	Attendre(0.5)
	verifie(noms_enfants(aPart) == "", "objet parti : effet retiré")
	local b, bPart, bBB = modele("b", 5, 2, "BB_Carry", true)
	ajout.CarriedItem(b)
	Attendre(0.5)
	verifie(noms_enfants(bPart) == "Aura2" and bBB.StolenLabel.Text == "STOLEN x5", "objet porté : effet et texte du palier 2")
	local c, cPart, cBB = modele("c", 2, 0, "BB_Item", true)
	ajout.DisplayItem(c)
	verifie(noms_enfants(cPart) == "" and cBB.StolenLabel.Visible == false, "2 vols : ni aura ni texte")
	local d, _, dBB = modele("d", nil, nil, "BB_Item", true)
	ajout.DisplayItem(d)
	verifie(dBB.StolenLabel.Visible == false, "jamais volé, ou interrupteur coupé : texte caché")
	verifie(fxFolder.FX_Coveted_3.Root:FindFirstChild("Aura3") ~= nil, "modèle de Clément intact")
end)

for _, err in Erreurs do
	verifie(false, "aucune erreur de script", err)
end
print(`{total} vérification(s), {echecs} échec(s)`)

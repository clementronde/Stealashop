--!nocheck
-- LECTURE SEULE (MAP-016, 10/12) : mesure l'interieur libre de la salle des deux magasins du pilote _PROTO_ZONE4_PREHISTOIRE (Nord = MAMMOTH MART, Sud = REX & CO.) dans le DEV.
-- Ne cree, ne deplace, ne modifie rien (aucun Instance.new, aucune ecriture de propriete, pas de ChangeHistory), a lancer en Edit, sans Play.
-- Reference de Clement (10/12) : interieur 112,5 x 157,5 (+-0,5), vitre 77 x 34 au meme endroit, plafond a 23,85 (soit 23,4 au-dessus du dessus du sol 0,45).
--
-- Deux methodes, comparees :
--   (A) RAYONS depuis 6 points de la salle (3 profondeurs x 2 hauteurs) vers les flancs, le fond, le plafond. Un rayon ne voit que les pieces CanQuery = true : les maillages
--       et Collision_Coque du Rex v17b sont en CanQuery = false (decision de zone4_13), donc la methode A ne voit PAS le Rex pose ; elle sert au Nord tant qu'il est en gabarit
--       (Parts) et a verifier ce qu'un rayon de jeu verrait. Les pieces de Salle (rayons garnis), WindowFractured, Shutter, Door, Bounds, SignPart sont ignorees ; la vitre (Window)
--       limite le devant.
--   (B) FACES INTERIEURES des pieces de collision (Collision_Coque : Mur_Flanc_G/D, Mur_Fond, Mur_Dalle_Plafond) : lues dans leurs CFrame et Size, sans rayon. C'est la reference du Rex
--       pose (les rayons du jeu se heurtent a ces pieces quand elles sont CanQuery, et le joueur marche entre elles). Absentes tant que zone4_09 / zone4_13 n'a pas ete lance.
--   (C) Pour memoire : la boite du maillage ENV_Z4_*_CoqueInterieur (MeshPart), Floor, Window, Bounds.
-- Sortie : un tableau par magasin et une ligne CONFORME OUI / NON avec l'ecart chiffre.
local PILOTE = "_PROTO_ZONE4_PREHISTOIRE"
local MAGASINS = { { "GAB_Magasin_Nord", "Nord" }, { "GAB_Magasin_Sud", "Sud" } }
local LARG, PROF, HAUT_PLAFOND = 112.5, 157.5, 23.85   -- reference
local HAUT_SOUS_PLAFOND = 23.4                          -- sous-face du plafond au-dessus du dessus du sol (0,45)
local VITRE_L, VITRE_H = 77, 34
local TOL = 0.5
local DECALAGE_LINTEAU_VITRE = 1.125                    -- plan avant de la salle, depuis le centre de la vitre
local IGNORES = { "Salle", "WindowFractured", "Shutter", "Door", "Bounds", "SignPart" }

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f(n) return n and ("%.3f"):format(n) or "-" end
local function ok(v, ref, tol) return v ~= nil and math.abs(v - ref) <= (tol or TOL) end

local pilote = workspace:FindFirstChild(PILOTE)
if not pilote then note("ARRET : " .. PILOTE .. " absent de Workspace."); return fin() end
note(("[MESURE SALLES Z4] pilote %s, lecture seule. Reference : %s x %s, plafond %s (%s de haut), vitre %s x %s, tolerance +-%s"):format(PILOTE, LARG, PROF, HAUT_PLAFOND, HAUT_SOUS_PLAFOND, VITRE_L, VITRE_H, TOL))

local function mesurer(nomModele, etiquette)
	note(("---- %s (%s) ----"):format(etiquette, nomModele))
	local m = pilote:FindFirstChild(nomModele)
	if not m then note("   modele absent."); return end
	local floor, win = m:FindFirstChild("Floor"), m:FindFirstChild("Window")
	if not (floor and win and floor:IsA("BasePart") and win:IsA("BasePart")) then note("   Floor ou Window absent : mesure impossible."); return end
	-- axe de la salle : de la vitre vers le fond (+z pour le Nord, -z pour le Sud)
	local sens = (floor.Position.Z - win.Position.Z) >= 0 and 1 or -1
	local xC = floor.Position.X
	local solTop = floor.Position.Y + floor.Size.Y / 2
	note(("   Floor : centre (%s, %s, %s), taille %s x %s x %s, dessus a y %s ; Window : centre (%s, %s, %s), taille %s x %s x %s ; sens du fond : %s z"):format(
		f(floor.Position.X), f(floor.Position.Y), f(floor.Position.Z), f(floor.Size.X), f(floor.Size.Y), f(floor.Size.Z), f(solTop),
		f(win.Position.X), f(win.Position.Y), f(win.Position.Z), f(win.Size.X), f(win.Size.Y), f(win.Size.Z), sens > 0 and "+" or "-"))
	local rueY = win.Position.Y - 18.037                  -- dessus de la rue d'apres la vitre (repere du gabarit : vitre a 18,037)
	local zAvant = win.Position.Z + sens * DECALAGE_LINTEAU_VITRE   -- plan avant de la salle (face avant du maillage de salle)
	note(("   Vitre : %s x %s (reference %s x %s) ; bas de la vitre a %s au-dessus de la rue (1,037 attendu) ; centree en x : ecart %s"):format(
		f(win.Size.X), f(win.Size.Y), VITRE_L, VITRE_H, f(win.Position.Y - win.Size.Y / 2 - rueY), f(win.Position.X - xC)))

	-- (A) rayons -------------------------------------------------------------------------------------------------------------------------------------------------------------
	local params = RaycastParams.new()
	local exclus = {}
	for _, nom in IGNORES do
		local e = m:FindFirstChild(nom)
		if e then exclus[#exclus + 1] = e end
	end
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclus
	params.RespectCanCollide = false
	local larg, prof, plaf, sansTouche, nRayons = {}, {}, {}, 0, 0
	local hitsParNom = {}
	local function tire(o, d)
		nRayons += 1
		local r = workspace:Raycast(o, d, params)
		if not r then sansTouche += 1 end
		return r
	end
	for _, fp in { 0.25, 0.5, 0.75 } do
		local zP = zAvant + sens * (PROF * fp)
		for _, h in { 5, 12 } do
			local o = Vector3.new(xC, solTop + h, zP)
			local g, d = tire(o, Vector3.new(-200, 0, 0)), tire(o, Vector3.new(200, 0, 0))
			if g and d then larg[#larg + 1] = d.Position.X - g.Position.X; hitsParNom[g.Instance.Name] = true; hitsParNom[d.Instance.Name] = true end
			local fd = tire(o, Vector3.new(0, 0, sens * 400))
			local av = tire(o, Vector3.new(0, 0, -sens * 400))
			if fd then hitsParNom[fd.Instance.Name] = true end
			if fd and av then prof[#prof + 1] = (fd.Position.Z - av.Position.Z) * sens end
			local u = tire(o, Vector3.new(0, 200, 0))
			if u then plaf[#plaf + 1] = u.Position.Y; hitsParNom[u.Instance.Name] = true end
		end
	end
	local function mm(t) if #t == 0 then return nil, nil end local a, b = t[1], t[1] for _, v in t do a = math.min(a, v); b = math.max(b, v) end return a, b end
	local lmin, lmax = mm(larg); local pmin, pmax = mm(prof); local umin, umax = mm(plaf)
	local noms = {}
	for n in hitsParNom do noms[#noms + 1] = n end
	table.sort(noms)
	note(("   (A) RAYONS (%d tires, %d sans arret) : largeur libre %s a %s ; profondeur face arriere de la vitre -> fond %s a %s ; plafond a y %s a %s (%s a %s de haut sous plafond au-dessus du sol)"):format(
		nRayons, sansTouche, f(lmin), f(lmax), f(pmin), f(pmax), f(umin), f(umax), umin and f(umin - solTop) or "-", umax and f(umax - solTop) or "-"))
	note("       pieces touchees : " .. (#noms > 0 and table.concat(noms, ", ") or "aucune (tout est CanQuery = false : normal pour le Rex v17b, voir (B))"))

	-- (B) pieces de collision -----------------------------------------------------------------------------------------------------------------------------------------------
	local cc = m:FindFirstChild("Collision_Coque")
	local bLarg, bProf, bPlaf, bHaut
	if cc then
		local g, d, fo, dalle = cc:FindFirstChild("Mur_Flanc_G"), cc:FindFirstChild("Mur_Flanc_D"), cc:FindFirstChild("Mur_Fond"), cc:FindFirstChild("Mur_Dalle_Plafond")
		if g and d then bLarg = (d.Position.X - d.Size.X / 2) - (g.Position.X + g.Size.X / 2) end
		if fo then
			local faceFond = fo.Position.Z - sens * fo.Size.Z / 2   -- face tournee vers la salle
			bProf = (faceFond - zAvant) * sens
		end
		if dalle then bPlaf = dalle.Position.Y - dalle.Size.Y / 2; bHaut = bPlaf - solTop end
		note(("   (B) COLLISION_COQUE : largeur entre faces des flancs %s ; profondeur (plan avant de la salle a la face du fond) %s ; sous-face du plafond a y %s, soit %s au-dessus du sol"):format(f(bLarg), f(bProf), f(bPlaf), f(bHaut)))
		local autres = {}
		for _, p in cc:GetChildren() do
			if p:IsA("BasePart") and p.Name ~= "Mur_Flanc_G" and p.Name ~= "Mur_Flanc_D" and p.Name ~= "Mur_Fond" and p.Name ~= "Mur_Dalle_Plafond" then autres[#autres + 1] = p.Name end
		end
		table.sort(autres)
		note(("       autres pieces de collision : %d (%s)"):format(#autres, table.concat(autres, ", ")))
	else
		note("   (B) COLLISION_COQUE absente (zone4_09 ou zone4_13 pas encore passe) : rien a mesurer par cette methode.")
	end

	-- (C) maillage de salle, Floor, Bounds -----------------------------------------------------------------------------------------------------------------------------------
	local mail = m:FindFirstChild("Maillages")
	local coq = mail and mail:FindFirstChild("ENV_Z4_" .. (etiquette == "Nord" and "Mammoth" or "Rex") .. "_CoqueInterieur")
	if coq and coq:IsA("BasePart") then
		note(("   (C) ENV_Z4_*_CoqueInterieur : boite %s x %s x %s (attendu 112,5 x 35,04 ou 35,34 x 159 : la boite compte le tunnel de la vitre et 1,5 de depassement a l'avant) ; CanQuery %s"):format(
			f(coq.Size.X), f(coq.Size.Y), f(coq.Size.Z), tostring(coq.CanQuery)))
	else
		note("   (C) pas de maillage CoqueInterieur (gabarit en Parts).")
	end
	local fl = floor.Size.Z
	note(("   (C) Floor : largeur %s, profondeur %s (reference %s) ; Bounds : %s"):format(f(floor.Size.X), f(fl), PROF, (function()
		local b = m:FindFirstChild("Bounds")
		return b and b:IsA("BasePart") and ("%s x %s x %s"):format(f(b.Size.X), f(b.Size.Y), f(b.Size.Z)) or "absent"
	end)()))

	-- verdict ------------------------------------------------------------------------------------------------------------------------------------------------------------------
	local ecarts = {}
	local function verifie(nom, v, ref)
		if v == nil then return end
		if not ok(v, ref) then ecarts[#ecarts + 1] = ("%s %s au lieu de %s (ecart %+.3f)"):format(nom, f(v), ref, v - ref) end
	end
	verifie("Floor largeur", floor.Size.X, LARG)
	verifie("Floor profondeur", fl, PROF)
	verifie("vitre largeur", win.Size.X, VITRE_L)
	verifie("vitre hauteur", win.Size.Y, VITRE_H)
	if cc then
		verifie("(B) largeur", bLarg, LARG)
		verifie("(B) profondeur", bProf, PROF)
		verifie("(B) hauteur sous plafond", bHaut, HAUT_SOUS_PLAFOND)
	else
		if lmin then verifie("(A) largeur mini", lmin, LARG); verifie("(A) largeur maxi", lmax, LARG) end
		if umin then verifie("(A) hauteur sous plafond mini", umin - solTop, HAUT_SOUS_PLAFOND); verifie("(A) hauteur sous plafond maxi", umax - solTop, HAUT_SOUS_PLAFOND) end
		-- la profondeur par rayon part de la face de la vitre tournee vers la salle ; le plan avant de la salle est 1,125 apres le centre de la vitre : on retire l'ecart (1,125 - epaisseur / 2)
		local ecartAvant = DECALAGE_LINTEAU_VITRE - win.Size.Z / 2
		if pmin then verifie("(A) profondeur mini (depuis le plan avant de la salle)", pmin - ecartAvant, PROF); verifie("(A) profondeur maxi (depuis le plan avant de la salle)", pmax - ecartAvant, PROF) end
	end
	if #ecarts == 0 then
		note(("   => %s : CONFORME OUI (112,5 x 157,5 x 23,4, vitre 77 x 34, +-%s)%s"):format(etiquette, TOL, cc and " [methode B, pieces de collision]" or " [methode A, rayons : pas de Collision_Coque]"))
	else
		note(("   => %s : CONFORME NON : %s"):format(etiquette, table.concat(ecarts, " ; ")))
	end
end

for _, mg in MAGASINS do mesurer(mg[1], mg[2]) end
note("[MESURE SALLES Z4] fin. Rien n'a ete ecrit.")
return fin()

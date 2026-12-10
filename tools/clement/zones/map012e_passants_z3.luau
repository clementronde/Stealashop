--!nocheck
-- MAP-012e (10/12) : les figurants Passant_S3_* de Map/Zone_3 depassent la fin de la zone 3 (x 998, ZoneGate_4) de 21 a 35 studs
-- (releve du DRY_RUN de map024, DEV v2085). Ce script les ramene dans la zone 3 : chaque objet nomme Passant_S3_* (Model ou BasePart)
-- dont la boite depasse X_FIN - MARGE est glisse vers l'ouest (-x) du depassement + MARGE ; y et z gardes. Rien n'est detruit.
-- Avant d'ecrire : il liste chaque objet (chemin, classe, parent, boite x, scripts / Humanoid / Animator dedans) pour savoir si
-- ce sont du decor ou des PNJ animes. Si un objet contient un Humanoid, ou si son parent s'appelle Trajets / WitnessPaths, il le
-- signale « A LA MAIN » et n'y touche pas (un trajet de PNJ se refait a la main, pas par glissement).
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, apres map024 et avant bounds_invisible. DRY_RUN = true par defaut.
-- Annuler : MODE = "RESTAURER" (attribut OrigCFrame / OrigPivot pose sur chaque objet deplace).
local DRY_RUN = true
local MODE = "POSER"          -- "POSER" ou "RESTAURER"
local DEV_PLACE_ID = 131580149465482
local X_FIN = 998             -- debut de la zone 4 (ZoneGate_4)
local MARGE = 4               -- studs gardes entre le figurant et la fin de la zone

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP-012e] ARRET : ce n'est pas le DEV (PlaceId %d), rien n'a ete touche."):format(game.PlaceId))
	return fin()
end
local CHS = game:GetService("ChangeHistoryService")
local z3 = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Zone_3")
if not z3 then note("[MAP-012e] ARRET : Workspace/Map/Zone_3 introuvable."); return fin() end
note(("[MAP-012e] Passant_S3_* au-dela de x %d : %s, %s"):format(X_FIN, MODE, DRY_RUN and "DRY_RUN (rien n'est ecrit)" or "ECRITURE"))

local function boite(o)
	if o:IsA("Model") then
		local cf, s = o:GetBoundingBox()
		return cf.Position.X - s.X / 2, cf.Position.X + s.X / 2
	end
	local cf, s = o.CFrame, o.Size
	local ex = math.abs(cf.RightVector.X) * s.X + math.abs(cf.UpVector.X) * s.Y + math.abs(cf.LookVector.X) * s.Z
	return cf.Position.X - ex / 2, cf.Position.X + ex / 2
end

-- objets racines nommes Passant_S3_* (on ne prend pas une piece dont un ancetre est deja pris)
local cibles = {}
for _, d in z3:GetDescendants() do
	if (d:IsA("Model") or d:IsA("BasePart")) and d.Name:match("^Passant_S3_") then
		local a, dejaPris = d.Parent, false
		while a and a ~= z3 do
			if a.Name:match("^Passant_S3_") then dejaPris = true break end
			a = a.Parent
		end
		if not dejaPris then cibles[#cibles + 1] = d end
	end
end

if MODE == "RESTAURER" then
	local n = 0
	for _, o in cibles do
		local orig = o:GetAttribute("OrigPivot")
		if orig then
			if not DRY_RUN then
				if o:IsA("Model") then o:PivotTo(orig) else o.CFrame = orig end
				o:SetAttribute("OrigPivot", nil)
			end
			n += 1
		end
	end
	if not DRY_RUN then CHS:SetWaypoint("MAP-012e restaurer") end
	note(("%d objet(s) %s."):format(n, DRY_RUN and "a remettre" or "remis"))
	return fin()
end

local aBouger, aLaMain = {}, {}
for _, o in cibles do
	local x0, x1 = boite(o)
	local scripts, hum = 0, false
	for _, d in o:GetDescendants() do
		if d:IsA("LuaSourceContainer") then scripts += 1 end
		if d:IsA("Humanoid") or d:IsA("AnimationController") then hum = true end
	end
	if o:IsA("Model") and (o:FindFirstChildOfClass("Humanoid")) then hum = true end
	local pn = o.Parent and o.Parent.Name or "?"
	local depasse = x1 - (X_FIN - MARGE)
	local etat
	if depasse <= 0 then
		etat = "dans la zone"
	elseif hum or pn == "Trajets" or pn == "WitnessPaths" then
		etat = "A LA MAIN (PNJ ou trajet)"
		aLaMain[#aLaMain + 1] = o
	else
		etat = ("a glisser de %.1f vers l'ouest"):format(depasse)
		aBouger[#aBouger + 1] = { o = o, dx = -depasse }
	end
	note(("  %s (%s, parent %s) : x %.1f a %.1f ; scripts %d ; PNJ %s -> %s"):format(o:GetFullName(), o.ClassName, pn, x0, x1, scripts, hum and "oui" or "non", etat))
end
note(("%d objet(s) Passant_S3_* ; %d a glisser ; %d A LA MAIN."):format(#cibles, #aBouger, #aLaMain))

if DRY_RUN then
	note("[MAP-012e] DRY_RUN termine : rien n'a ete ecrit.")
	return fin()
end
CHS:SetWaypoint("MAP-012e debut")
for _, b in aBouger do
	local o = b.o
	if o:IsA("Model") then
		o:SetAttribute("OrigPivot", o:GetPivot())
		o:PivotTo(o:GetPivot() + Vector3.new(b.dx, 0, 0))
	else
		o:SetAttribute("OrigPivot", o.CFrame)
		o.CFrame = o.CFrame + Vector3.new(b.dx, 0, 0)
	end
end
CHS:SetWaypoint("MAP-012e fin")
-- controle
local reste = 0
for _, b in aBouger do local _, x1 = boite(b.o) if x1 > X_FIN then reste += 1 end end
note(("[MAP-012e] ECRITURE faite : %d glisse(s) ; encore au-dela de x %d : %d (attendu 0)."):format(#aBouger, X_FIN, reste))
return fin()

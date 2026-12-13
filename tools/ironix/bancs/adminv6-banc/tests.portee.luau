-- Banc adminv6, partie P (L-880 point 2, L-892 point 2 ; Features.AdminScopeRows / …Dev) : boutons THIS SERVER / ALL SERVERS
-- des onglets ABUSE et THEMES dans la ligne vide ScopeRow de la maquette (copies des boutons de l'onglet ANNOUNCE). Vrai
-- Admin/PanelV5 sur le faux arbre d'UI de fauxclient.luau. Attentes en littéraux.

FEATURES.AdminScopeRows = false
FEATURES.AdminScopeRowsDev = true
PRODUCT.IsDev = true

-- Maquette posée dans le DEV : boutons de portée dans ANNOUNCE seulement, une ligne vide ScopeRow dans ABUSE et THEMES.
local function maquette(withAnnounce)
	table.clear(body.kids)
	local announce = node("Frame", "AnnounceSection", body)
	local aRow = node("Frame", "ScopeRow", announce)
	if withAnnounce then
		local t = node("TextButton", "ScopeThisButton", aRow)
		node("Frame", "Selected", t)
		t:SetAttribute("UI019Clone", true)
		local a = node("TextButton", "ScopeAllButton", aRow)
		node("Frame", "Selected", a)
		a:SetAttribute("UI019Clone", true)
	end
	local abuse = node("Frame", "AdminAbuseSection", body)
	local abuseRow = node("Frame", "ScopeRow", abuse)
	node("TextButton", "LaunchAllButton", abuse)
	local themes = node("Frame", "ThemesSection", body)
	local themesRow = node("Frame", "ScopeRow", themes)
	return announce, aRow, abuse, abuseRow, themes, themesRow
end

local function count(section, name)
	local n = 0
	for _, d in section:GetDescendants() do
		if d.Name == name then
			n += 1
		end
	end
	return n
end

-- 1. Allumé (jeu DEV) -----------------------------------------------------------------------------------------------------------
do
	local announce, aRow, abuse, abuseRow, themes, themesRow = maquette(true)
	local announceThis = aRow.ScopeThisButton
	local here = PanelV5.Scope(ctx, abuse, "v6-abuse")
	check("P1 ABUSE : les deux boutons sont dans la ligne vide ScopeRow de la maquette", rawget(abuseRow.ScopeThisButton or {}, "_parent") == abuseRow and rawget(abuseRow.ScopeAllButton or {}, "_parent") == abuseRow)
	check("P2 ABUSE : aucune ligne ajoutée (une seule ScopeRow)", count(abuse, "ScopeRow") == 1, count(abuse, "ScopeRow"))
	check("P3 ABUSE : copies des boutons d'ANNOUNCE (style de Clément : anneau Selected, attribut UI019Clone)", abuseRow.ScopeThisButton ~= nil and abuseRow.ScopeThisButton:FindFirstChild("Selected") ~= nil and abuseRow.ScopeThisButton:GetAttribute("UI019Clone") == true)
	check("P4 ANNOUNCE garde ses boutons (rien n'est déplacé)", rawget(announceThis, "_parent") == aRow and count(announce, "ScopeThisButton") == 1)
	check("P5 portée par défaut : THIS SERVER, anneau allumé", here() == true and abuseRow.ScopeThisButton.Selected.Visible == true and abuseRow.ScopeAllButton.Selected.Visible == false)
	click(abuseRow.ScopeAllButton)
	check("P6 ALL SERVERS d'un appui", here() == false and abuseRow.ScopeAllButton:GetAttribute("Selected") == true and abuseRow.ScopeThisButton:GetAttribute("Selected") == false)
	local announceHere = PanelV5.Scope(ctx, announce, "v6-announce")
	check("P7 ANNOUNCE : sa portée reste à part (THIS SERVER)", announceHere() == true and here() == false)
	local themesHere = PanelV5.Scope(ctx, themes, "v6-themes")
	check("P8 THEMES : les deux boutons dans sa ScopeRow, aucune ligne ajoutée", rawget(themesRow.ScopeThisButton or {}, "_parent") == themesRow and rawget(themesRow.ScopeAllButton or {}, "_parent") == themesRow and count(themes, "ScopeRow") == 1)
	click(themesRow.ScopeAllButton)
	check("P9 THEMES : ALL SERVERS d'un appui", themesHere() == false)
end

-- 2. Sans boutons à copier : repli gris dans la ligne vide ---------------------------------------------------------------------
do
	local _, _, abuse, abuseRow = maquette(false)
	local here = PanelV5.Scope(ctx, abuse, "v6-abuse-gris")
	check("P10 sans modèle : repli gris dans ScopeRow (aucune ligne ajoutée)", rawget(abuseRow.ScopeThisButton or {}, "_parent") == abuseRow and count(abuse, "ScopeRow") == 1 and abuseRow.ScopeThisButton.Text == "THIS SERVER")
	check("P11 sans modèle : THIS SERVER par défaut", here() == true)
end

-- 3. Coupé : comme avant (ligne grise ajoutée en bas, la ligne vide reste vide) --------------------------------------------------
do
	FEATURES.AdminScopeRowsDev = false
	local _, _, abuse, abuseRow = maquette(true)
	PanelV5.Scope(ctx, abuse, "v6-abuse-off")
	check("P12 coupé : la ligne vide de la maquette reste vide", #abuseRow.kids == 0, #abuseRow.kids)
	check("P13 coupé : une ligne grise ScopeRow ajoutée (comportement d'avant)", count(abuse, "ScopeRow") == 2 and count(abuse, "ScopeThisButton") == 1)
	FEATURES.AdminScopeRowsDev = true
	PRODUCT.IsDev = false
	local _, _, abuse2, abuseRow2 = maquette(true)
	PanelV5.Scope(ctx, abuse2, "v6-abuse-prod")
	check("P14 AdminScopeRowsDev hors du jeu DEV (PROD) : coupé", #abuseRow2.kids == 0)
	FEATURES.AdminScopeRows = true
	local _, _, abuse3, abuseRow3 = maquette(true)
	PanelV5.Scope(ctx, abuse3, "v6-abuse-on")
	check("P15 AdminScopeRows : allumé partout", #abuseRow3.kids == 2)
	FEATURES.AdminScopeRows = false
	PRODUCT.IsDev = true
end

print(`banc adminv6 P : {checks} vérification(s), {fails} échec(s)`)

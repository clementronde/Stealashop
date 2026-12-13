--!nonstrict
-- ui023_boutique_v8_6.luau (UI-023 v8.6, 13/12 soir : v8.5 sans les badges GP ; l'image de la carte vient des tuiles de la boutique v8.2 et grossit à chaque palier). Remplace ui023_boutique_v8_5.luau
-- (v8.3 refusée, v8.4 : design de la v8.2 gardé). À lancer en Edit par l'exécutant Studio, dans le LAB (ou le DEV en
-- lecture), jamais le TEST. NON LANCÉ à l'écriture. Planche : StealAShop-Art/Captures/2026-12-13_UI023_v8_6/planche_UI023_v8_6.png ;
-- Figma « Steal a Shop — UI », page Actuel : 1033:5273 (844) et 1033:5997 (667, liste à 79 %).
--
-- AUCUN VISUEL NE CHANGE : la carte est la carte v8.2 (Card_Boost_x2Cash, Figma 953:4570 et 955:51608 : fond jaune, Montserrat Black, flèche
-- orange, bouton vert validé). Ce script ne construit rien (la boutique v8 n'existe qu'en maquette, comme la v8.2) : il garde la LOGIQUE en
-- données et mesure ce qu'elle donne aux 5 tailles.
--
-- v8.6 : Clément refuse les badges verts GP (UI_Icon_GP_x*). L'IMAGE à gauche de la carte reprend les images DÉJÀ dans la boutique v8.2 (aucune
--   image générée, pas de badge, pas de « ×N » dans l'image) et GROSSIT à chaque palier. Elle est centrée dans la tuile gauche (centre à 82 / 67
--   px de la carte de 714 × 134, jamais hors de la carte), sa hauteur passe de 86 à 98, 108 puis 118 px (largeur 190 px au plus ; la pile de
--   coffres fait 150 px de large). Les rayons (Rays) suivent l'image. Images (assemblages de plusieurs Icon, pris tels quels dans le nœud des tuiles) :
--     Cash  : ×2 = la liasse de la carte DOUBLE Cash (Icon de Card_Boost_x2Cash) ; ×4 = tuile Cash 1 H (Card_Cash_Cash60, 955:50985) ;
--             ×8 = le coffre de cash (Card_Cash_Cash180, +$1.3M, 3 H) ; ×16 = la pile de coffres (Card_Cash_Cash720, +$5.2M, 12 H).
--     Speed : ×2 = 1 chaussure (Icon de Card_Boost_x2Speed) ; ×4 = 2 chaussures (Card_Speed_Speed30, +3.6K) ; ×8 = 3 chaussures
--             (Card_Speed_Speed60, +7.2K) ; ×16 = la pile de chaussures (Card_Speed_Speed480, +57.6K).
--   PRIX décidés par Clément : ×2 19, ×4 49, ×8 99, ×16 199 (Speed jusqu'à ×64 799). Les badges GP de la v8.5 sont abandonnés.
-- Logique v8.4 (inchangée) :
--   1. UNE CARTE PAR ÉCHELLE (×N Cash, ×N Speed, ×N Server Luck). Elle montre le prochain palier : « 1x → 2x », puis « 2x → 4x »,
--      « 4x → 8x », « 8x → 16x ». Plus aucune carte verrouillée « REQUIRES ×2 » (Locked, Locked.Reason et LockIcon ne sont plus posés).
--   2. À l'achat confirmé par le serveur, la MÊME carte change de texte : titre (TitleMult : « DOUBLE » devient « ×4 »), GainFrom (« 2x »),
--      Gain (« 4x »), prix du palier suivant (Price). Rien n'est déplacé : les textes gardent leur colonne.
--   3. Dernier palier : Price devient « MAX », RobuxIcon est caché, GainFrom et GainArrow sont cachés, Gain (« 16x ») passe sous le titre.
--      Style : le voile « désactivé » qui existe déjà dans la v8.2 (Locked : noir à 55 %), posé sur le seul bouton (DisabledVeil).
--   4. PAS D'ANIMATION. Au plus un « pop » de la carte au changement (Size ×1,06 puis retour, 0,2 s) : décrit dans la liaison, écrit par le code.
-- Prix : Config/Monetization (Cash ×2 19, ×4 49, ×8 99, ×16 199 ; Speed ×2 19, ×4 49, ×8 99, ×16 199, ×32 399, ×64 799 ; Server Luck ×2 149,
-- ×4 399, ×8 999). Le « 99 » de la carte v8.2 était une valeur de maquette. Le code écrit le prix lu dans la config, jamais l'interface.
--
-- DRY_RUN = true : rien n'est écrit. (Aucune écriture n'est prévue dans cette version du fichier.)

local DRY_RUN = true

local NAMES = {
	TitleMult = "TextLabel : grand mot du titre (« DOUBLE » au premier palier, puis « ×4 », « ×8 », « ×16 »)",
	Title = "TextLabel : petit mot du titre (« Cash! », « Speed! », « Server Luck! »), recentré avec TitleMult",
	GainFrom = "TextLabel : palier possédé (« 1x », « 2x »…) ; caché au dernier palier",
	GainArrow = "flèche existante ; cachée au dernier palier",
	Gain = "TextLabel : palier proposé (« 2x », « 4x »…) ; au dernier palier, le palier acquis (« 16x »)",
	ImageStack = "NOUVEAU : Frame sans fond à gauche de la carte (centre 82 / 67 px, 86 à 118 px de haut), qui contient les Image de l'assemblage du palier (1 à 8) ; le code montre l'assemblage du palier proposé et cache les autres ; au dernier palier, la pile",
	Price = "TextLabel dans BuyButton.Content : le prix du palier suivant (valeur de la config) ; « MAX » au dernier palier",
	RobuxIcon = "caché au dernier palier",
	DisabledVeil = "NOUVEAU, facultatif : voile noir à 55 % (coins du bouton) posé sur BuyButton au dernier palier ; caché sinon",
}

-- Exemple de l'échelle Cash (noms de config : DoubleCash, CashTier4, CashTier8, CashTier16)
local LADDER = {
	{ From = "1x", To = "2x", Title = "DOUBLE", Price = "19 (DoubleCash)", Icon = "Liasse (Icon de la carte x2Cash)" },
	{ From = "2x", To = "4x", Title = "×4", Price = "49 (CashTier4)", Icon = "Tuile Cash60 (1 H)" },
	{ From = "4x", To = "8x", Title = "×8", Price = "99 (CashTier8)", Icon = "Tuile Cash180 (coffre)" },
	{ From = "8x", To = "16x", Title = "×16", Price = "199 (CashTier16)", Icon = "Tuile Cash720 (pile de coffres)" },
	{ From = nil, To = "16x", Title = "×16", Price = "MAX", Icon = "Tuile Cash720 (pile de coffres)" },
}

local CARD = { Width = 714, Height = 134 } -- maquette à 844 (liste à 100 % : 1240 × 232 sur PC)
local TEXT_PX = { TitleMult = 43.5, Title = 22.5, Gain = 63.6, Effect = 21.3, Price = 46.5 } -- 1240 × 232 divisé par 1,737 (maquette phone)
local LIST_W = 1320
local SIZES = { { 844, 332 }, { 667, 317 }, { 1024, 710 }, { 1366, 710 }, { 1920, 1022 } }
local function scaleAt(w: number): number
	return math.min(1, (760 / LIST_W) * (w / 844))
end

print(`[UI-023 v8.6] {if DRY_RUN then "DRY_RUN, rien n'est écrit" else "écriture"} ; {#LADDER} états de la carte (échelle Cash en exemple)`)
for _, step in LADDER do
	print(`  {step.Title} : {step.From or "—"} → {step.To} ; prix {step.Price} ; icône {step.Icon}`)
end
for name, what in NAMES do
	print(`  {name} : {what}`)
end
local worst = math.huge
for _, size in SIZES do
	local w, h = size[1], size[2]
	local k = (1240 * scaleAt(w)) / CARD.Width
	local line = {}
	for role, px in TEXT_PX do
		local v = px * k -- px de la maquette phone, mis à l échelle de la carte réelle
		worst = math.min(worst, v)
		line[#line + 1] = `{role} {string.format("%.1f", v)}`
	end
	table.sort(line)
	local btnH = 58.7 * k
	print(
		`[UI-023 v8.6] {w}×{h} : carte {math.floor(CARD.Width * k)}×{math.floor(CARD.Height * k)} px ; BuyButton {math.floor(135.9 * k)}×{math.floor(btnH)} px (zone tactile 44 px au moins : {if btnH >= 44 then "OK" else "BuyButton transparent de 44 px"}) ; textes : `
			.. table.concat(line, ", ")
	)
end
print(`[UI-023 v8.6] plus petit texte : {string.format("%.1f", worst)} px (11 px au moins sur téléphone)`)
if DRY_RUN then
	print("[UI-023 v8.6] DRY_RUN : rien n'est écrit ; la construction suit le oui de Clément (version grise, puis habillage).")
end

--!strict
-- Bulles ×N du tapis (vague 64, a214). Décisions de Cantin du 2026-11-16 ; rythme et tweens mesurés dans la vidéo de
-- référence (docs/claude/notes/2026-11-16_video-bulles-multiplicateur.md, sections 2, 3 et 6).
--
-- Pendant une séance sur le tapis, le serveur (BubbleService) fait apparaître des bulles « ×N » autour du joueur.
-- Rythme du tapis allumé (Features.TreadmillRhythm / TreadmillRhythmDev, Cantin 09/12) : un clic sur l'une multiplie
-- par N les BoostCredits crédits suivants du tapis (BoostCreditsBig à partir de ×BigFrom), une fois par seconde
-- (TrainingService.BubbleBoost) ; le client le montre par N fois plus d'apparitions et les foulées (TreadmillRhythm).
-- Rythme coupé (comme avant) : un clic donne tout de suite le gain d'une seconde de tapis × N (même calcul que le tapis,
-- boosts compris : TrainingService.GainPerSecond), une seule fois.
-- Le client (BubbleController) les dessine : modèle BB_TrainBubble de Clément s'il existe, sinon un repli construit
-- par le code.
--
-- Origine des valeurs : « Cantin » = décision du 16/11 ; « fiche » = mesuré dans la vidéo ; « V0 » = V0 proposé,
-- absent du doc.

local DeepFreeze = require(script.Parent.DeepFreeze)

-- 14/12 (Features.BubbleSevenPaid / BubbleSevenPaidDev) : la bulle ×7 devient payante (voir Paid plus bas). Config/Features et
-- Config/ProductIds chargés s'ils sont là (bancs à liste de modules fixe, comme dans Config/PvP) ; sans eux : coupé.
local SEVEN_PAID: boolean = (function(): boolean
	local function optional(name: string): any
		local found, module = pcall(function(): any
			return script.Parent:FindFirstChild(name)
		end)
		if found and module ~= nil then
			local ok, result = pcall(require, module :: any)
			if ok and type(result) == "table" then
				return result
			end
		end
		return {}
	end
	local features, productIds = optional("Features"), optional("ProductIds")
	return features.BubbleSevenPaid == true or (features.BubbleSevenPaidDev == true and productIds.IsDev == true)
end)()

local Bubbles = {
	-- V0 : interrupteur (false : aucune bulle, ni serveur ni client).
	Enabled = true,

	-- Cantin : chances de chaque multiplicateur, en % (total 100).
	Chances = {
		{ Multiplier = 2, Percent = 55 },
		{ Multiplier = 3, Percent = 22 },
		{ Multiplier = 4, Percent = 11 },
		{ Multiplier = 5, Percent = 6 },
		{ Multiplier = 7, Percent = 3.5 },
		{ Multiplier = 10, Percent = 2 },
		{ Multiplier = 20, Percent = 0.5 },
	},
	-- Cantin : une bulle toutes les SpawnMin à SpawnMax s (tiré au hasard à chaque fois), MaxAtOnce au plus à la fois ;
	-- une bulle que personne ne prend disparaît après Lifetime s. Bulle due alors qu'il y en a déjà MaxAtOnce : elle
	-- est sautée (V0), la suivante est tirée de nouveau dans SpawnMin à SpawnMax s.
	SpawnMin = 4, -- validé par Cantin, 21/11 : bulles deux fois moins souvent (avant 2)
	SpawnMax = 6, -- validé par Cantin, 21/11 (avant 3)
	MaxAtOnce = 1, -- Cantin 09/12 : jamais deux bulles en même temps (avant 2)
	Lifetime = 6,
	-- V0 : écart minimal (s) entre deux ClaimBubble d'un même joueur (en plus du débit de Net/Definitions).
	ClaimMinGap = 0.1,
	-- V0 proposé (Cantin, 23/11, audit a272 F3) : âge minimal (s) d'une bulle, compté par le serveur depuis son
	-- apparition, pour être prise (temps de réaction humain, ping compris : un script qui la prend dès BubbleSpawn est
	-- refusé, « TooSoon », et la bulle reste à prendre).
	ClaimMinAge = 0.4,
	-- Cantin (09/12, « une bulle ×2 doit rapporter ×2 ; une bulle ×20 doit rapporter ×20 »), rythme du tapis allumé :
	-- nombre de crédits d'une seconde du tapis, à partir du premier qui suit la prise, multipliés par N (crédits entiers,
	-- pas de prorata ; V0 du chef code : « environ 2 secondes », 2 crédits) ; à partir de ×BigFrom, BoostCreditsBig
	-- (Cantin : « pour un ×10 ou un ×20, éventuellement multiplier par 2 la durée maximale », V0 3). La durée ne grandit
	-- pas avec N. Une bulle prise pendant un bonus : la plus forte garde la place, le compte repart (V0).
	BoostCredits = 2,
	BoostCreditsBig = 3,
	BigFrom = 10,

	-- 12/12 (décision de Cantin, demande de Clément ; Features.BubblesPaid / BubblesPaidDev, lus une fois par
	-- Config/Monetization.BubblesPaid.Live) : bulles payantes. Allumé, les bulles de Chances à partir de ×PaidFrom ne
	-- sortent plus gratuites : à leur place, celles de Paid, chacune vendue par son produit développeur ProductKey (Id et
	-- prix : Config/Monetization.BubblesPaid). Un clic ouvre la fenêtre d'achat (serveur) ; le boost (mêmes crédits qu'une
	-- bulle gratuite : BoostCreditsBig dès ×BigFrom) n'est donné qu'au reçu (MonetizationService), gardé dans le profil
	-- jusqu'à la prochaine seconde de tapis (BubbleService). Une bulle payante dont le produit n'est pas créé dans ce jeu
	-- (Id 0) ou achats coupés (jeu TEST) : jamais tirée (le tirage se fait sur les autres, chances remises à l'échelle).
	-- Coupé : exactement comme avant (Chances, ×10 et ×20 gratuits).
	-- La liste n'est pas fixée (Clément : 10, 20, 50, 100 ou 10, 20, 30… 100) : une ligne par bulle payante, ProductKey
	-- = « Bubble<N> » (une ligne de plus dans Config/Monetization.BubblesPaid). Le total des chances reste 100 : l'écart
	-- est pris ou rendu à la première bulle gratuite de Chances (×2 ; PaidChances, calculé plus bas).
	PaidFrom = 10,
	Paid = {
		{ Multiplier = 10, Percent = 2, ProductKey = "Bubble10" }, -- chance de l'ancienne ×10 gratuite
		{ Multiplier = 20, Percent = 0.5, ProductKey = "Bubble20" }, -- chance de l'ancienne ×20 gratuite
		{ Multiplier = 50, Percent = 0.2, ProductKey = "Bubble50" }, -- V0
		{ Multiplier = 100, Percent = 0.1, ProductKey = "Bubble100" }, -- V0
	},
	-- V0 : secondes au moins entre deux fenêtres d'achat ouvertes par des clics sur des bulles payantes (serveur et client).
	PaidPromptGap = 1.5,
	-- Calculé plus bas (ne pas l'écrire) : tirage avec bulles payantes allumées = bulles de Chances sous ×PaidFrom (la
	-- première reprend l'écart), puis celles de Paid (ProductKey posé).
	PaidChances = {} :: { { Multiplier: number, Percent: number, ProductKey: string? } },

	-- Sons des bulles (L-703, Clément 10/12 ; Features.BubbleSounds / BubbleSoundsDev, Shared/BubbleSounds), dans
	-- ReplicatedStorage/Assets/Sounds (sous-dossiers compris), cherchés par leur nom. Volume et vitesse sont posés sur
	-- chaque Sound par Clément : le code ne les multiplie qu'au plus (hauteur ±Jitter, jamais le volume), jamais ne les
	-- réécrit. Un Sound absent : muet, ou le repli d'avant (Client.Sound). Coupé : un seul son, Client.Sound.
	Sounds = {
		Pop = "Bubble_Pop", -- prise d'une bulle ×2 à ×7 ; hauteur ±PopJitter au hasard
		PopBig = "Bubble_PopBig", -- bulle à partir de ×BigFrom, à la place de Pop ; joué tel quel, sans variation
		PopJitter = 0.04, -- fiche : « ±4 % au plus »
		Tick = "Treadmill_BoostTick", -- un pop « +N » du rythme pendant la bulle ; un seul Sound relancé, pas de clone
		TickMaxPerSecond = 12, -- fiche : « au plus 12 par seconde » (au-delà, un tic tous les N pops)
		TickJitter = 0.04, -- ±4 % au hasard à chaque tic, jamais lié au ×N
	},

	-- Client (BubbleController).
	Client = {
		-- Modèle de Clément dans ReplicatedStorage/Assets/UI (noms proposés : Button, MultiplierLabel, Shine ; contrat
		-- UI facultatif). Absent : repli construit par le code.
		Template = "BB_TrainBubble",
		-- 12/12 (BubblesPaid) : bulle payante, modèle facultatif de Clément (Button, MultiplierLabel, PriceLabel, Shine ;
		-- contrat UI) ; absent : le repli doré ci-dessous avec un liseré (Fallback.Paid*) et le prix. PriceText : texte du
		-- prix (%d = Robux, prix de Config/Monetization.BubblesPaid envoyé par le serveur).
		PaidTemplate = "BB_TrainBubblePaid",
		-- L-861 (Features.RobuxTierCards / RobuxTierCardsDev) : allumé, aucun prix affiché sur la bulle (PriceText, PriceLabel et
		-- le prix du repli Fallback.Price* ne servent plus) ; ces réglages restent pour l'interrupteur coupé.
		PriceText = "%d", -- L-790 : la bulle payante porte déjà l'icône Robux
		-- Taille à l'écran (Offset, la même à toute distance) : fiche « 127 px sur 1080, soit 11,8 % de la hauteur » ;
		-- V0 : au moins 48 px (doigt, 44 px au moins), au plus 140 px.
		ScreenFraction = 0.118,
		MinPixels = 48,
		MaxPixels = 140,
		-- V0 (fiche : « au hasard dans un rayon de quelques studs autour du tapis, à hauteur de poitrine ou un peu
		-- au-dessus ») : décalage autour du HumanoidRootPart (immobile sur le tapis), en studs ; deux bulles à la fois
		-- sont écartées d'au moins MinAngleGap degrés autour du joueur.
		RadiusMin = 3,
		RadiusMax = 5,
		HeightMin = 0.5,
		HeightMax = 2.5,
		MinAngleGap = 70,
		-- Fiche : apparition 0,35 → 1 en 0,25 s Back Out, sans fondu, sans son.
		Appear = { From = 0.35, Time = 0.25, Style = Enum.EasingStyle.Back, Direction = Enum.EasingDirection.Out },
		-- Fiche : prise, gonfle à 1,2 en 0,1 s Quad Out, puis s'écrase à 0 en 0,05 s Quad In (son à l'écrasement).
		Claim = { To = 1.2, Time = 0.1, Style = Enum.EasingStyle.Quad, Direction = Enum.EasingDirection.Out },
		Squash = { Time = 0.05, Style = Enum.EasingStyle.Quad, Direction = Enum.EasingDirection.In },
		-- Fiche : expiration, gonfle à 1,1 en 0,1 s Quad Out, puis rétrécit à 0 en 0,1 s Back In, sans son.
		Expire = { To = 1.1, Time = 0.1, Style = Enum.EasingStyle.Quad, Direction = Enum.EasingDirection.Out },
		Shrink = { Time = 0.1, Style = Enum.EasingStyle.Back, Direction = Enum.EasingDirection.In },
		-- V0 : sans réponse du serveur à un clic après ClaimTimeout s (refus de débit…), la bulle redevient cliquable.
		ClaimTimeout = 1.5,
		-- V0 : son de la prise, dans ReplicatedStorage/Assets/Sounds (nom proposé à Clément) ; absent : muet.
		Sound = "Bubble_Pop",
		-- Éclat des grosses valeurs (brief de la vague 64 : en V0, ×10 et ×20 ont un éclat simple) : à partir de
		-- ShineFrom, Shine de Clément visible ; sur le repli, couleurs dorées. Le dégradé de la bulle tourne de
		-- ShineDegreesPerSecond (fiche : « environ 80° par seconde ») ; rien ne tourne en « animations réduites ».
		ShineFrom = 10,
		ShineDegreesPerSecond = 80,
		-- L-914 (Features.BubblePaidTints / BubblePaidTintsDev, Clément 15/12) : couleur de chaque bulle payante, celle de son
		-- icône validée (planches docs/claude/produits-robux/icones_15-12/). Color (hexa) : fond uni (dégradé clair en haut, sombre
		-- en bas, TintLighten / TintDarken), immobile. Rainbow : dégradé arc-en-ciel (points Time, Hex) qui
		-- part de TintStartRotation degrés et fait un tour en TintSpinSeconds s (V0 : 4 s). Sur la copie : le Fill du bouton (ou son premier UIGradient) est
		-- recoloré, Shine caché. ×N absent de la table (×7) : comme avant.
		PaidTints = {
			[10] = { Color = "A855F7" }, -- violet Épique
			[20] = { Color = "FF3B5C" }, -- rouge Mythique
			[50] = {
				Rainbow = {
					{ Time = 0, Hex = "FF3B3B" },
					{ Time = 0.25, Hex = "FFC21A" },
					{ Time = 0.5, Hex = "3BE15A" },
					{ Time = 0.75, Hex = "2F9BFF" },
					{ Time = 1, Hex = "A855F7" },
				},
			},
			[100] = {
				Rainbow = {
					{ Time = 0, Hex = "FF3B3B" },
					{ Time = 0.11, Hex = "FFC21A" },
					{ Time = 0.22, Hex = "3BE15A" },
					{ Time = 0.33, Hex = "2F9BFF" },
					{ Time = 0.44, Hex = "A855F7" },
					{ Time = 0.56, Hex = "FF3B3B" },
					{ Time = 0.67, Hex = "FFC21A" },
					{ Time = 0.78, Hex = "3BE15A" },
					{ Time = 0.89, Hex = "2F9BFF" },
					{ Time = 1, Hex = "A855F7" },
				},
			},
		} :: { [number]: { Color: string?, Rainbow: { { Time: number, Hex: string } }? } },
		TintLighten = 0.2,
		TintDarken = 0.3,
		TintStartRotation = 45,
		TintSpinSeconds = 4,
		-- Repli construit par le code (V0, nos couleurs, pas le violet de la vidéo) : disque à dégradé vertical clair en
		-- haut, saturé en bas (bleu de la Vitesse), anneau sombre d'environ 3 % du diamètre (au moins 2 px), « ×N »
		-- blanc à contour noir en bas à droite, penché de LabelRotation degrés.
		Fallback = {
			Top = Color3.fromHex("BFF0FF"),
			Bottom = Color3.fromHex("1E8FE8"),
			Stroke = Color3.fromHex("0B3A6B"),
			ShineTop = Color3.fromHex("FFF4B0"),
			ShineBottom = Color3.fromHex("F5A300"),
			ShineStroke = Color3.fromHex("8A4B00"),
			StrokeFraction = 0.03,
			LabelColor = Color3.fromHex("FFFFFF"),
			LabelStroke = Color3.fromHex("000000"),
			LabelFraction = 0.3, -- hauteur du « ×N » / diamètre (fiche : 30 px pour 127, soit 0,24 ; un peu plus gros pour le téléphone)
			LabelRotation = -10,
			-- 12/12 (BubblesPaid, V0) : repli d'une bulle payante : couleurs dorées (Shine*), liseré doré plus épais
			-- (PaidStroke, PaidStrokeFraction du diamètre, au moins 3 px) et prix « R$ N » au-dessus du disque (PriceFraction
			-- du diamètre en hauteur, texte PriceColor sur un fond PriceBackground arrondi).
			PaidStroke = Color3.fromHex("FFD34D"),
			PaidStrokeFraction = 0.07,
			PriceFraction = 0.26,
			PriceColor = Color3.fromHex("FFFFFF"),
			PriceBackground = Color3.fromHex("1B7A2E"),
		},
	},
}

-- 14/12 (BubbleSevenPaid) : ×7 payante à la chance qu'elle avait (3,5 %), en tête de Paid ; les gratuites s'arrêtent à ×5.
if SEVEN_PAID then
	Bubbles.PaidFrom = 7
	table.insert(Bubbles.Paid, 1, { Multiplier = 7, Percent = 3.5, ProductKey = "Bubble7" })
end

-- 12/12 (BubblesPaid) : table du tirage avec bulles payantes, total 100 (l'écart va à la première bulle gratuite).
do
	local list = Bubbles.PaidChances
	local total = 0
	for _, chance in Bubbles.Chances do
		if chance.Multiplier < Bubbles.PaidFrom then
			table.insert(list, { Multiplier = chance.Multiplier, Percent = chance.Percent, ProductKey = nil })
			total += chance.Percent
		end
	end
	for _, paid in Bubbles.Paid do
		table.insert(list, { Multiplier = paid.Multiplier, Percent = paid.Percent, ProductKey = paid.ProductKey })
		total += paid.Percent
	end
	if list[1] ~= nil and list[1].ProductKey == nil then
		list[1].Percent = math.max(0, list[1].Percent + 100 - total)
	end
end

export type Bubbles = typeof(Bubbles)

return DeepFreeze(Bubbles)

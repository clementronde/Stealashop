--!strict
-- L-797 (Clément, 12/12, pour tourner des vidéos ; Features.AdminTargetBoosts / AdminTargetBoostsDev) : boosts d'un admin
-- pour UN joueur ciblé du serveur (la cible du panneau admin, TargetSection), lancés depuis la section TargetBoostSection
-- de UI_Admin. Lu par AdminTargetService (serveur : décide et revalide tout), AdminService (commandes MegaLuck, MegaLock,
-- MegaForce, GiveTitle) et Controllers/Admin/TargetBoosts (panneau). Toutes les valeurs sont V0 (Clément, 12/12 ; sinon
-- le chef), absentes du doc.
--
--   - Méga tirage (MegaLuck) : la chance de la PROCHAINE ouverture de colis du joueur (contenu tiré : ni le colis imposé du
--     tuto, ni le choix ForceNextUnbox d'un admin) est multipliée par le facteur tapé, puis retour à la normale. Relancé
--     avant l'ouverture : le nouveau facteur remplace l'ancien (jamais multiplié à lui).
--   - Méga lock (MegaLock) : la porte de la boutique du joueur ignore tout coup pendant la durée tapée, même quand le verrou
--     du jeu est éteint (Features.ShopLock) : pour ce seul joueur, sans rien allumer pour les autres. Attribut LockedUntil de
--     la parcelle posé comme le vrai verrou (grille visible : ShopLockGateController).
--   - Méga force (MegaForce) : la stat Force n'existe plus (14/11). V0 : pendant la durée tapée, chaque coup compté du joueur
--     sur la vitrine d'un magasin PNJ la casse d'un coup (ni porte de boutique, ni camion).
--   - Titre (GiveTitle) : un titre de Config/Titles donné au joueur pour la session (non sauvegardé) et montré tout de suite
--     (BB_PlayerTag) ; ClearText le retire (titres donnés retirés, plus aucun titre montré).
-- Attributs du Player ciblé posés par AdminTargetService seul (le panneau les montre, il n'en décide rien).

local DeepFreeze = require(script.Parent.DeepFreeze)

local AdminTarget = {
	-- Méga tirage : facteur de MinFactor (exclu : ×1 ne change rien) à MaxFactor (V0 de Clément : 1 à 1000).
	MegaLuck = {
		MinFactor = 1,
		MaxFactor = 1000,
		Presets = { 10, 100, 1000 } :: { number },
	},
	-- Méga lock : durée tapée (« 90 », « 2h », « 45s » ; un nombre seul = minutes, Config/AdminAbuse.ParseMinutes), de
	-- MinSeconds à MaxSeconds (V0 : 10 s à 24 h) ; DefaultSeconds si la case est vide.
	MegaLock = {
		MinSeconds = 10,
		MaxSeconds = 86400,
		DefaultSeconds = 600,
	},
	-- Méga force : même saisie ; V0 de Clément : 5 min par défaut ; bornes V0 du chef : 10 s à 24 h.
	MegaForce = {
		MinSeconds = 10,
		MaxSeconds = 86400,
		DefaultSeconds = 300,
		-- Marge des dégâts sur les PV max de la vitrine (le coup retire PV max × Margin : la vitrine casse, même avec des
		-- PV décimaux).
		Margin = 1.01,
	},
	-- Texte de commande qui retire le boost (méga tirage, lock, force) ou le titre donné.
	ClearText = "Clear",
	-- Attributs du Player ciblé (heure du serveur pour les fins, Workspace:GetServerTimeNow) ; absents = rien.
	LuckAttribute = "AdminMegaLuck",
	LockEndsAtAttribute = "AdminMegaLockEndsAt",
	ForceEndsAtAttribute = "AdminMegaForceEndsAt",
	TitleAttribute = "AdminGivenTitle",
	-- Attribut posé sur chaque admin de Config/Admin.UserIds quand l'interrupteur est allumé : la section n'est montrée qu'alors.
	OnAttribute = "AdminTargetOn",
	-- Textes du jeu (anglais), réponses au panneau admin.
	Messages = {
		Off = "Target boosts are off (Features.AdminTargetBoosts).",
		NotListed = "Target boosts: listed admins only.",
		BadFactor = "Luck must be more than ×%s and up to ×%s.",
		BadDuration = "Duration must be %s to %s (e.g. 10s, 5, 90m, 2h).",
		LuckSet = "MEGA LUCK ×%s on %s's next box",
		LuckCleared = "Mega luck removed for %s",
		LockSet = "MEGA LOCK on %s's shop for %s",
		LockCleared = "Mega lock removed for %s",
		LockNoShop = "%s has no shop.",
		ForceSet = "MEGA FORCE for %s: one hit breaks a store window (%s)",
		ForceCleared = "Mega force removed for %s",
		TitleSet = "Title %s given to %s (this session)",
		TitleSaved = "Title %s given to %s for good", -- L-856 (Features.AdminTitlesTab) : sauvegardé dans le profil
		TitleCleared = "Title removed for %s",
		TitleUnknown = "Unknown title.",
		TitlesOff = "Titles are off (Features.PlayerTitles).",
		TitleNotReady = "%s's titles are not loaded yet.",
		-- Au voleur qui frappe une porte sous méga lock (verrou du jeu éteint ; allumé, c'est son message à lui).
		LockedDoor = "This shop is locked (%d s)",
	},
}

export type AdminTarget = typeof(AdminTarget)

return DeepFreeze(AdminTarget)
